import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import "../../modules/Theme"
import "../../process/AudioStatus"
import "../../themes"

Item {
	id: root

	readonly property QtObject theme: ThemeManager.currentTheme || Theme
	width: parent ? parent.width - 6 : 110
	height: 40

	signal toggleIcon(QtObject iconMA, string actionType)

	Rectangle {
		anchors.fill: parent
		radius: theme.wsContainer.radius
		border.width: 2
		border.color: panelMouse.containsMouse ? theme.primary : theme.border
		color: panelMouse.containsMouse ? theme.hover : theme.surface

		MouseArea {
			id: panelMouse
			anchors.fill: parent
			cursorShape: Qt.PointingHandCursor
			hoverEnabled: true
			z: 10
			onClicked: root.toggleIcon(panelMouse, "audio")
		}

		Row {
			id: audioRow
			anchors.centerIn: parent
			spacing: 8

			Row {
				anchors.verticalCenter: parent.verticalCenter
				spacing: 3

				Text {
					anchors.verticalCenter: parent.verticalCenter
					font.family: "Symbols Nerd Font"
					font.pixelSize: 20
					color: AudioStatus.outputEnabled ? theme.primary : theme.textDisabled
					text: AudioStatus.outputIcon()
				}

				Text {
					anchors.verticalCenter: parent.verticalCenter
					horizontalAlignment: Text.AlignHCenter
					font.pixelSize: 13
					font.family: "IBM Plex Mono"
					font.weight: 500
					color: theme.foreground
					text: AudioStatus.hasOutput ? AudioStatus.outputVolume + "%" : "--"
				}
			}

			Row {
				anchors.verticalCenter: parent.verticalCenter
				spacing: 3

				Text {
					anchors.verticalCenter: parent.verticalCenter
					font.family: "Symbols Nerd Font"
					font.pixelSize: 20
					color: AudioStatus.inputEnabled ? theme.accent : theme.textDisabled
					text: AudioStatus.inputIcon()
				}

				Text {
					anchors.verticalCenter: parent.verticalCenter
					horizontalAlignment: Text.AlignHCenter
					font.pixelSize: 13
					font.family: "IBM Plex Mono"
					font.weight: 500
					color: theme.foreground
					text: AudioStatus.hasInput ? (AudioStatus.inputEnabled ? "ON" : "OFF") : "--"
				}
			}
		}
	}
}
