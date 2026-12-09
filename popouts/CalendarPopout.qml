import QtQuick
import QtQuick.Controls
import Quickshell.Io
import "../components"

Popout {
	id: popout
	edge: "top"

	onShowingChanged: if (showing) clockProc.running = true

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

		// First entry is the local zone; offsets of the others are shown relative to it
		readonly property var zones: [
			{ label: "Hanoi", tz: "Asia/Ho_Chi_Minh" },
			{ label: "UTC", tz: "UTC" },
			{ label: "India", tz: "Asia/Kolkata" }
		]
		// [{ time, day, offsetMinutes }] parallel to zones
		property var clocks: []

		function offsetLabel(minutes) {
			if (minutes === 0) return "local"
			const sign = minutes < 0 ? "−" : "+"
			const abs = Math.abs(minutes)
			return sign + Math.floor(abs / 60) + "h" + (abs % 60 ? String(abs % 60).padStart(2, "0") : "")
		}

		Process {
			id: clockProc
			command: ["sh", "-c", 'for z; do TZ="$z" date "+%H:%M|%a|%z"; done', "sh"].concat(content.zones.map(z => z.tz))
			stdout: StdioCollector {
				onStreamFinished: {
					const rows = this.text.trim().split("\n").map(line => {
						const [time, day, z] = line.split("|")
						const mins = (z[0] === "-" ? -1 : 1) * (parseInt(z.slice(1, 3)) * 60 + parseInt(z.slice(3, 5)))
						return { time: time, day: day, offsetMinutes: mins }
					})
					const local = rows[0].offsetMinutes
					content.clocks = rows.map(r => ({ time: r.time, day: r.day, offsetMinutes: r.offsetMinutes - local }))
				}
			}
		}

		Timer {
			interval: 30000
			running: popout.showing
			repeat: true
			onTriggered: clockProc.running = true
		}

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

			Row {
				width: parent.width
				spacing: 8

				Repeater {
					model: content.zones

					Card {
						required property var modelData
						required property int index
						readonly property var clock: content.clocks[index]

						width: (parent.width - 16) / 3
						height: 62
						radius: 10

						Column {
							anchors.centerIn: parent
							spacing: 1

							Text {
								anchors.horizontalCenter: parent.horizontalCenter
								text: modelData.label
								font.pixelSize: 10
								font.family: theme.fontFamily
								font.weight: 700
								color: theme.textDisabled
							}

							Text {
								anchors.horizontalCenter: parent.horizontalCenter
								text: clock ? clock.time : "--:--"
								font.pixelSize: 17
								font.family: theme.monoFont
								font.weight: 700
								color: index === 0 ? theme.primary : theme.foreground
							}

							Text {
								anchors.horizontalCenter: parent.horizontalCenter
								text: clock ? clock.day + " · " + content.offsetLabel(clock.offsetMinutes) : ""
								font.pixelSize: 9
								font.family: theme.fontFamily
								color: theme.textDisabled
							}
						}
					}
				}
			}
		}
	}
}
