import QtQuick
import "../components"
import "../services"

// Bell with unread badge (slashed while DND); click toggles the notification center.
Item {
	id: root

	readonly property QtObject theme: ThemeManager.currentTheme

	width: 40
	height: 40

	Pill {
		anchors.fill: parent
		hovered: bellMouse.containsMouse

		Text {
			anchors.centerIn: parent
			text: Notifications.dnd ? "󰂛" : "󰂚"
			font.pixelSize: 19
			font.family: theme.iconFont
			color: Notifications.dnd ? theme.textDisabled : Notifications.unread > 0 ? theme.accent : theme.primary
		}

		Rectangle {
			visible: Notifications.unread > 0
			anchors.right: parent.right
			anchors.top: parent.top
			anchors.margins: -2
			width: Math.max(16, badgeText.implicitWidth + 8)
			height: 16
			radius: 8
			color: theme.negative

			Text {
				id: badgeText
				anchors.centerIn: parent
				text: Notifications.unread > 99 ? "99+" : Notifications.unread
				font.pixelSize: 9
				font.family: theme.monoFont
				font.weight: 700
				color: theme.background
			}
		}

		MouseArea {
			id: bellMouse
			anchors.fill: parent
			hoverEnabled: true
			cursorShape: Qt.PointingHandCursor
			onClicked: Notifications.toggleCenter()
		}
	}
}
