import QtQuick
import "../services"

// Rounded bordered background shared by the status bar widgets.
Rectangle {
	readonly property QtObject theme: ThemeManager.currentTheme
	property bool hovered: false

	radius: theme.wsContainer.radius
	color: hovered ? theme.hover : theme.surface
	border.width: theme.wsContainer.borderWidth
	border.color: hovered ? theme.primary : theme.border

	Behavior on color {
		ColorAnimation {
			duration: 120
		}
	}

	Behavior on border.color {
		ColorAnimation {
			duration: 120
		}
	}
}
