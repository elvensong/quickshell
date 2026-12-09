import QtQuick
import "../services"

// Segmented switch: a sliding accent pill over equal-width options. currentIndex -1 highlights nothing.
// model: [{ label, icon? }]
Rectangle {
	id: root

	readonly property QtObject theme: ThemeManager.currentTheme
	property var model: []
	property int currentIndex: -1
	property var disabledIndexes: []
	readonly property real segmentWidth: (width - 8) / Math.max(1, model.length)

	signal selected(int index)

	height: 40
	radius: 12
	color: theme.surface
	border.color: theme.border
	border.width: 1
	opacity: enabled ? 1 : 0.5

	Rectangle {
		visible: root.currentIndex >= 0
		width: root.segmentWidth
		height: parent.height - 8
		x: 4 + root.currentIndex * root.segmentWidth
		y: 4
		radius: 9
		color: theme.accent

		Behavior on x {
			NumberAnimation {
				duration: 250
				easing.type: Easing.OutCubic
			}
		}
	}

	Row {
		x: 4
		height: parent.height

		Repeater {
			model: root.model

			Item {
				id: option
				required property var modelData
				required property int index
				readonly property bool active: index === root.currentIndex
				readonly property bool optionEnabled: root.disabledIndexes.indexOf(index) === -1

				width: root.segmentWidth
				height: parent.height
				opacity: optionEnabled ? 1 : 0.4

				Row {
					anchors.centerIn: parent
					spacing: 6

					Text {
						anchors.verticalCenter: parent.verticalCenter
						visible: !!option.modelData.icon
						text: option.modelData.icon || ""
						font.pixelSize: 15
						font.family: theme.iconFont
						color: option.active ? theme.background : theme.textDisabled
					}

					Text {
						anchors.verticalCenter: parent.verticalCenter
						text: option.modelData.label
						font.pixelSize: 13
						font.family: theme.fontFamily
						font.weight: option.active ? 700 : 500
						color: option.active ? theme.background : theme.foreground
					}
				}

				MouseArea {
					anchors.fill: parent
					enabled: root.enabled && option.optionEnabled && !option.active
					cursorShape: Qt.PointingHandCursor
					onClicked: root.selected(option.index)
				}
			}
		}
	}
}
