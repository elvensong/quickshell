import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import "../services"

PanelWindow {
	id: themeDialog

	readonly property QtObject theme: ThemeManager.currentTheme
	property bool shown: false
	signal dismissed()

	WlrLayershell.layer: WlrLayer.Overlay
	exclusiveZone: 0
	color: "transparent"
	visible: shown

	anchors {
		top: true
		left: true
		right: true
		bottom: true
	}

	Item {
		anchors.fill: parent
		focus: shown
		Keys.onEscapePressed: dismissed()

		Rectangle {
			anchors.fill: parent
			color: theme.shadow
			opacity: 0.34
		}

		MouseArea {
			anchors.fill: parent
			onClicked: dismissed()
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

					// Light / dark switch for the current family
					Rectangle {
						width: parent.width
						height: 44
						radius: 14
						color: theme.surface
						border.color: theme.border
						border.width: 1
						opacity: ThemeManager.hasAlternateThemeMode ? 1 : 0.5

						Rectangle {
							width: (parent.width - 8) / 2
							height: parent.height - 8
							x: ThemeManager.isDark ? parent.width / 2 : 4
							y: 4
							radius: 10
							color: theme.accent

							Behavior on x {
								NumberAnimation {
									duration: 250
									easing.type: Easing.OutCubic
								}
							}
						}

						Row {
							anchors.fill: parent

							Repeater {
								model: [
									{ label: "Light", icon: "☀", dark: false },
									{ label: "Dark", icon: "☾", dark: true }
								]

								Item {
									id: modeOption
									required property var modelData
									readonly property bool active: ThemeManager.isDark === modelData.dark

									width: parent.width / 2
									height: parent.height

									Row {
										anchors.centerIn: parent
										spacing: 8

										Text {
											anchors.verticalCenter: parent.verticalCenter
											text: modeOption.modelData.icon
											font.pixelSize: 16
											font.family: theme.iconFont
											color: modeOption.active ? theme.background : theme.textDisabled
										}

										Text {
											anchors.verticalCenter: parent.verticalCenter
											text: modeOption.modelData.label
											font.pixelSize: 14
											font.family: theme.fontFamily
											font.weight: modeOption.active ? 700 : 500
											color: modeOption.active ? theme.background : theme.foreground
										}
									}

									MouseArea {
										anchors.fill: parent
										enabled: !modeOption.active && ThemeManager.hasAlternateThemeMode
										cursorShape: Qt.PointingHandCursor
										onClicked: ThemeManager.toggleTheme()
									}
								}
							}
						}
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
