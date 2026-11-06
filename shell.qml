//@ pragma UseQApplication

import QtQuick.Layouts
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications
import "modules/SideBar"
import "widgets/Popout"
import "widgets/AudioWidget"
import "modules/Theme"
import "themes"
import "process/InternetStatus"
import "process/VpnStatus"
import "process/AudioStatus"
import "modules/IconButton"
import "process/NotiServer"
import "widgets/NotificationReport"
import "process/LoadConfig"

ShellRoot {

	Component.onCompleted: {
		LoadConfig.loadConfig.running = true
		Qt.application.iconTheme = "Papirus"
	}
	readonly property QtObject theme: ThemeManager.currentTheme || Theme

	property bool controlPanelVisible: false
	property bool themeDialogVisible: false

	IpcHandler {
		target: "workspace-rename"

		function open(): string {
			if (statusBarWidget.openWorkspaceRenamePrompt()) {
				return "WORKSPACE_RENAME_PROMPT_OPENED"
			}

			return "WORKSPACE_RENAME_PROMPT_UNAVAILABLE"
		}
	}

	Timer {
		id: controlPanelHideTimer
		interval: 100
		onTriggered: {
			if (!controlPanelHoverArea.containsMouse && !controlPanelHoverHandler.hovered) {
				controlPanelVisible = false
			}
		}
	}

	PanelWindow {
		id: controlPanel
		WlrLayershell.layer: WlrLayer.Overlay
		exclusiveZone: 0
		color: "transparent"
		implicitHeight: 118
		implicitWidth: controlPanelRow.implicitWidth + (screen.width * 0.02)
		visible: controlPanelVisible || controlPanelAnimation.running

		anchors {
			top: true
		}

		Item {
			id: controlPanelContent
			anchors.horizontalCenter: parent.horizontalCenter
			width: parent.width
			height: parent.height
			y: controlPanelVisible ? 0 : -height

			Item {
				id: controlPanelBg
				anchors.fill: parent
				clip: true

				Rectangle {
					anchors.fill: parent
					anchors.topMargin: -Theme.popout.bottomRightRadius
					y: 6
					color: theme.shadow
					opacity: 0.18
					radius: Theme.popout.bottomRightRadius + 4
				}

				Rectangle {
					anchors.fill: parent
					anchors.margins: 1
					anchors.topMargin: -Theme.popout.bottomRightRadius
					color: theme.surface
					border.color: theme.border
					border.width: 1
					radius: Theme.popout.bottomRightRadius
				}

				Rectangle {
					width: 78
					height: 4
					radius: 2
					anchors.horizontalCenter: parent.horizontalCenter
					anchors.top: parent.top
					anchors.topMargin: 10
					color: theme.primary
					opacity: 0.7
				}
			}

			Behavior on y {
				NumberAnimation {
					id: controlPanelAnimation
					duration: 300
					easing.type: Easing.OutCubic
				}
			}

			HoverHandler {
				id: controlPanelHoverHandler
				onHoveredChanged: {
					if (hovered) {
						controlPanelHideTimer.stop()
						controlPanelVisible = true
					} else {
						controlPanelHideTimer.restart()
					}
				}
			}

			Row {
				id: controlPanelRow
				anchors.centerIn: parent
				spacing: 12

				SystemClock {
					id: controlPanelClock
					precision: SystemClock.Minutes
				}

				Rectangle {
					width: 180
					height: 74
					radius: 14
					color: theme.background
					border.color: theme.border
					border.width: 1

					Column {
						anchors.centerIn: parent
						spacing: 3

						Text {
							anchors.horizontalCenter: parent.horizontalCenter
							text: Qt.formatDateTime(controlPanelClock.date, "ddd, d MMM")
							font.pixelSize: 13
							font.family: theme.fontFamily
							font.weight: 600
							color: theme.textDisabled
						}

						Text {
							anchors.horizontalCenter: parent.horizontalCenter
							text: Qt.formatDateTime(controlPanelClock.date, "hh:mm")
							font.pixelSize: 28
							font.family: "IBM Plex Mono"
							font.weight: 600
							color: theme.foreground
						}
					}
				}

				Switch {
					id: themeToggleSwitch
					enabled: ThemeManager.hasAlternateThemeMode
					checked: ThemeManager.isDark
					property int contentSpacing: 14
					property int trackWidth: 58
					property int trackHeight: 32
					implicitWidth: leftPadding
						+ lightLabelMetrics.implicitWidth
						+ contentSpacing
						+ trackWidth
						+ contentSpacing
						+ darkLabelMetrics.implicitWidth
						+ rightPadding
					implicitHeight: 74
					leftPadding: 18
					rightPadding: 18

					onToggled: {
						if (checked !== ThemeManager.isDark) {
							ThemeManager.toggleTheme()
						}
					}

					indicator: Rectangle {
						implicitWidth: 0
						implicitHeight: 0
						visible: false
					}

					contentItem: Item {}

					background: Rectangle {
						implicitWidth: themeToggleSwitch.implicitWidth
						implicitHeight: 74
						color: themeToggleSwitch.hovered && themeToggleSwitch.enabled ? theme.hover : theme.background
						border.color: theme.border
						border.width: 1
						radius: 14
						opacity: themeToggleSwitch.enabled ? 1 : 0.6

						Text {
							id: lightLabelMetrics
							visible: false
							text: "Light"
							font.pixelSize: 16
							font.family: theme.fontFamily
							font.weight: 700
						}

						Text {
							id: darkLabelMetrics
							visible: false
							text: "Dark"
							font.pixelSize: 16
							font.family: theme.fontFamily
							font.weight: 700
						}

						Text {
							anchors.left: parent.left
							anchors.leftMargin: themeToggleSwitch.leftPadding
							anchors.verticalCenter: parent.verticalCenter
							text: "Light"
							font.pixelSize: 16
							font.family: theme.fontFamily
							font.weight: themeToggleSwitch.checked ? 500 : 700
							color: themeToggleSwitch.checked ? theme.textDisabled : theme.warning
						}

						Rectangle {
							width: themeToggleSwitch.trackWidth
							height: themeToggleSwitch.trackHeight
							anchors.horizontalCenter: parent.horizontalCenter
							anchors.verticalCenter: parent.verticalCenter
							radius: height / 2
							color: themeToggleSwitch.checked ? theme.accent : theme.hover
							border.color: themeToggleSwitch.checked ? theme.accent : theme.border
							border.width: 1
							opacity: themeToggleSwitch.enabled ? 1 : 0.5

							Text {
								anchors.centerIn: parent
								text: themeToggleSwitch.checked ? "☾" : "☀"
								font.pixelSize: 20
								font.family: "Symbols Nerd Font"
								color: themeToggleSwitch.checked ? theme.background : theme.warning
							}

							Rectangle {
								width: 24
								height: 24
								radius: 12
								y: 4
								x: themeToggleSwitch.checked ? parent.width - width - 4 : 4
								color: themeToggleSwitch.checked ? theme.background : theme.foreground
								border.color: themeToggleSwitch.checked ? theme.accent : theme.border
								border.width: 1
							}
						}

						Text {
							anchors.right: parent.right
							anchors.rightMargin: themeToggleSwitch.rightPadding
							anchors.verticalCenter: parent.verticalCenter
							text: "Dark"
							font.pixelSize: 16
							font.family: theme.fontFamily
							font.weight: themeToggleSwitch.checked ? 700 : 500
							color: themeToggleSwitch.checked ? theme.accent : theme.textDisabled
						}
					}
				}

				Button {
					id: themePickerButton
					//property int horizontalPadding: 16
					property int contentSpacing: 12
					implicitWidth: (horizontalPadding * 2)
						+ themeColorChip.width
						+ contentSpacing
						+ themeTextColumn.implicitWidth
						+ contentSpacing
						+ themeChevron.implicitWidth
					implicitHeight: 74
					onClicked: themeDialogVisible = !themeDialogVisible

					contentItem: Item {
						implicitWidth: themePickerButton.implicitWidth
						implicitHeight: 40

						Rectangle {
							id: themeColorChip
							width: 40
							height: 40
							radius: 12
							x: themePickerButton.horizontalPadding
							anchors.verticalCenter: parent.verticalCenter
							color: theme.surface
							border.color: themeDialogVisible ? theme.accent : theme.border
							border.width: 1

							Rectangle {
								width: 12
								height: 12
								radius: 6
								x: 8
								y: 8
								color: theme.primary
							}

							Rectangle {
								width: 12
								height: 12
								radius: 6
								x: 20
								y: 8
								color: theme.accent
							}

							Rectangle {
								width: 12
								height: 12
								radius: 6
								x: 14
								y: 20
								color: theme.warning
							}
						}

						Column {
							id: themeTextColumn
							x: themeColorChip.x + themeColorChip.width + themePickerButton.contentSpacing
							anchors.verticalCenter: parent.verticalCenter
							spacing: 2

							Text {
								text: "Choose Theme"
								font.pixelSize: 15
								font.family: theme.fontFamily
								font.weight: 700
								color: theme.foreground
							}

							Text {
								text: ThemeManager.currentThemeFamily
								font.pixelSize: 12
								font.family: theme.fontFamily
								color: themeDialogVisible ? theme.accent : theme.textDisabled
							}
						}

						Text {
							id: themeChevron
							x: themeTextColumn.x + themeTextColumn.implicitWidth + themePickerButton.contentSpacing
							anchors.verticalCenter: parent.verticalCenter
							text: themeDialogVisible ? "▴" : "▾"
							font.pixelSize: 16
							font.family: theme.fontFamily
							color: themeDialogVisible ? theme.accent : theme.textDisabled
						}
					}

					background: Rectangle {
						implicitWidth: themePickerButton.implicitWidth
						implicitHeight: themePickerButton.implicitHeight
						color: themePickerButton.hovered || themeDialogVisible ? theme.hover : theme.background
						border.color: themeDialogVisible ? theme.accent : theme.border
						border.width: 1
						radius: 14

						Rectangle {
							anchors.fill: parent
							anchors.margins: 1
							radius: 13
							color: "transparent"
							border.color: themeDialogVisible ? Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.18) : "transparent"
							border.width: 1
						}

						Rectangle {
							width: parent.width
							height: 4
							radius: 2
							anchors.bottom: parent.bottom
							anchors.bottomMargin: 10
							anchors.horizontalCenter: parent.horizontalCenter
							anchors.leftMargin: 20
							anchors.rightMargin: 20
							color: themeDialogVisible ? theme.accent : theme.primary
							opacity: themePickerButton.hovered || themeDialogVisible ? 0.75 : 0.42
						}
					}
				}
			}
		}
	}

	PanelWindow {
		id: themeDialog
		WlrLayershell.layer: WlrLayer.Overlay
		exclusiveZone: 0
		color: "transparent"
		visible: themeDialogVisible

		anchors {
			top: true
			left: true
			right: true
			bottom: true
		}

		Item {
			anchors.fill: parent
			focus: themeDialogVisible
			Keys.onEscapePressed: themeDialogVisible = false

			Rectangle {
				anchors.fill: parent
				color: theme.shadow
				opacity: 0.34
			}

			MouseArea {
				anchors.fill: parent
				onClicked: themeDialogVisible = false
			}

			Item {
				id: themeDialogCard
				width: 340
				height: themeDialogBody.implicitHeight + 34
				anchors.centerIn: parent

				MouseArea {
					anchors.fill: parent
					onClicked: {}
				}

				Rectangle {
					anchors.fill: parent
					anchors.topMargin: 8
					anchors.leftMargin: 10
					color: theme.shadow
					opacity: 0.2
					radius: 24
				}

				Rectangle {
					anchors.fill: parent
					color: theme.background
					border.color: theme.border
					border.width: 1
					radius: 24

					Column {
						id: themeDialogBody
						anchors.fill: parent
						anchors.margins: 16
						spacing: 10

						Text {
							text: "Choose Theme"
							font.pixelSize: 14
							font.family: theme.fontFamily
							font.weight: 700
							color: theme.textDisabled
						}

						Repeater {
							model: ThemeManager.availableThemeFamilies

							Button {
								required property string modelData
								width: parent.width
								height: 48
								onClicked: {
									ThemeManager.setThemeFamily(modelData)
								}

								contentItem: Row {
									leftPadding: 14
									rightPadding: 14
									spacing: 12

									Text {
										anchors.verticalCenter: parent.verticalCenter
										text: modelData === ThemeManager.currentThemeFamily ? "●" : "○"
										font.pixelSize: 13
										font.family: theme.fontFamily
										color: modelData === ThemeManager.currentThemeFamily ? theme.accent : theme.textDisabled
									}

									Text {
										anchors.verticalCenter: parent.verticalCenter
										text: modelData
										font.pixelSize: 15
										font.family: theme.fontFamily
										font.weight: modelData === ThemeManager.currentThemeFamily ? 700 : 500
										color: theme.foreground
									}
								}

								background: Rectangle {
									radius: 14
									color: parent.hovered || modelData === ThemeManager.currentThemeFamily ? theme.hover : theme.surface
									border.color: modelData === ThemeManager.currentThemeFamily ? theme.accent : theme.border
									border.width: 1
								}
							}
						}
					}
				}
			}
		}
	}

	PanelWindow {
		id: controlPanelHoverArea
		WlrLayershell.layer: WlrLayer.Overlay
		exclusiveZone: 0
		color: "transparent"
		implicitHeight: 5
		implicitWidth: controlPanel.implicitWidth
		property bool containsMouse: topEdgeHover.containsMouse

		mask: Region {
			item: topEdgeRect
		}

		Rectangle {
			id: topEdgeRect
			anchors.fill: parent
			color: "transparent"
		}

		anchors {
			top: true
		}

		MouseArea {
			id: topEdgeHover
			anchors.fill: parent
			hoverEnabled: true
			onContainsMouseChanged: {
				if (containsMouse) {
					controlPanelHideTimer.stop()
					controlPanelVisible = true
				} else {
					controlPanelHideTimer.restart()
				}
			}
		}
	}

	/* Variants { */
	/* 	model: Quickshell.screens */

	PanelWindow {
		//required property var modelData
		//screen: modelData
		id: statusPanel
		property bool collapsed: true
		//WlrLayershell.layer: WlrLayer.Background
		//aboveWindows: true
		//focusable: false
		exclusiveZone: 0
		color: "transparent"
		implicitHeight: 430
		mask:
			Region {
				item: rect
			}
		Rectangle {
			id: rect
			anchors.centerIn: parent
			width: 1
			height: 1
		}

		anchors {
			top: true
			left: true
			right: true
		}

		InternetStatus {
			id: internetStatus
		}
		property var wifi: internetStatus.wifi
		property var ethernet: internetStatus.ethernet

		//implicitWidth: 50

			//Layout.fillHeight: true
		StatusBar {
			id: statusBarWidget
			wifiInfo: statusPanel.wifi
			function popoutForAction(actionType) {
				switch (actionType) {
					case "weather":
						return weatherPopout
					case "clock":
						return calendarPopout
					case "network":
						return wifiPopout
					case "power":
						return powerPopout
					case "vpn":
						return vpnPopout
					case "audio":
						return audioPopout
					default:
						console.log("Unrecognizable actionType value.")
						return null
				}
			}

			function positionPopout(popout, iconMA) {
				const iconCenter = iconMA.mapToItem(null, iconMA.width / 2, iconMA.height)
				popout.setX(iconCenter.x)
				popout.setY(0)
			}

			function releasePopoutMask(popout) {
				if (statusPanel.mask.item === popout) {
					statusPanel.mask.item = rect
				}
			}

			onEnterIcon: (iconMA, actionType) => {
				let popout = popoutForAction(actionType)
				if (!popout) return
				positionPopout(popout, iconMA)
				popout.setShow(true)
				statusPanel.mask.item = popout
			}
			onToggleIcon: (iconMA, actionType) => {
				let popout = popoutForAction(actionType)
				if (!popout) return

				if (popout.showing) {
					popout.hide()
				} else {
					positionPopout(popout, iconMA)
					popout.setShow(true)
					statusPanel.mask.item = popout
				}
			}
			onExitIcon: (actionType) => {
				let popout = popoutForAction(actionType)
				if (!popout) return
				popout.setShow(false)
			}
		}

			Popout {
				id: vpnPopout
				edge: "top"
				onHidden: statusBarWidget.releasePopoutMask(vpnPopout)
				contents: Item {
				implicitWidth: 320
				implicitHeight: vpnPopoutColumn.implicitHeight

				Column {
					id: vpnPopoutColumn
					width: parent.width
					spacing: 12

					Row {
						width: parent.width
						spacing: 12

						Rectangle {
							width: 58
							height: 58
							radius: 12
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Text {
								anchors.centerIn: parent
								text: VpnStatus.vpnInfo.status === "connected" ? "" : ""
								font.pixelSize: 28
								font.family: "Symbols Nerd Font"
								color: VpnStatus.vpnInfo.status === "connected" ? theme.primary : theme.textDisabled
							}
						}

						Column {
							width: parent.width - 70
							anchors.verticalCenter: parent.verticalCenter
							spacing: 3

							Text {
								width: parent.width
								text: VpnStatus.vpnInfo.server !== "" ? VpnStatus.vpnInfo.server : "VPN"
								font.pixelSize: 18
								font.family: theme.fontFamily
								font.weight: 700
								color: theme.foreground
								elide: Text.ElideRight
							}

							Text {
								width: parent.width
								text: VpnStatus.vpnInfo.status
								font.pixelSize: 13
								font.family: theme.fontFamily
								color: VpnStatus.vpnInfo.status === "connected" ? theme.accent : theme.textDisabled
								elide: Text.ElideRight
							}
						}
					}

					Grid {
						width: parent.width
						columns: 2
						columnSpacing: 8
						rowSpacing: 8

						Rectangle {
							width: (vpnPopoutColumn.width - 8) / 2
							height: 58
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Row {
								anchors.centerIn: parent
								spacing: 8
								Text { anchors.verticalCenter: parent.verticalCenter; text: "󰌗"; font.pixelSize: 18; font.family: "Symbols Nerd Font"; color: theme.accent }
								Column {
									anchors.verticalCenter: parent.verticalCenter
									spacing: 1
									Text { text: "Protocol"; font.pixelSize: 11; font.family: theme.fontFamily; color: theme.textDisabled }
									Text { text: VpnStatus.vpnInfo.protocol !== "" ? VpnStatus.vpnInfo.protocol : "--"; font.pixelSize: 15; font.family: "IBM Plex Mono"; font.weight: 600; color: theme.foreground }
								}
							}
						}

						Rectangle {
							width: (vpnPopoutColumn.width - 8) / 2
							height: 58
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Row {
								anchors.centerIn: parent
								spacing: 8
								Text { anchors.verticalCenter: parent.verticalCenter; text: "󰩟"; font.pixelSize: 18; font.family: "Symbols Nerd Font"; color: theme.accent }
								Column {
									anchors.verticalCenter: parent.verticalCenter
									spacing: 1
									Text { text: "IP"; font.pixelSize: 11; font.family: theme.fontFamily; color: theme.textDisabled }
									Text { text: VpnStatus.vpnInfo.ip !== "" ? VpnStatus.vpnInfo.ip : "--"; font.pixelSize: 15; font.family: "IBM Plex Mono"; font.weight: 600; color: theme.foreground }
								}
							}
						}

						Rectangle {
							width: (vpnPopoutColumn.width - 8) / 2
							height: 58
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Row {
								anchors.centerIn: parent
								spacing: 8
								Text { anchors.verticalCenter: parent.verticalCenter; text: "󰇖"; font.pixelSize: 18; font.family: "Symbols Nerd Font"; color: theme.accent }
								Column {
									anchors.verticalCenter: parent.verticalCenter
									spacing: 1
									Text { text: "DNS"; font.pixelSize: 11; font.family: theme.fontFamily; color: theme.textDisabled }
									Text { text: VpnStatus.vpnInfo.dns !== "" ? VpnStatus.vpnInfo.dns : "--"; font.pixelSize: 13; font.family: "IBM Plex Mono"; font.weight: 600; color: theme.foreground }
								}
							}
						}

						Rectangle {
							width: (vpnPopoutColumn.width - 8) / 2
							height: 58
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Row {
								anchors.centerIn: parent
								spacing: 8
								Text { anchors.verticalCenter: parent.verticalCenter; text: "󰓅"; font.pixelSize: 18; font.family: "Symbols Nerd Font"; color: theme.accent }
								Column {
									anchors.verticalCenter: parent.verticalCenter
									spacing: 1
									Text { text: "Throughput"; font.pixelSize: 11; font.family: theme.fontFamily; color: theme.textDisabled }
									Text { text: VpnStatus.vpnInfo.throughput !== "" ? VpnStatus.vpnInfo.throughput : "--"; font.pixelSize: 13; font.family: "IBM Plex Mono"; font.weight: 600; color: theme.foreground }
								}
							}
						}
					}

					Rectangle {
						width: parent.width
						height: 40
						radius: 8
						color: theme.surface
						border.width: 1
						border.color: theme.border

						Text {
							anchors.centerIn: parent
							text: "Connected " + (VpnStatus.vpnInfo.connected !== "" ? VpnStatus.vpnInfo.connected : "--")
							font.pixelSize: 12
							font.family: theme.fontFamily
							color: theme.textDisabled
						}
					}

					Button {
						visible: VpnStatus.vpnInfo.status === "connected"
						text: "Disconnect"
						onClicked: stopVpnProc.running = true

						background: Rectangle {
							implicitWidth: 120
							implicitHeight: 38
							color: parent.hovered ? theme.hover : theme.surface
							border.color: theme.border
							border.width: 1
							radius: 8
						}

						contentItem: Text {
							text: parent.text
							font.pixelSize: 14
							font.family: theme.fontFamily
							color: theme.foreground
							horizontalAlignment: Text.AlignHCenter
							verticalAlignment: Text.AlignVCenter
						}
					}
				}
			}
		}

		Process {
			id: stopVpnProc
			command: ["nxcli", "disconnect"]
		}

			Popout {
				id: audioPopout
				edge: "top"
				onHidden: statusBarWidget.releasePopoutMask(audioPopout)
				contents: Item {
				implicitWidth: 340
				implicitHeight: audioPopoutColumn.implicitHeight

				Column {
					id: audioPopoutColumn
					width: parent.width
					spacing: 12

					Row {
						width: parent.width
						spacing: 12

						Rectangle {
							width: 58
							height: 58
							radius: 12
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Text {
								anchors.centerIn: parent
								text: AudioStatus.outputIcon()
								font.pixelSize: 30
								font.family: "Symbols Nerd Font"
								color: AudioStatus.outputEnabled ? theme.primary : theme.textDisabled
							}
						}

						Column {
							width: parent.width - 70
							anchors.verticalCenter: parent.verticalCenter
							spacing: 3

							Text {
								width: parent.width
								text: AudioStatus.displayName(AudioStatus.sink)
								font.pixelSize: 18
								font.family: theme.fontFamily
								font.weight: 700
								color: theme.foreground
								elide: Text.ElideRight
							}

							Text {
								width: parent.width
								text: AudioStatus.hasInput
									? "Mic " + (AudioStatus.inputEnabled ? "on" : "off") + " · " + AudioStatus.inputVolume + "%"
									: "No input device"
								font.pixelSize: 13
								font.family: theme.fontFamily
								color: theme.textDisabled
								elide: Text.ElideRight
							}
						}
					}

					AudioSection {
						width: parent.width
						title: "Output"
						volumeLabel: "Vol"
						devices: AudioStatus.outputDevices
						currentNode: AudioStatus.sink
						available: AudioStatus.hasOutput
						active: AudioStatus.outputEnabled
						volume: AudioStatus.outputVolume
						accentColor: theme.primary
						onToggleRequested: AudioStatus.toggleOutputMute()
						onDeviceSelected: nodeName => AudioStatus.setDefaultOutput(nodeName)
						onVolumeRequested: value => AudioStatus.setOutputVolume(value)
					}

					AudioSection {
						width: parent.width
						title: "Input"
						volumeLabel: "Gain"
						devices: AudioStatus.inputDevices
						currentNode: AudioStatus.source
						available: AudioStatus.hasInput
						active: AudioStatus.inputEnabled
						volume: AudioStatus.inputVolume
						accentColor: theme.accent
						onToggleRequested: AudioStatus.toggleInputMute()
						onDeviceSelected: nodeName => AudioStatus.setDefaultInput(nodeName)
						onVolumeRequested: value => AudioStatus.setInputVolume(value)
					}
				}
			}
		}

			Popout {
				id: weatherPopout
				edge: "top"
				onHidden: statusBarWidget.releasePopoutMask(weatherPopout)
				contents: Item {
				implicitWidth: 320
				implicitHeight: weatherPopoutColumn.implicitHeight

				Column {
					id: weatherPopoutColumn
					width: parent.width
					spacing: 12

					Row {
						width: parent.width
						spacing: 12

						Rectangle {
							width: 58
							height: 58
							radius: 12
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Text {
								anchors.centerIn: parent
								text: statusBarWidget.weatherConditionIcon
								font.pixelSize: 30
								font.family: "Symbols Nerd Font"
								color: theme.primary
							}
						}

						Column {
							width: parent.width - 70
							anchors.verticalCenter: parent.verticalCenter
							spacing: 3

							Text {
								width: parent.width
								text: statusBarWidget.weatherLocation
								font.pixelSize: 18
								font.family: theme.fontFamily
								font.weight: 700
								color: theme.foreground
								elide: Text.ElideRight
							}

							Text {
								width: parent.width
								text: statusBarWidget.weatherCondition
								font.pixelSize: 13
								font.family: theme.fontFamily
								color: theme.textDisabled
								elide: Text.ElideRight
							}
						}
					}

					Row {
						width: parent.width
						spacing: 10

						Text {
							id: weatherTemperatureText
							text: statusBarWidget.weatherTemperature
							font.pixelSize: 42
							font.family: "IBM Plex Mono"
							font.weight: 600
							color: theme.foreground
						}

						Column {
							width: parent.width - weatherTemperatureText.implicitWidth - 10
							anchors.verticalCenter: parent.verticalCenter
							spacing: 4

							Text {
								width: parent.width
								text: "Apparent " + statusBarWidget.weatherFeelsLike
								font.pixelSize: 14
								font.family: "IBM Plex Mono"
								color: theme.foreground
								elide: Text.ElideRight
							}

							Text {
								width: parent.width
								text: statusBarWidget.weatherConditionType
								font.pixelSize: 13
								font.family: theme.fontFamily
								font.weight: 600
								color: theme.accent
								elide: Text.ElideRight
							}
						}
					}

					Grid {
						width: parent.width
						columns: 2
						columnSpacing: 8
						rowSpacing: 8

						Rectangle {
							width: (weatherPopoutColumn.width - 8) / 2
							height: 58
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Row {
								anchors.centerIn: parent
								spacing: 8

								Text {
									anchors.verticalCenter: parent.verticalCenter
									text: ""
									font.pixelSize: 18
									font.family: "Symbols Nerd Font"
									color: theme.accent
								}

								Column {
									anchors.verticalCenter: parent.verticalCenter
									spacing: 1
									Text { text: "Humidity"; font.pixelSize: 11; font.family: theme.fontFamily; color: theme.textDisabled }
									Text { text: statusBarWidget.weatherHumidity; font.pixelSize: 16; font.family: "IBM Plex Mono"; font.weight: 600; color: theme.foreground }
								}
							}
						}

						Rectangle {
							width: (weatherPopoutColumn.width - 8) / 2
							height: 58
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Row {
								anchors.centerIn: parent
								spacing: 8

								Text {
									anchors.verticalCenter: parent.verticalCenter
									text: statusBarWidget.weatherIsRaining === "Yes" ? "󰖖" : "󰖕"
									font.pixelSize: 18
									font.family: "Symbols Nerd Font"
									color: statusBarWidget.weatherIsRaining === "Yes" ? theme.primary : theme.accent
								}

								Column {
									anchors.verticalCenter: parent.verticalCenter
									spacing: 1
									Text { text: "Rain"; font.pixelSize: 11; font.family: theme.fontFamily; color: theme.textDisabled }
									Text { text: statusBarWidget.weatherRain; font.pixelSize: 16; font.family: "IBM Plex Mono"; font.weight: 600; color: theme.foreground }
								}
							}
						}

						Rectangle {
							width: (weatherPopoutColumn.width - 8) / 2
							height: 58
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Row {
								anchors.centerIn: parent
								spacing: 8

								Text {
									anchors.verticalCenter: parent.verticalCenter
									text: ""
									font.pixelSize: 18
									font.family: "Symbols Nerd Font"
									color: theme.accent
								}

								Column {
									anchors.verticalCenter: parent.verticalCenter
									spacing: 1
									Text { text: "Clouds"; font.pixelSize: 11; font.family: theme.fontFamily; color: theme.textDisabled }
									Text { text: statusBarWidget.weatherCloudCover; font.pixelSize: 16; font.family: "IBM Plex Mono"; font.weight: 600; color: theme.foreground }
								}
							}
						}

						Rectangle {
							width: (weatherPopoutColumn.width - 8) / 2
							height: 58
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Row {
								anchors.centerIn: parent
								spacing: 8

								Text {
									anchors.verticalCenter: parent.verticalCenter
									text: "󰖝"
									font.pixelSize: 18
									font.family: "Symbols Nerd Font"
									color: theme.accent
								}

								Column {
									anchors.verticalCenter: parent.verticalCenter
									spacing: 1
									Text { text: "Wind"; font.pixelSize: 11; font.family: theme.fontFamily; color: theme.textDisabled }
									Text { text: statusBarWidget.weatherWindSpeed; font.pixelSize: 16; font.family: "IBM Plex Mono"; font.weight: 600; color: theme.foreground }
								}
							}
						}
					}

					Rectangle {
						width: parent.width
						height: 34
						radius: 8
						color: theme.surface
						border.width: 1
						border.color: theme.border

						Text {
							anchors.centerIn: parent
							text: "Updated " + statusBarWidget.weatherUpdatedAt
							font.pixelSize: 12
							font.family: theme.fontFamily
							color: theme.textDisabled
						}
					}
				}
			}
		}

			Popout {
				id: calendarPopout
				edge: "top"
				onHidden: statusBarWidget.releasePopoutMask(calendarPopout)
				contents: Item {
				id: calendarPopoutContent
				property date displayedDate: new Date()
				implicitWidth: 300
				implicitHeight: calendarPopoutColumn.implicitHeight

				function monthName() {
					return Qt.locale().standaloneMonthName(displayedDate.getMonth(), Locale.LongFormat)
				}

				Column {
					id: calendarPopoutColumn
					width: parent.width
					spacing: 12

					Row {
						width: parent.width
						spacing: 12

						Rectangle {
							width: 58
							height: 58
							radius: 12
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Column {
								anchors.centerIn: parent
								spacing: 0

								Text {
									anchors.horizontalCenter: parent.horizontalCenter
									text: Qt.locale().standaloneMonthName(calendarPopoutContent.displayedDate.getMonth(), Locale.ShortFormat).toUpperCase()
									font.pixelSize: 10
									font.family: theme.fontFamily
									font.weight: 700
									color: theme.textDisabled
								}

								Text {
									anchors.horizontalCenter: parent.horizontalCenter
									text: calendarPopoutContent.displayedDate.getDate()
									font.pixelSize: 24
									font.family: "IBM Plex Mono"
									font.weight: 700
									color: theme.primary
								}
							}
						}

						Column {
							width: parent.width - 70
							anchors.verticalCenter: parent.verticalCenter
							spacing: 3

							Text {
								width: parent.width
								text: calendarPopoutContent.monthName() + " " + calendarPopoutContent.displayedDate.getFullYear()
								font.pixelSize: 18
								font.family: theme.fontFamily
								font.weight: 700
								color: theme.foreground
								elide: Text.ElideRight
							}

							Text {
								width: parent.width
								text: Qt.formatDate(calendarPopoutContent.displayedDate, "dddd, d MMMM")
								font.pixelSize: 13
								font.family: theme.fontFamily
								color: theme.textDisabled
								elide: Text.ElideRight
							}
						}
					}

					Row {
						width: parent.width
						spacing: 8

						Rectangle {
							width: 40
							height: 34
							radius: 8
							color: calendarPrevMouseArea.containsMouse ? theme.hover : theme.surface
							border.width: 1
							border.color: theme.border

							Text {
								anchors.centerIn: parent
								text: "󰅁"
								font.pixelSize: 16
								font.family: "Symbols Nerd Font"
								color: theme.foreground
							}

							MouseArea {
								id: calendarPrevMouseArea
								anchors.fill: parent
								hoverEnabled: true
								onClicked: calendarPopoutContent.displayedDate = new Date(calendarPopoutContent.displayedDate.getFullYear(), calendarPopoutContent.displayedDate.getMonth() - 1, 1)
							}
						}

						Rectangle {
							width: parent.width - 96
							height: 34
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Text {
								anchors.centerIn: parent
								text: calendarPopoutContent.monthName() + " " + calendarPopoutContent.displayedDate.getFullYear()
								font.pixelSize: 14
								font.family: "IBM Plex Mono"
								font.weight: 600
								color: theme.foreground
							}
						}

						Rectangle {
							width: 40
							height: 34
							radius: 8
							color: calendarNextMouseArea.containsMouse ? theme.hover : theme.surface
							border.width: 1
							border.color: theme.border

							Text {
								anchors.centerIn: parent
								text: "󰅂"
								font.pixelSize: 16
								font.family: "Symbols Nerd Font"
								color: theme.foreground
							}

							MouseArea {
								id: calendarNextMouseArea
								anchors.fill: parent
								hoverEnabled: true
								onClicked: calendarPopoutContent.displayedDate = new Date(calendarPopoutContent.displayedDate.getFullYear(), calendarPopoutContent.displayedDate.getMonth() + 1, 1)
							}
						}
					}

					DayOfWeekRow {
						width: parent.width
						locale: Qt.locale()
						delegate: Text {
							required property string shortName
							text: shortName
							font.pixelSize: 11
							font.family: theme.fontFamily
							font.weight: 700
							color: theme.textDisabled
							horizontalAlignment: Text.AlignHCenter
							verticalAlignment: Text.AlignVCenter
						}
					}

					MonthGrid {
						width: parent.width
						month: calendarPopoutContent.displayedDate.getMonth()
						year: calendarPopoutContent.displayedDate.getFullYear()
						locale: Qt.locale()

						delegate: Rectangle {
							required property var model
							readonly property bool isToday: model.today
							readonly property bool isCurrentMonth: model.month === calendarPopoutContent.displayedDate.getMonth()

							implicitWidth: 38
							implicitHeight: 34
							radius: 8
							color: isToday ? theme.primary : "transparent"
							border.width: 0

							Text {
								anchors.centerIn: parent
								text: model.day
								font.pixelSize: 13
								font.family: "IBM Plex Mono"
								font.weight: isToday ? 700 : 500
								color: isToday ? theme.background : (isCurrentMonth ? theme.foreground : theme.textDisabled)
							}
						}
					}
				}
			}
		}

			Popout {
				id: powerPopout
				edge: "top"
				onHidden: statusBarWidget.releasePopoutMask(powerPopout)
				contents: Item {
				implicitWidth: 250
				implicitHeight: powerPopoutColumn.implicitHeight

				Column {
					id: powerPopoutColumn
					width: parent.width
					spacing: 12

					Row {
						width: parent.width
						spacing: 12

						Rectangle {
							width: 58
							height: 58
							radius: 12
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Text {
								anchors.centerIn: parent
								text: "⏻"
								font.pixelSize: 28
								font.family: "Symbols Nerd Font"
								color: theme.negative
							}
						}

						Column {
							width: parent.width - 70
							anchors.verticalCenter: parent.verticalCenter
							spacing: 3

							Text {
								width: parent.width
								text: "Power"
								font.pixelSize: 18
								font.family: theme.fontFamily
								font.weight: 700
								color: theme.foreground
							}

							Text {
								width: parent.width
								text: "Shutdown, reboot, or suspend"
								font.pixelSize: 13
								font.family: theme.fontFamily
								color: theme.textDisabled
							}
						}
					}

					Row {
						width: parent.width
						spacing: 8

						Rectangle {
							width: (powerPopoutColumn.width - 16) / 3
							height: 90
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							MouseArea {
								anchors.fill: parent
								hoverEnabled: true
								onClicked: {
									powerCmd.command = ["hyprshutdown", "-p", "systemctl poweroff"]
									powerCmd.running = true
								}
							}

							Column {
								anchors.centerIn: parent
								spacing: 6
								Text { anchors.horizontalCenter: parent.horizontalCenter; text: "⭘"; font.pixelSize: 26; font.family: "Symbols Nerd Font"; color: theme.negative }
								Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Shutdown"; font.pixelSize: 12; font.family: theme.fontFamily; color: theme.foreground }
							}
						}

						Rectangle {
							width: (powerPopoutColumn.width - 16) / 3
							height: 90
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							MouseArea {
								anchors.fill: parent
								hoverEnabled: true
								onClicked: {
									powerCmd.command = ["hyprshutdown", "-t", "Restarting...", "-p", "systemctl reboot"]
									powerCmd.running = true
								}
							}

							Column {
								anchors.centerIn: parent
								spacing: 6
								Text { anchors.horizontalCenter: parent.horizontalCenter; text: "󰜉"; font.pixelSize: 26; font.family: "Symbols Nerd Font"; color: theme.accent }
								Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Reboot"; font.pixelSize: 12; font.family: theme.fontFamily; color: theme.foreground }
							}
						}

						Rectangle {
							width: (powerPopoutColumn.width - 16) / 3
							height: 90
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							MouseArea {
								anchors.fill: parent
								hoverEnabled: true
								onClicked: {
									powerCmd.command = ["systemctl", "suspend"]
									powerCmd.running = true
								}
							}

							Column {
								anchors.centerIn: parent
								spacing: 6
								Text { anchors.horizontalCenter: parent.horizontalCenter; text: "⏾"; font.pixelSize: 26; font.family: "Symbols Nerd Font"; color: theme.warning }
								Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Suspend"; font.pixelSize: 12; font.family: theme.fontFamily; color: theme.foreground }
							}
						}
					}
				}
			}
		}

		Process {
			id: powerCmd
		}

			Popout {
				id: wifiPopout
				edge: "top"
				onHidden: statusBarWidget.releasePopoutMask(wifiPopout)
				contents: Item {
				implicitWidth: 300
				implicitHeight: networkPopoutColumn.implicitHeight

				Column {
					id: networkPopoutColumn
					width: parent.width
					spacing: 12

					Row {
						width: parent.width
						spacing: 12

						Rectangle {
							width: 58
							height: 58
							radius: 12
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Text {
								anchors.centerIn: parent
								text: statusPanel.wifi.ip !== "" ? "󰖩" : "󰖪"
								font.pixelSize: 30
								font.family: "Symbols Nerd Font"
								color: statusPanel.wifi.ip !== "" ? theme.accent : theme.textDisabled
							}
						}

						Column {
							width: parent.width - 70
							anchors.verticalCenter: parent.verticalCenter
							spacing: 3

							Text {
								width: parent.width
								text: statusPanel.wifi.ssid !== "" ? statusPanel.wifi.ssid : "Disconnected"
								font.pixelSize: 18
								font.family: theme.fontFamily
								font.weight: 700
								color: theme.foreground
								elide: Text.ElideRight
							}

							Text {
								width: parent.width
								text: statusPanel.wifi.ip !== "" ? "Wi-Fi connected" : "No active Wi-Fi connection"
								font.pixelSize: 13
								font.family: theme.fontFamily
								color: theme.textDisabled
								elide: Text.ElideRight
							}
						}
					}

					Rectangle {
						width: parent.width
						height: 58
						radius: 8
						color: theme.surface
						border.width: 1
						border.color: theme.border

						Row {
							anchors.centerIn: parent
							spacing: 10

							Text {
								anchors.verticalCenter: parent.verticalCenter
								text: "󰩟"
								font.pixelSize: 20
								font.family: "Symbols Nerd Font"
								color: theme.primary
							}

							Column {
								anchors.verticalCenter: parent.verticalCenter
								spacing: 1
								Text { text: "IP address"; font.pixelSize: 11; font.family: theme.fontFamily; color: theme.textDisabled }
								Text {
									text: statusPanel.wifi.ip !== "" ? statusPanel.wifi.ip : "--"
									font.pixelSize: 18
									font.family: "IBM Plex Mono"
									font.weight: 600
									color: theme.foreground
								}
							}
						}
					}

					Grid {
						width: parent.width
						columns: 2
						columnSpacing: 8
						rowSpacing: 8

						Rectangle {
							width: (networkPopoutColumn.width - 8) / 2
							height: 58
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Row {
								anchors.centerIn: parent
								spacing: 8

								Text {
									anchors.verticalCenter: parent.verticalCenter
									text: "󰈀"
									font.pixelSize: 18
									font.family: "Symbols Nerd Font"
									color: theme.accent
								}

								Column {
									anchors.verticalCenter: parent.verticalCenter
									spacing: 1
									Text { text: "Interface"; font.pixelSize: 11; font.family: theme.fontFamily; color: theme.textDisabled }
									Text { text: statusPanel.wifi.interfaceName !== "" ? statusPanel.wifi.interfaceName : "--"; font.pixelSize: 15; font.family: "IBM Plex Mono"; font.weight: 600; color: theme.foreground }
								}
							}
						}

						Rectangle {
							width: (networkPopoutColumn.width - 8) / 2
							height: 58
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Row {
								anchors.centerIn: parent
								spacing: 8

								Text {
									anchors.verticalCenter: parent.verticalCenter
									text: "󰤨"
									font.pixelSize: 18
									font.family: "Symbols Nerd Font"
									color: theme.accent
								}

								Column {
									anchors.verticalCenter: parent.verticalCenter
									spacing: 1
									Text { text: "Signal"; font.pixelSize: 11; font.family: theme.fontFamily; color: theme.textDisabled }
									Text { text: statusPanel.wifi.signalStrength > 0 ? statusPanel.wifi.signalStrength + "%" : "--"; font.pixelSize: 16; font.family: "IBM Plex Mono"; font.weight: 600; color: theme.foreground }
								}
							}
						}

						Rectangle {
							width: (networkPopoutColumn.width - 8) / 2
							height: 58
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Row {
								anchors.centerIn: parent
								spacing: 8

								Text {
									anchors.verticalCenter: parent.verticalCenter
									text: "󰓅"
									font.pixelSize: 18
									font.family: "Symbols Nerd Font"
									color: theme.accent
								}

								Column {
									anchors.verticalCenter: parent.verticalCenter
									spacing: 1
									Text { text: "Speed"; font.pixelSize: 11; font.family: theme.fontFamily; color: theme.textDisabled }
									Text { text: statusPanel.wifi.speed > 0 ? statusPanel.wifi.speed + " Mb/s" : "--"; font.pixelSize: 16; font.family: "IBM Plex Mono"; font.weight: 600; color: theme.foreground }
								}
							}
						}

						Rectangle {
							width: (networkPopoutColumn.width - 8) / 2
							height: 58
							radius: 8
							color: theme.surface
							border.width: 1
							border.color: theme.border

							Row {
								anchors.centerIn: parent
								spacing: 8

								Text {
									anchors.verticalCenter: parent.verticalCenter
									text: "󰌘"
									font.pixelSize: 18
									font.family: "Symbols Nerd Font"
									color: theme.accent
								}

								Column {
									anchors.verticalCenter: parent.verticalCenter
									spacing: 1
									Text { text: "Gateway"; font.pixelSize: 11; font.family: theme.fontFamily; color: theme.textDisabled }
									Text { text: statusPanel.wifi.gateway !== "" ? statusPanel.wifi.gateway : "--"; font.pixelSize: 14; font.family: "IBM Plex Mono"; font.weight: 600; color: theme.foreground }
								}
							}
						}
					}

					Rectangle {
						width: parent.width
						height: 34
						radius: 8
						color: theme.surface
						border.width: 1
						border.color: theme.border

						Text {
							anchors.centerIn: parent
							text: "Latency " + (statusPanel.wifi.latency > 0 ? statusPanel.wifi.latency + " ms" : "--") + "  •  Loss " + statusPanel.wifi.packetLoss + "%"
							font.pixelSize: 12
							font.family: theme.fontFamily
							color: theme.textDisabled
						}
					}
				}
			}
		}
	}

	PanelWindow {
		id: notiPanel
		exclusiveZone: 0
		color: "transparent"
		implicitWidth: 376
		visible: hasNotifications
		property int maxStackHeight: Math.floor(Screen.height * 0.72)
		readonly property int notificationCount: notiServer.trackedNotifications.values.length
		readonly property bool hasNotifications: notificationCount > 0

		function clearNotificationList() {
			var notifications = []
			for (var i = 0; i < notiServer.trackedNotifications.values.length; i++) {
				notifications.push(notiServer.trackedNotifications.values[i])
			}

			for (var j = 0; j < notifications.length; j++) {
				if (notifications[j]) {
					notifications[j].dismiss()
				}
			}
		}

		mask: Region {
			item: {
				if (notiPanel.hasNotifications) {
					return notiListLayout
				} else {
					return clickThroughZoneNotiPanel
				}
			}

		}

		Rectangle {
			id: clickThroughZoneNotiPanel
			anchors.centerIn: parent
			width: 1
			height: 1
		}

		anchors {
			top: true
			right: true
			bottom: true
		}

		Component {
			id: notiDelegate
			Item {
				id: notiDelegateItem
				readonly property QtObject theme: ThemeManager.currentTheme || Theme
				readonly property bool actionable: !!notiItem
				property bool hovered: notiMouseArea.containsMouse

				required property Notification modelData
				readonly property Notification notiItem: modelData
				/* required property string title */
				/* required property string body */
				width: notiListView.width

				implicitHeight: cardShell.implicitHeight + 4

				Timer {
					id: notiTimeout
					interval: notiItem && notiItem.expireTimeout > 0 ? notiItem.expireTimeout : 30000
					running: notiItem && notiItem.expireTimeout !== 0
					repeat: false
					onTriggered: {
						if (!notiItem) return
						notiItem.expire()
					}
				}

				MouseArea {
					id: notiMouseArea
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor

					onClicked: {
						if (!notiItem) {
							console.error("Error: notiItem is null or undefined")
							return
						}
						
						notiItem.dismiss()
					}
				}

				Item {
					id: cardShell
					anchors.fill: parent
					anchors.margins: 2
					implicitHeight: cardFrame.implicitHeight + 2

					Rectangle {
						anchors.fill: cardFrame
						anchors.topMargin: 6
						anchors.leftMargin: 8
						color: theme.shadow
						opacity: notiDelegateItem.hovered ? 0.24 : 0.14
						radius: 22
					}

					Rectangle {
						id: cardFrame
						width: parent.width - 8
						implicitHeight: cardContent.implicitHeight + 28
						anchors.horizontalCenter: parent.horizontalCenter
						color: notiDelegateItem.hovered ? theme.hover : theme.background
						border.color: notiDelegateItem.hovered ? theme.accent : theme.border
						border.width: 1
						radius: 18

						Rectangle {
							width: 6
							radius: 3
							anchors.left: parent.left
							anchors.leftMargin: 10
							anchors.top: parent.top
							anchors.bottom: parent.bottom
							anchors.topMargin: 12
							anchors.bottomMargin: 12
							color: theme.accent
							opacity: notiDelegateItem.hovered ? 0.9 : 0.7
						}

						Item {
							id: cardContent
							anchors.fill: parent
							anchors.margins: 14
							anchors.leftMargin: 28
							implicitHeight: notiLayout.implicitHeight

							ColumnLayout {
								id: notiLayout
								width: parent.width
								spacing: 10

								RowLayout {
									Layout.fillWidth: true
									spacing: 10

									Rectangle {
										implicitWidth: 32
										implicitHeight: 32
										radius: 10
										color: theme.surface
										border.color: theme.border
										border.width: 1

										Text {
											anchors.centerIn: parent
											text: "󰂚"
											font.pixelSize: 16
											font.family: "Symbols Nerd Font"
											color: theme.accent
										}
									}

									ColumnLayout {
										Layout.fillWidth: true
										spacing: 2

										Text {
											id: title
											text: notiItem ? notiItem.summary || "Notification" : ""
											font.pixelSize: 16
											font.family: theme.fontFamily
											font.weight: 700
											color: theme.foreground
											wrapMode: Text.Wrap
											maximumLineCount: 2
											elide: Text.ElideRight
											Layout.fillWidth: true
											enabled: !!notiItem
											visible: !!notiItem
										}

											Text {
												text: notiItem ? notiItem.appName || "" : ""
												font.pixelSize: 11
												font.family: theme.fontFamily
												color: theme.textDisabled
												opacity: 0.85
												visible: text !== ""
											}
									}
								}

								Rectangle {
									Layout.fillWidth: true
									implicitHeight: bodyText.implicitHeight + 18
									radius: 12
									color: theme.surface
									border.color: theme.border
									border.width: 1
									visible: bodyText.text !== ""

									Text {
										id: bodyText
										anchors.fill: parent
										anchors.margins: 10
										text: notiItem ? notiItem.body || "" : ""
										font.pixelSize: 14
										font.family: theme.fontFamily
										color: theme.foreground
										wrapMode: Text.Wrap
										clip: false
										enabled: !!notiItem
									}
								}

								RowLayout {
									id: notiActionBtnLayout
									Layout.fillWidth: true
									spacing: 8
									enabled: !!notiItem
									visible: !!notiItem

									Repeater {
										model: notiItem ? notiItem.actions || [] : []

										Button {
											id: notiItemActionBtn
											text: modelData.text
											Layout.fillWidth: true

											onClicked: {
												if (!modelData || typeof modelData.invoke !== 'function') {
													console.error("Invalid notification action")
													return
												}
												console.log("Invoking action for notification")
												modelData.invoke()
											}

											contentItem: Text {
												text: notiItemActionBtn.text
												font.pixelSize: 13
												font.family: theme.fontFamily
												font.weight: 700
												horizontalAlignment: Text.AlignHCenter
												verticalAlignment: Text.AlignVCenter
												color: theme.foreground
											}

											background: Rectangle {
												implicitHeight: 38
												radius: 11
												color: notiItemActionBtn.hovered ? theme.hover : theme.surface
												border.color: notiItemActionBtn.hovered ? theme.accent : theme.border
												border.width: 1
											}
										}
									}
								}
							}
						}
					}
				}
			}
		}

			Item {
				id: notiListLayout
				anchors.top: notiPanel.top
				anchors.left: parent.left
				anchors.right: parent.right
				anchors.topMargin: 14
				anchors.leftMargin: 12
				anchors.rightMargin: 12
				height: notiPanelSurface.height + 8

				Rectangle {
					x: 6
					y: 8
					width: notiPanelSurface.width
					height: notiPanelSurface.height
					color: theme.shadow
					opacity: 0.18
					radius: notiPanelSurface.radius
				}

				Rectangle {
					id: notiPanelSurface
					width: parent.width - 6
					height: notiPanelContent.implicitHeight + 24
					color: theme.surface
					border.color: theme.border
					border.width: 1
					radius: 22
					clip: true

					Rectangle {
						anchors.top: parent.top
						anchors.left: parent.left
						anchors.right: parent.right
						height: 4
						color: theme.accent
						opacity: 0.72
					}

					ColumnLayout {
						id: notiPanelContent
						anchors.fill: parent
						anchors.margins: 12
						anchors.topMargin: 16
						spacing: 10

						RowLayout {
							id: notiPanelHeader
							Layout.fillWidth: true
							spacing: 10

							Rectangle {
								implicitWidth: 34
								implicitHeight: 34
								radius: 11
								color: theme.hover
								border.color: theme.border
								border.width: 1

								Text {
									anchors.centerIn: parent
									text: "󰂚"
									font.pixelSize: 16
									font.family: "Symbols Nerd Font"
									color: theme.accent
								}
							}

							ColumnLayout {
								Layout.fillWidth: true
								spacing: 1

								Text {
									text: "Notifications"
									font.pixelSize: 14
									font.family: theme.fontFamily
									font.weight: 800
									color: theme.foreground
								}

								Text {
									text: notiPanel.notificationCount + (notiPanel.notificationCount === 1 ? " item" : " items")
									font.pixelSize: 11
									font.family: theme.fontFamily
									color: theme.textDisabled
								}
							}

							Button {
								id: clearNotificationsBtn
								implicitWidth: 36
								implicitHeight: 36
								onClicked: notiPanel.clearNotificationList()
								ToolTip.delay: 500
								ToolTip.visible: hovered
								ToolTip.text: "Clear all"

								contentItem: Text {
									text: "󰆴"
									font.pixelSize: 16
									font.family: "Symbols Nerd Font"
									horizontalAlignment: Text.AlignHCenter
									verticalAlignment: Text.AlignVCenter
									color: clearNotificationsBtn.hovered ? theme.negative : theme.textDisabled
								}

								background: Rectangle {
									radius: 11
									color: clearNotificationsBtn.hovered ? theme.hover : theme.background
									border.color: clearNotificationsBtn.hovered ? theme.negative : theme.border
									border.width: 1
								}
							}
						}

						ListView {
							id: notiListView
							Layout.fillWidth: true
							Layout.preferredHeight: Math.min(contentHeight, Math.max(120, notiPanel.maxStackHeight - notiPanelHeader.implicitHeight - 56))
							Layout.maximumHeight: Math.max(120, notiPanel.maxStackHeight - notiPanelHeader.implicitHeight - 56)
							clip: true
							boundsBehavior: Flickable.StopAtBounds
							spacing: 6
							model: notiServer.trackedNotifications
							delegate: notiDelegate
						}
					}
				}
			}


		NotificationServer {
			id: notiServer
			bodySupported: true
			actionsSupported: true
			imageSupported: true
			//persistentSupported: true
			keepOnReload: true

			onNotification:  (notification) => {
				const notif = notification
				console.log("Received noti:" + notification.summary + ", with timeout: " + notification.expireTimeout)
				notif.tracked = true
			}
		}
	}
}
