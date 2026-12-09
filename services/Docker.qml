pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Container list from `docker ps -a`, polled.
Singleton {
	id: root

	property var containers: []
	property bool available: false
	readonly property int runningCount: containers.filter(c => c.state === "running").length
	readonly property bool serviceBusy: serviceProc.running

	function refresh() {
		ps.running = true
	}

	// docker start/stop/restart <id>; the list refreshes when the command exits
	function containerAction(action, id) {
		actionProc.command = ["docker", action, id]
		actionProc.running = true
	}

	// One unit per call: polkit only sees the unit name on single-unit requests, and
	// /etc/polkit-1/rules.d/50-docker-toggle.rules matches on it. docker.service Requires docker.socket,
	// so stopping the socket takes the daemon down with it (else the next `docker ps` poll would
	// socket-activate it again) and starting the service brings the socket up.
	function setServiceRunning(on) {
		serviceProc.command = on ? ["systemctl", "start", "docker.service"] : ["systemctl", "stop", "docker.socket"]
		serviceProc.running = true
	}

	function openTerminal(args) {
		Quickshell.execDetached(["kitty", "--class", "docker-popup", "-e"].concat(args))
	}

	Process {
		id: ps
		command: ["docker", "ps", "-a", "--format", "{{json .}}"]
		onExited: code => root.available = code === 0
		stdout: StdioCollector {
			onStreamFinished: {
				root.containers = this.text.split("\n").filter(l => l !== "").map(l => {
					const c = JSON.parse(l)
					return { id: c.ID, name: c.Names, image: c.Image, state: c.State, status: c.Status }
				}).sort((a, b) => (a.state === "running" ? 0 : 1) - (b.state === "running" ? 0 : 1))
			}
		}
	}

	Process {
		id: serviceProc
		stderr: StdioCollector { id: serviceErr }
		onExited: code => {
			if (code !== 0) {
				Quickshell.execDetached(["notify-send", "-u", "critical", "Docker service", serviceErr.text.trim() || "systemctl exited with " + code])
			}
			root.refresh()
		}
	}

	Process {
		id: actionProc
		onExited: root.refresh()
	}

	// ponytail: 5s poll; switch to a `docker events` stream if the lag or cost ever matters
	Timer {
		interval: 5000
		running: true
		repeat: true
		triggeredOnStart: true
		onTriggered: root.refresh()
	}
}
