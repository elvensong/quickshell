import QtQuick
import Quickshell
import "../components"

Popout {
	edge: "top"

	contents: Item {
		implicitWidth: 250
		implicitHeight: column.implicitHeight

		Column {
			id: column
			width: parent.width
			spacing: 12

			PopoutHeader {
				icon: "⏻"
				iconSize: 28
				iconColor: theme.negative
				title: "Power"
				subtitle: "Shutdown, reboot, or suspend"
			}

			Row {
				width: parent.width
				spacing: 8

				Repeater {
					model: [
						{ icon: "⭘", label: "Shutdown", color: "negative", command: ["hyprshutdown", "-p", "systemctl poweroff"] },
						{ icon: "󰜉", label: "Reboot", color: "accent", command: ["hyprshutdown", "-t", "Restarting...", "-p", "systemctl reboot"] },
						{ icon: "⏾", label: "Suspend", color: "warning", command: ["systemctl", "suspend"] }
					]

					Card {
						required property var modelData
						width: (column.width - 16) / 3
						height: 90

						MouseArea {
							anchors.fill: parent
							hoverEnabled: true
							// Detached: hyprshutdown forks and must outlive quickshell (it closes quickshell itself)
							onClicked: Quickshell.execDetached(modelData.command)
						}

						Column {
							anchors.centerIn: parent
							spacing: 6
							Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.icon; font.pixelSize: 26; font.family: theme.iconFont; color: theme[modelData.color] }
							Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.label; font.pixelSize: 12; font.family: theme.fontFamily; color: theme.foreground }
						}
					}
				}
			}
		}
	}
}
