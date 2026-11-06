import QtQuick
import "../../modules/Theme"
import "../../themes"

Rectangle {
	id: root

	readonly property QtObject theme: ThemeManager.currentTheme || Theme
	property string title: ""
	property string volumeLabel: "Vol"
	property var devices: []
	property var currentNode: null
	property bool active: false
	property bool available: false
	property int volume: 0
	property color accentColor: theme.primary

	width: parent.width
	height: sectionColumn.implicitHeight + 20
	radius: 8
	color: theme.surface
	border.width: 1
	border.color: theme.border

	signal toggleRequested()
	signal deviceSelected(string nodeName)
	signal volumeRequested(real value)

	Column {
		id: sectionColumn
		width: parent.width - 20
		anchors.centerIn: parent
		spacing: 10

		Row {
			width: parent.width
			height: 24

			Text {
				width: parent.width - sectionToggle.width - 10
				anchors.verticalCenter: parent.verticalCenter
				text: root.title
				font.pixelSize: 13
				font.family: theme.fontFamily
				font.weight: 700
				color: theme.foreground
			}

			AudioToggle {
				id: sectionToggle
				anchors.verticalCenter: parent.verticalCenter
				enabled: root.available
				checked: root.active
				accentColor: root.accentColor
				onToggled: root.toggleRequested()
			}
		}

		AudioDeviceChooser {
			width: parent.width
			devices: root.devices
			currentName: root.currentNode ? root.currentNode.name : ""
			accentColor: root.accentColor
			emptyText: "No " + root.title.toLowerCase() + " device"
			onDeviceSelected: nodeName => root.deviceSelected(nodeName)
		}

		Row {
			width: parent.width
			height: 28
			spacing: 10

			Text {
				width: 34
				anchors.verticalCenter: parent.verticalCenter
				text: root.volumeLabel
				font.pixelSize: 12
				font.family: theme.fontFamily
				color: theme.textDisabled
			}

			AudioSlider {
				width: parent.width - 86
				anchors.verticalCenter: parent.verticalCenter
				enabled: root.available
				value: root.volume
				active: root.active
				accentColor: root.accentColor
				onValueRequested: value => root.volumeRequested(value)
			}

			Text {
				width: 42
				anchors.verticalCenter: parent.verticalCenter
				horizontalAlignment: Text.AlignRight
				text: root.available ? root.volume + "%" : "--"
				font.pixelSize: 12
				font.family: "IBM Plex Mono"
				color: theme.foreground
			}
		}
	}
}
