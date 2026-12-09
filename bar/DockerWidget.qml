import QtQuick
import "../components"
import "../services"

// Running/total container count; click opens DockerPopout.
Item {
	id: root

	readonly property QtObject theme: ThemeManager.currentTheme
	signal clicked(QtObject iconMA, string actionType)

	width: parent ? parent.width - 6 : 70
	height: 40

	Pill {
		anchors.fill: parent
		hovered: dockerMouseArea.containsMouse

		Row {
			anchors.centerIn: parent
			spacing: 6

			Text {
				anchors.verticalCenter: parent.verticalCenter
				text: ""
				font.pixelSize: 18
				font.family: theme.iconFont
				color: Docker.available ? theme.primary : theme.textDisabled
			}

			Text {
				anchors.verticalCenter: parent.verticalCenter
				text: Docker.available ? Docker.runningCount + "/" + Docker.containers.length : "--"
				font.pixelSize: 14
				font.family: theme.monoFont
				font.weight: 700
				color: theme.foreground
			}
		}

		MouseArea {
			id: dockerMouseArea
			anchors.fill: parent
			hoverEnabled: true
			cursorShape: Qt.PointingHandCursor
			onClicked: {
				Docker.refresh()
				root.clicked(dockerMouseArea, "docker")
			}
		}
	}
}
