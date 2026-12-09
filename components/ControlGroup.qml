import QtQuick

// Titled card grouping a set of controls; children stack in a column below the title.
Card {
	id: root

	property string title
	property string detail
	default property alias body: sectionBody.data

	width: parent.width
	height: sectionColumn.implicitHeight + 24
	radius: 12

	Column {
		id: sectionColumn
		x: 12
		y: 12
		width: parent.width - 24
		spacing: 10

		Row {
			spacing: 8

			Text {
				id: sectionTitle
				text: root.title
				font.pixelSize: 13
				font.family: theme.fontFamily
				font.weight: 700
				color: theme.foreground
			}

			Text {
				anchors.baseline: sectionTitle.baseline
				text: root.detail
				font.pixelSize: 11
				font.family: theme.fontFamily
				color: theme.textDisabled
			}
		}

		Column {
			id: sectionBody
			width: parent.width
			spacing: 8
		}
	}
}
