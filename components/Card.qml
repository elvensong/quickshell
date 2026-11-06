import QtQuick
import "../services"

// Bordered surface panel used for tiles and strips inside popouts.
Rectangle {
	readonly property QtObject theme: ThemeManager.currentTheme

	radius: 8
	color: theme.surface
	border.width: 1
	border.color: theme.border
}
