import QtQuick
import "../../modules/Theme"
import "../../themes"

Item {
	id: root

	readonly property QtObject theme: ThemeManager.currentTheme || Theme
	property bool checked: false
	property color accentColor: theme.primary

	implicitWidth: 48
	implicitHeight: 24

	signal toggled(bool checked)

	Rectangle {
		anchors.fill: parent
		radius: height / 2
		color: root.checked ? root.accentColor : theme.border
		opacity: root.enabled ? 1 : 0.45

		Rectangle {
			width: 18
			height: 18
			radius: 9
			anchors.verticalCenter: parent.verticalCenter
			x: root.checked ? parent.width - width - 3 : 3
			color: theme.background

			Behavior on x {
				NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
			}
		}
	}

	MouseArea {
		anchors.fill: parent
		enabled: root.enabled
		cursorShape: Qt.PointingHandCursor
		preventStealing: true
		z: 20

		onPressed: mouse => {
			mouse.accepted = true
		}

		onClicked: mouse => {
			mouse.accepted = true
			root.toggled(!root.checked)
		}
	}
}
