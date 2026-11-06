import QtQuick
import "../services"

Rectangle {
	id: root

	readonly property QtObject theme: ThemeManager.currentTheme
	readonly property real expandedWidth: contents.implicitWidth + theme.popout.padding * 2
	readonly property real expandedHeight: contents.implicitHeight + theme.popout.padding * 2
	property bool showing: false
	property bool _pendingHide: false
	property string edge: "left"
	property real targetX: 0
	property real targetY: 0
	required property Item contents

	signal hidden()

	implicitWidth: expandedWidth
	implicitHeight: expandedHeight
	width: expandedWidth
	height: edge === "top" ? (showing ? expandedHeight : 0) : expandedHeight
	topLeftRadius: edge === "top" ? theme.popout.bottomRightRadius : 0
	topRightRadius: edge === "top" ? theme.popout.bottomRightRadius : theme.popout.topRightRadius
	bottomLeftRadius: edge === "top" ? theme.popout.bottomRightRadius : 0
	bottomRightRadius: theme.popout.bottomRightRadius
	color: theme.background
	border.width: theme.popout.borderWidth
	border.color: theme.border
	clip: edge === "top"
	visible: edge !== "top" || showing || height > 0.5
	x: edge === "top" ? targetX : (showing ? 0 : -width)
	y: targetY

	onShowingChanged: {
		if (showing) {
			hiddenTimer.stop()
		} else {
			hiddenTimer.restart()
		}
	}

	Timer {
		id: hideTimer
		interval: 150
		onTriggered: {
			if (root._pendingHide && !hoverHandler.hovered) {
				root.showing = false
			}
			root._pendingHide = false
		}
	}

	Timer {
		id: hiddenTimer
		interval: 240
		onTriggered: {
			if (!root.showing) {
				root.hidden()
			}
		}
	}

	HoverHandler {
		id: hoverHandler
		onHoveredChanged: {
			if (hovered) {
				hideTimer.stop()
				root._pendingHide = false
			} else if (root.showing) {
				root.showing = false
			}
		}
	}

	Item {
		id: contentHost
		x: theme.popout.padding
		y: edge === "top" && !root.showing ? -root.expandedHeight : theme.popout.padding
		width: Math.max(0, root.width - theme.popout.padding * 2)
		height: Math.max(0, root.height - theme.popout.padding * 2)
		clip: edge === "top"
		opacity: edge === "top" && root.expandedHeight > 0
			? Math.min(1, root.height / root.expandedHeight)
			: 1

		Behavior on y {
			NumberAnimation {
				duration: 220
				easing.type: Easing.OutCubic
			}
		}
	}

	Behavior on x {
		enabled: root.edge !== "top"

		NumberAnimation {
			duration: 180
			easing.type: Easing.InOutQuad
		}
	}

	Behavior on y {
		enabled: root.edge !== "top"

		NumberAnimation {
			duration: 180
			easing.type: Easing.InOutQuad
		}
	}

	Behavior on height {
		NumberAnimation {
			duration: 220
			easing.type: Easing.OutCubic
		}
	}

	function setShow(show) {
		if (show) {
			hideTimer.stop()
			_pendingHide = false
			showing = true
		} else {
			_pendingHide = true
			hideTimer.restart()
		}
	}

	function hide() {
		hideTimer.stop()
		_pendingHide = false
		showing = false
	}

	function setX(centerX) {
		const margin = 8
		const maxX = Math.max(margin, Screen.width - expandedWidth - margin)
		targetX = Math.min(Math.max(centerX - expandedWidth / 2, margin), maxX)
	}

	function setY(y) {
		const margin = 8
		if ((y + expandedHeight + margin) < Screen.height) {
			targetY = y
		} else {
			targetY = Screen.height - expandedHeight - margin
		}
	}

	Component.onCompleted: {
		contents.parent = contentHost
		contents.width = Qt.binding(function() { return contentHost.width })
		contents.height = Qt.binding(function() { return contents.implicitHeight })
	}
}
