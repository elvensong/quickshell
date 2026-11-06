import QtQuick
import "../services"

// Icon tile + title/subtitle at the top of a popout. Children replace the icon inside the tile.
Row {
	id: root

	readonly property QtObject theme: ThemeManager.currentTheme
	property string icon: ""
	property color iconColor: theme.primary
	property int iconSize: 30
	property string title: ""
	property string subtitle: ""
	property color subtitleColor: theme.textDisabled
	default property alias tileContent: tile.data

	width: parent.width
	spacing: 12

	Card {
		id: tile
		width: 58
		height: 58
		radius: 12

		Text {
			anchors.centerIn: parent
			visible: root.icon !== ""
			text: root.icon
			font.pixelSize: root.iconSize
			font.family: theme.iconFont
			color: root.iconColor
		}
	}

	Column {
		width: parent.width - 70
		anchors.verticalCenter: parent.verticalCenter
		spacing: 3

		Text {
			width: parent.width
			text: root.title
			font.pixelSize: 18
			font.family: theme.fontFamily
			font.weight: 700
			color: theme.foreground
			elide: Text.ElideRight
		}

		Text {
			width: parent.width
			text: root.subtitle
			font.pixelSize: 13
			font.family: theme.fontFamily
			color: root.subtitleColor
			elide: Text.ElideRight
		}
	}
}
