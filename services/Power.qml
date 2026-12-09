pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick

// ThinkPad charge control (sysfs), brightness, caffeine and low-battery alerts.
// Writing the charge files needs /etc/udev/rules.d/99-battery-charge.rules (makes them wheel-writable).
Singleton {
	id: root

	readonly property string batteryPath: "/sys/class/power_supply/BAT0"
	readonly property var battery: UPower.displayDevice
	property int startThreshold: -1
	property int endThreshold: -1
	property string behaviour: ""
	property int cycles: -1
	// energy_full / energy_full_design; UPower's display device doesn't report health
	property int health: -1
	property bool chargeControlWritable: false
	property bool profilesAvailable: false
	property int brightness: 0
	// Read by the IdleInhibitor in shell.qml; hypridle honours Wayland idle inhibitors
	property bool caffeine: false
	// Lowest alert level already fired during this discharge
	property int alertedLevel: 100

	function duration(seconds) {
		if (!(seconds > 0)) return ""
		const h = Math.floor(seconds / 3600)
		const m = Math.round((seconds % 3600) / 60)
		return h > 0 ? h + "h " + m + "m" : m + "m"
	}

	function refresh() {
		stateProc.running = true
		brightnessProc.running = true
	}

	// The kernel requires start < end, so zero start first to make any transition valid
	function setChargeLimit(start, end) {
		write(["sh", "-c", 'cd "$1" && echo 0 > charge_control_start_threshold && echo "$3" > charge_control_end_threshold && echo "$2" > charge_control_start_threshold',
			"sh", batteryPath, String(start), String(end)])
	}

	function setBehaviour(name) {
		write(["sh", "-c", 'echo "$2" > "$1/charge_behaviour"', "sh", batteryPath, name])
	}

	function setBrightness(value) {
		brightness = value
		Quickshell.execDetached(["brightnessctl", "-q", "set", value + "%"])
	}

	function write(command) {
		writeProc.command = command
		writeProc.running = true
	}

	function checkLowBattery() {
		if (!UPower.onBattery || !battery.ready) {
			alertedLevel = 100
			suspendTimer.stop()
			return
		}
		const pct = Math.round(battery.percentage * 100)
		for (const level of [3, 5, 15]) {
			if (pct <= level && level < alertedLevel) {
				alertedLevel = level
				if (level === 3) {
					notify("critical", "Battery critical: " + pct + "%", "Suspending in 10 seconds unless plugged in")
					suspendTimer.restart()
				} else {
					notify(level === 5 ? "critical" : "normal", "Battery low: " + pct + "%", "Plug in the charger")
				}
				return
			}
		}
	}

	function notify(urgency, title, body) {
		Quickshell.execDetached(["notify-send", "-a", "battery", "-u", urgency, "-i", "battery-caution", title, body])
	}

	Connections {
		target: root.battery
		function onPercentageChanged() { root.checkLowBattery() }
	}

	Connections {
		target: UPower
		function onOnBatteryChanged() { root.checkLowBattery() }
	}

	Timer {
		id: suspendTimer
		interval: 10000
		onTriggered: {
			if (UPower.onBattery) {
				Quickshell.execDetached(["systemctl", "suspend"])
			}
		}
	}

	Process {
		id: stateProc
		command: ["sh", "-c", 'cd "$1"; echo $(cat charge_control_start_threshold charge_control_end_threshold cycle_count energy_full energy_full_design); cat charge_behaviour; test -w charge_control_end_threshold && echo w || echo r; systemctl is-active -q power-profiles-daemon && echo ppd || echo none',
			"sh", root.batteryPath]
		stdout: StdioCollector {
			onStreamFinished: {
				const lines = this.text.split("\n")
				const nums = lines[0].split(" ").map(Number)
				const current = (lines[1] || "").match(/\[(\S+)\]/)
				root.startThreshold = nums[0]
				root.endThreshold = nums[1]
				root.cycles = nums[2]
				root.health = nums[4] > 0 ? Math.round(nums[3] / nums[4] * 100) : -1
				root.behaviour = current ? current[1] : ""
				root.chargeControlWritable = lines[2] === "w"
				root.profilesAvailable = lines[3] === "ppd"
			}
		}
	}

	// brightnessctl -m: device,class,current,percent%,max
	Process {
		id: brightnessProc
		command: ["brightnessctl", "-m"]
		stdout: StdioCollector {
			onStreamFinished: root.brightness = parseInt(this.text.split(",")[3]) || 0
		}
	}

	Process {
		id: writeProc
		stderr: StdioCollector { id: writeErr }
		onExited: code => {
			if (code !== 0) {
				root.notify("critical", "Battery setting failed", writeErr.text.trim() || "exit code " + code)
			}
			stateProc.running = true
		}
	}

	Timer {
		interval: 30000
		running: true
		repeat: true
		triggeredOnStart: true
		onTriggered: stateProc.running = true
	}
}
