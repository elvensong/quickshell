import QtQuick
import "../../modules/Theme"
import "../../themes"

Item {
	id: root

	readonly property QtObject theme: ThemeManager.currentTheme || Theme
	property real value: 0
	property color accentColor: theme.primary
	property bool active: true
	property real dragValue: value

	implicitHeight: 28

	signal valueRequested(real value)

	function commitFromX(pos) {
		const clamped = Math.max(0, Math.min(root.width, pos))
		root.dragValue = Math.round((clamped / Math.max(1, root.width)) * 100)
		root.valueRequested(root.dragValue)
	}

	readonly property real visualValue: sliderMouse.pressed ? dragValue : value

	Rectangle {
		id: track
		anchors.left: parent.left
		anchors.right: parent.right
		anchors.verticalCenter: parent.verticalCenter
		height: 6
		radius: 3
		color: theme.border

		Rectangle {
			width: Math.max(0, Math.min(1, root.visualValue / 100)) * parent.width
			height: parent.height
			radius: parent.radius
			color: root.active ? root.accentColor : theme.textDisabled
		}
	}

	Rectangle {
		width: 16
		height: 16
		radius: 8
		x: Math.max(0, Math.min(root.width - width, (root.visualValue / 100) * (root.width - width)))
		anchors.verticalCenter: parent.verticalCenter
		color: theme.foreground
		border.width: 1
		border.color: theme.background
		opacity: root.enabled ? 1 : 0.5
	}

	MouseArea {
		id: sliderMouse
		anchors.fill: parent
		enabled: root.enabled
		cursorShape: Qt.PointingHandCursor
		acceptedButtons: Qt.LeftButton
		hoverEnabled: true
		preventStealing: true
		z: 20

		onPressed: mouse => {
			mouse.accepted = true
			root.commitFromX(mouse.x)
		}

		onPositionChanged: mouse => {
			if (sliderMouse.pressed) {
				mouse.accepted = true
				root.commitFromX(mouse.x)
			}
		}

		onReleased: mouse => {
			mouse.accepted = true
			root.commitFromX(mouse.x)
		}
	}
}
