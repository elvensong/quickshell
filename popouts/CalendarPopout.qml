import QtQuick
import QtQuick.Controls
import "../components"

Popout {
	edge: "top"

	component NavButton: Card {
		id: navButton
		property string icon
		signal clicked()

		width: 40
		height: 34
		color: navMouseArea.containsMouse ? theme.hover : theme.surface

		Text {
			anchors.centerIn: parent
			text: navButton.icon
			font.pixelSize: 16
			font.family: theme.iconFont
			color: theme.foreground
		}

		MouseArea {
			id: navMouseArea
			anchors.fill: parent
			hoverEnabled: true
			onClicked: navButton.clicked()
		}
	}

	contents: Item {
		id: content
		property date displayedDate: new Date()
		readonly property string monthTitle: Qt.locale().standaloneMonthName(displayedDate.getMonth(), Locale.LongFormat) + " " + displayedDate.getFullYear()

		function shiftMonth(delta) {
			displayedDate = new Date(displayedDate.getFullYear(), displayedDate.getMonth() + delta, 1)
		}

		implicitWidth: 300
		implicitHeight: column.implicitHeight

		Column {
			id: column
			width: parent.width
			spacing: 12

			PopoutHeader {
				title: content.monthTitle
				subtitle: Qt.formatDate(content.displayedDate, "dddd, d MMMM")

				Column {
					anchors.centerIn: parent
					spacing: 0

					Text {
						anchors.horizontalCenter: parent.horizontalCenter
						text: Qt.locale().standaloneMonthName(content.displayedDate.getMonth(), Locale.ShortFormat).toUpperCase()
						font.pixelSize: 10
						font.family: theme.fontFamily
						font.weight: 700
						color: theme.textDisabled
					}

					Text {
						anchors.horizontalCenter: parent.horizontalCenter
						text: content.displayedDate.getDate()
						font.pixelSize: 24
						font.family: theme.monoFont
						font.weight: 700
						color: theme.primary
					}
				}
			}

			Row {
				width: parent.width
				spacing: 8

				NavButton { icon: "󰅁"; onClicked: content.shiftMonth(-1) }

				Card {
					width: parent.width - 96
					height: 34

					Text {
						anchors.centerIn: parent
						text: content.monthTitle
						font.pixelSize: 14
						font.family: theme.monoFont
						font.weight: 600
						color: theme.foreground
					}
				}

				NavButton { icon: "󰅂"; onClicked: content.shiftMonth(1) }
			}

			DayOfWeekRow {
				width: parent.width
				locale: Qt.locale()
				delegate: Text {
					required property string shortName
					text: shortName
					font.pixelSize: 11
					font.family: theme.fontFamily
					font.weight: 700
					color: theme.textDisabled
					horizontalAlignment: Text.AlignHCenter
					verticalAlignment: Text.AlignVCenter
				}
			}

			MonthGrid {
				width: parent.width
				month: content.displayedDate.getMonth()
				year: content.displayedDate.getFullYear()
				locale: Qt.locale()

				delegate: Rectangle {
					required property var model
					readonly property bool isToday: model.today
					readonly property bool isCurrentMonth: model.month === content.displayedDate.getMonth()

					implicitWidth: 38
					implicitHeight: 34
					radius: 8
					color: isToday ? theme.primary : "transparent"
					border.width: 0

					Text {
						anchors.centerIn: parent
						text: model.day
						font.pixelSize: 13
						font.family: theme.monoFont
						font.weight: isToday ? 700 : 500
						color: isToday ? theme.background : (isCurrentMonth ? theme.foreground : theme.textDisabled)
					}
				}
			}
		}
	}
}
