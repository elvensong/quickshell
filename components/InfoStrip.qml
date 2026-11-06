import QtQuick

// Full-width card with one line of muted, centred text (popout footers).
Card {
	property alias text: label.text

	width: parent.width
	height: 34

	Text {
		id: label
		anchors.centerIn: parent
		font.pixelSize: 12
		font.family: theme.fontFamily
		color: theme.textDisabled
	}
}
