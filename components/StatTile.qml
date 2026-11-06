import QtQuick

// Card with an icon, a small label and a monospace value.
Card {
	id: root

	property string icon: ""
	property color iconColor: theme.accent
	property int iconSize: 18
	property string label: ""
	property string value: ""
	property int valueSize: 16
	property int contentSpacing: 8

	height: 58

	Row {
		anchors.centerIn: parent
		spacing: root.contentSpacing

		Text {
			anchors.verticalCenter: parent.verticalCenter
			text: root.icon
			font.pixelSize: root.iconSize
			font.family: theme.iconFont
			color: root.iconColor
		}

		Column {
			anchors.verticalCenter: parent.verticalCenter
			spacing: 1

			Text {
				text: root.label
				font.pixelSize: 11
				font.family: theme.fontFamily
				color: theme.textDisabled
			}

			Text {
				text: root.value
				font.pixelSize: root.valueSize
				font.family: theme.monoFont
				font.weight: 600
				color: theme.foreground
			}
		}
	}
}
