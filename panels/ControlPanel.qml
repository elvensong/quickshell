import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import "../services"

// Clock, light/dark switch and theme picker that slides down when the pointer touches the top edge.
Scope {
	readonly property QtObject theme: ThemeManager.currentTheme
	property bool controlPanelVisible: false
	property bool themeDialogVisible: false
	signal wallpaperRequested()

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
		// 0 = tucked above the screen edge, 1 = fully shown. The window stays mapped until the slide-out finishes.
		property real reveal: controlPanelVisible ? 1 : 0
		visible: reveal > 0

		Behavior on reveal {
			NumberAnimation {
				duration: 450
				easing.type: Easing.InOutCubic
			}
		}

		anchors {
			top: true
		}

		Item {
			id: controlPanelContent
			anchors.horizontalCenter: parent.horizontalCenter
			width: parent.width
			height: parent.height
			y: -height * (1 - controlPanel.reveal)
			opacity: controlPanel.reveal

			Item {
				id: controlPanelBg
				anchors.fill: parent
				clip: true

				Rectangle {
					anchors.fill: parent
					anchors.topMargin: -theme.popout.bottomRightRadius
					y: 6
					color: theme.shadow
					opacity: 0.18
					radius: theme.popout.bottomRightRadius + 4
				}

				Rectangle {
					anchors.fill: parent
					anchors.margins: 1
					anchors.topMargin: -theme.popout.bottomRightRadius
					color: theme.surface
					border.color: theme.border
					border.width: 1
					radius: theme.popout.bottomRightRadius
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
							font.family: theme.monoFont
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
								font.family: theme.iconFont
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

				Button {
					id: wallpaperButton
					implicitHeight: 74
					leftPadding: 16
					rightPadding: 18
					onClicked: wallpaperRequested()

					contentItem: Row {
						spacing: 12

						Rectangle {
							width: 40
							height: 40
							radius: 12
							anchors.verticalCenter: parent.verticalCenter
							color: theme.surface
							border.color: theme.border
							border.width: 1

							Text {
								anchors.centerIn: parent
								text: "󰸉"
								font.pixelSize: 20
								font.family: theme.iconFont
								color: theme.accent
							}
						}

						Column {
							anchors.verticalCenter: parent.verticalCenter
							spacing: 2

							Text {
								text: "Wallpaper"
								font.pixelSize: 15
								font.family: theme.fontFamily
								font.weight: 700
								color: theme.foreground
							}

							Text {
								width: Math.min(implicitWidth, 160)
								text: Wallpaper.current !== "" ? Wallpaper.current.split("/").pop() : "Choose…"
								font.pixelSize: 12
								font.family: theme.fontFamily
								color: theme.textDisabled
								elide: Text.ElideMiddle
							}
						}
					}

					background: Rectangle {
						implicitHeight: 74
						color: wallpaperButton.hovered ? theme.hover : theme.background
						border.color: theme.border
						border.width: 1
						radius: 14

						Rectangle {
							width: parent.width
							height: 4
							radius: 2
							anchors.bottom: parent.bottom
							anchors.bottomMargin: 10
							color: theme.primary
							opacity: wallpaperButton.hovered ? 0.75 : 0.42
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

	ThemeDialog {
		shown: themeDialogVisible
		onDismissed: themeDialogVisible = false
	}
}
