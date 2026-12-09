//@ pragma UseQApplication
//@ pragma IconTheme Papirus
// IconTheme is a pragma so it applies before anything loads; setting Qt.application.iconTheme later raced tray icons

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "bar"
import "panels"
import "popouts"
import "services"

ShellRoot {
	// Bar, its popouts and the control panel must share an output. Unpinned layer windows land on whichever
	// monitor is focused when they're (re)created, which splits them apart after a hot reload.
	// Main monitor = Hyprland's externalMonitor; falls back to whatever's connected (laptop alone)
	readonly property var mainScreen: Quickshell.screens.find(s => s.name === "HDMI-A-1") ?? Quickshell.screens[0]

	Component.onCompleted: {
		LoadConfig.loadConfig.running = true
	}

	IpcHandler {
		target: "workspace-rename"

		function open(): string {
			if (statusBarWidget.openWorkspaceRenamePrompt()) {
				return "WORKSPACE_RENAME_PROMPT_OPENED"
			}

			return "WORKSPACE_RENAME_PROMPT_UNAVAILABLE"
		}
	}

	// Caffeine toggle in the battery popout; hypridle skips lock/dpms/suspend while this is enabled
	IdleInhibitor {
		window: statusPanel
		enabled: Power.caffeine
	}

	ControlPanel {
		screen: mainScreen
		onWallpaperRequested: wallpaperPicker.shown = !wallpaperPicker.shown
	}

	NotificationToasts {
		screen: mainScreen
	}

	NotificationCenter {
		screen: mainScreen
	}

	ClipboardPicker {
		id: clipboardPicker
		screen: mainScreen
	}

	IpcHandler {
		target: "clipboard"

		function toggle(): void {
			clipboardPicker.toggle()
		}
	}

	IpcHandler {
		target: "notifications"

		function toggle(): void {
			Notifications.toggleCenter()
		}

		function dnd(): string {
			Notifications.dnd = !Notifications.dnd
			return Notifications.dnd ? "DND_ON" : "DND_OFF"
		}

		function clear(): void {
			Notifications.dismissAll()
		}
	}

	WallpaperPicker {
		id: wallpaperPicker
	}

	IpcHandler {
		target: "wallpaper"

		function toggle(): void {
			wallpaperPicker.shown = !wallpaperPicker.shown
		}
	}

	// Transparent overlay under the bar that hosts the popouts; its input mask follows the open popout.
	PanelWindow {
		id: statusPanel
		// Keyboard only while the VPN popout is asking for input (OTP), so typing never gets stuck here
		WlrLayershell.keyboardFocus: VpnStatus.prompt !== "" && vpnPopout.showing ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
		screen: mainScreen
		exclusiveZone: 0
		color: "transparent"
		implicitHeight: 760
		mask: Region {
			item: rect
		}

		anchors {
			top: true
			left: true
			right: true
		}

		Rectangle {
			id: rect
			anchors.centerIn: parent
			width: 1
			height: 1
		}

		StatusBar {
			id: statusBarWidget
			screen: mainScreen

			readonly property var popouts: ({
				weather: weatherPopout,
				clock: calendarPopout,
				network: networkPopout,
				power: powerPopout,
				vpn: vpnPopout,
				audio: audioPopout,
				docker: dockerPopout,
				battery: batteryPopout,
				bluetooth: bluetoothPopout
			})

			function popoutForAction(actionType) {
				const popout = popouts[actionType]
				if (!popout) {
					console.log("Unrecognizable actionType value.")
				}
				return popout || null
			}

			// Only one popout at a time
			function showPopout(popout, iconMA) {
				for (const other of Object.values(popouts)) {
					if (other !== popout && other.showing) other.hide()
				}
				const iconCenter = iconMA.mapToItem(null, iconMA.width / 2, iconMA.height)
				popout.setX(iconCenter.x)
				popout.setY(statusBarWidget.gap)
				popout.setShow(true)
				statusPanel.mask.item = popout
			}

			function releasePopoutMask(popout) {
				if (statusPanel.mask.item === popout) {
					statusPanel.mask.item = rect
				}
			}

			onEnterIcon: (iconMA, actionType) => {
				const popout = popoutForAction(actionType)
				if (popout) showPopout(popout, iconMA)
			}
			onToggleIcon: (iconMA, actionType) => {
				const popout = popoutForAction(actionType)
				if (!popout) return
				if (popout.showing) {
					popout.hide()
				} else {
					showPopout(popout, iconMA)
				}
			}
			onExitIcon: (actionType) => {
				const popout = popoutForAction(actionType)
				if (popout) popout.setShow(false)
			}
		}

		VpnPopout { id: vpnPopout; onHidden: statusBarWidget.releasePopoutMask(vpnPopout) }
		AudioPopout { id: audioPopout; onHidden: statusBarWidget.releasePopoutMask(audioPopout) }
		WeatherPopout { id: weatherPopout; onHidden: statusBarWidget.releasePopoutMask(weatherPopout) }
		CalendarPopout { id: calendarPopout; onHidden: statusBarWidget.releasePopoutMask(calendarPopout) }
		PowerPopout { id: powerPopout; onHidden: statusBarWidget.releasePopoutMask(powerPopout) }
		NetworkPopout { id: networkPopout; onHidden: statusBarWidget.releasePopoutMask(networkPopout) }
		DockerPopout { id: dockerPopout; onHidden: statusBarWidget.releasePopoutMask(dockerPopout) }
		BatteryPopout { id: batteryPopout; onHidden: statusBarWidget.releasePopoutMask(batteryPopout) }
		BluetoothPopout { id: bluetoothPopout; onHidden: statusBarWidget.releasePopoutMask(bluetoothPopout) }
	}
}
