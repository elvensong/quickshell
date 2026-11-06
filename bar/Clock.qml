import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import "../modules/Theme"
import "../services"

WrapperRectangle {
	readonly property QtObject theme: ThemeManager.currentTheme || Theme

	property int fontSize
	id: root
	signal clicked(QtObject iconMA, string actionType)
	Layout.alignment: Qt.AlignHCenter
	color: theme.background
	implicitWidth: clockContent.implicitWidth
	implicitHeight: 40
	width: implicitWidth
	height: implicitHeight
	/* width: parent.width */
	/* border.width: 2 */
	/* border.color: theme.border */


	//anchors.fill: parent
	//border.width: 3
	//border.color: "black"
	//radius: theme.radius
	//anchors.verticalCenter: parent.verticalCenter
	//implicitWidth: textClock.implicitWidth + 20  // Optional padding
	//implicitHeight: textClock.implicitHeight + 10

	child: Item {
		id: clockContent
		anchors.fill: parent
		implicitWidth: textClock.implicitWidth + 14
		implicitHeight: 40

		Text {
			id: textClock
			anchors.centerIn: parent
			font.pixelSize: 15
			font.family: "IBM Plex Mono"
			color: theme.foreground
			font.weight: 600
			text: Qt.formatDateTime(clock.date, "ddd dd MMM  HH:mm")
		}

		MouseArea {
			id: clockMouseArea
			anchors.fill: parent
			hoverEnabled: true
			onClicked: root.clicked(clockMouseArea, "clock")
		}
	}

	SystemClock	{
		id: clock
		precision: SystemClock.Minutes
	}
}
