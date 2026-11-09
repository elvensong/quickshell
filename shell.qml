//@ pragma UseQApplication
//@ pragma IconTheme Papirus
// IconTheme is a pragma so it applies before anything loads; setting Qt.application.iconTheme later raced tray icons

import QtQuick
import Quickshell
import Quickshell.Io
import "bar"
import "panels"
import "popouts"
import "services"

ShellRoot {
	// Bar, its popouts and the control panel must share an output. Unpinned layer windows land on whichever
	// monitor is focused when they're (re)created, which splits them apart after a hot reload.
	readonly property var mainScreen: Quickshell.screens[0]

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

	ControlPanel {
		screen: mainScreen
		onWallpaperRequested: wallpaperPicker.shown = !wallpaperPicker.shown
	}

	NotificationPanel {}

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
		screen: mainScreen
		exclusiveZone: 0
		color: "transparent"
		implicitHeight: 430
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

			function popoutForAction(actionType) {
				const popout = ({
					weather: weatherPopout,
					clock: calendarPopout,
					network: networkPopout,
					power: powerPopout,
					vpn: vpnPopout,
					audio: audioPopout
				})[actionType]
				if (!popout) {
					console.log("Unrecognizable actionType value.")
				}
				return popout || null
			}

			function showPopout(popout, iconMA) {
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
	}
}
