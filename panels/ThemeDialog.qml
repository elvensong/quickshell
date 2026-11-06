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
