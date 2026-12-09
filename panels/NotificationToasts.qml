import QtQuick
import Quickshell
import "../services"

// Transient popups (top-right): the newest 3 of Notifications.toasts. Everything also stays in the center drawer.
PanelWindow {
	id: toastWindow

	readonly property QtObject theme: ThemeManager.currentTheme
	readonly property int maxVisible: 3
	readonly property int hiddenCount: Math.max(0, Notifications.toasts.length - maxVisible)

	exclusiveZone: 0
	color: "transparent"
	implicitWidth: 396
	implicitHeight: stack.height + 16
	visible: Notifications.toasts.length > 0

	anchors {
		top: true
		right: true
	}

	margins {
		top: 6
		right: 8
	}

	mask: Region {
		item: stack
	}

	Column {
		id: stack
		width: parent.width
		spacing: 8

		move: Transition {
			NumberAnimation { property: "y"; duration: 180; easing.type: Easing.OutCubic }
		}

		Repeater {
			// Newest first. ScriptModel diffs by object, so toasts already shown keep their delegate (and countdown).
			model: ScriptModel {
				values: Notifications.history.filter(n => Notifications.isToast(n)).reverse().slice(0, toastWindow.maxVisible)
			}

			NotificationCard {
				required property var modelData
				width: stack.width
				notification: modelData
				toast: true
				// Fade + slide in from the right
				opacity: 0
				x: 40
				Component.onCompleted: {
					opacity = 1
					x = 0
				}

				Behavior on opacity {
					NumberAnimation { duration: 180 }
				}

				Behavior on x {
					NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
				}
			}
		}

		Rectangle {
			visible: toastWindow.hiddenCount > 0
			anchors.right: parent.right
			width: moreLabel.implicitWidth + 24
			height: 28
			radius: 14
			color: moreMouse.containsMouse ? theme.hover : theme.background
			border.width: 1
			border.color: theme.border

			Text {
				id: moreLabel
				anchors.centerIn: parent
				text: "+" + toastWindow.hiddenCount + " more"
				font.pixelSize: 12
				font.family: theme.fontFamily
				font.weight: 600
				color: theme.foreground
			}

			MouseArea {
				id: moreMouse
				anchors.fill: parent
				hoverEnabled: true
				cursorShape: Qt.PointingHandCursor
				onClicked: Notifications.toggleCenter()
			}
		}
	}
}
