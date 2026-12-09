import QtQuick
import QtQuick.Controls
import "../bar"
import "../components"
import "../services"

Popout {
	edge: "top"

	contents: Item {
		id: content

		implicitWidth: 420
		implicitHeight: column.implicitHeight

		Column {
			id: column
			width: parent.width
			spacing: 12

			Item {
				width: parent.width
				height: header.implicitHeight

				PopoutHeader {
					id: header
					width: parent.width - 60
					icon: ""
					iconSize: 28
					iconColor: Docker.available ? theme.primary : theme.textDisabled
					title: "Docker"
					subtitle: Docker.available
						? Docker.runningCount + " running · " + Docker.containers.length + " total"
						: "service off"
				}

				// Docker answering `docker ps` is the on/off state; disabled while systemctl (and its polkit prompt) runs
				AudioToggle {
					anchors.right: parent.right
					anchors.verticalCenter: parent.verticalCenter
					checked: Docker.available
					accentColor: theme.positive
					enabled: !Docker.serviceBusy
					ToolTip.visible: hover.hovered
					ToolTip.text: Docker.serviceBusy ? "Working…" : Docker.available ? "Docker service on" : "Docker service off"
					onToggled: on => Docker.setServiceRunning(on)

					HoverHandler { id: hover }
				}
			}

			// Scrolls past ~6 containers instead of growing the popout down the screen
			ListView {
				id: list
				width: parent.width
				height: Math.min(contentHeight, 290)
				clip: true
				spacing: 6
				model: Docker.containers

				delegate: Card {
					id: row
					required property var modelData
					readonly property bool isRunning: modelData.state === "running"

					width: list.width
					height: 50
					radius: 10

					Rectangle {
						id: dot
						x: 12
						anchors.verticalCenter: parent.verticalCenter
						width: 9
						height: 9
						radius: 4.5
						color: row.isRunning ? theme.positive
							: row.modelData.state === "exited" ? theme.textDisabled : theme.warning
					}

					Column {
						anchors.left: dot.right
						anchors.leftMargin: 10
						anchors.right: actions.left
						anchors.rightMargin: 8
						anchors.verticalCenter: parent.verticalCenter

						Text {
							width: parent.width
							text: row.modelData.name
							font.pixelSize: 13
							font.family: theme.monoFont
							font.weight: 700
							color: theme.foreground
							elide: Text.ElideRight
						}

						Text {
							width: parent.width
							text: row.modelData.status + " · " + row.modelData.image
							font.pixelSize: 10
							font.family: theme.fontFamily
							color: theme.textDisabled
							elide: Text.ElideRight
						}
					}

					Row {
						id: actions
						anchors.right: parent.right
						anchors.rightMargin: 6
						anchors.verticalCenter: parent.verticalCenter
						spacing: 2

						IconButton {
							width: 30
							icon: row.isRunning ? "" : ""
							fontSize: 16
							iconColor: row.isRunning ? theme.negative : theme.positive
							onClicked: Docker.containerAction(row.isRunning ? "stop" : "start", row.modelData.id)
						}
						IconButton {
							width: 30
							icon: ""
							fontSize: 16
							onClicked: Docker.containerAction("restart", row.modelData.id)
						}
						IconButton {
							width: 30
							icon: ""
							fontSize: 16
							onClicked: Docker.openTerminal(["docker", "logs", "-f", "--tail", "300", row.modelData.id])
						}
						IconButton {
							width: 30
							visible: row.isRunning
							icon: ""
							fontSize: 16
							onClicked: Docker.openTerminal(["docker", "exec", "-it", row.modelData.id, "sh", "-c", "command -v bash >/dev/null && exec bash || exec sh"])
						}
					}
				}
			}
		}
	}
}
