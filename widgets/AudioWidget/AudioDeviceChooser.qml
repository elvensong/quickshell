import Quickshell
import QtQuick
import "../../modules/Theme"
import "../../process/AudioStatus"
import "../../themes"

Item {
	id: root

	readonly property QtObject theme: ThemeManager.currentTheme || Theme
	readonly property var currentDevice: {
		if (!devices || currentName === "") return null
		for (let i = 0; i < devices.length; i++) {
			if (devices[i] && devices[i].name === currentName) return devices[i]
		}
		return null
	}
	property var devices: []
	property string currentName: ""
	property string emptyText: "No device"
	property color accentColor: theme.primary
	property bool expanded: false
	property int maxVisibleRows: 4
	property string hoveredDeviceText: ""
	readonly property int rowHeight: 34

	implicitHeight: chooserColumn.implicitHeight

	signal deviceSelected(string nodeName)

	Column {
		id: chooserColumn
		width: parent.width
		spacing: 6

		Rectangle {
			width: parent.width
			height: 36
			radius: 8
			color: chooserMouse.containsMouse ? theme.hover : theme.surface
			border.width: 1
			border.color: root.expanded ? root.accentColor : theme.border
			opacity: root.devices.length > 0 ? 1 : 0.6

			Text {
				anchors.left: parent.left
				anchors.right: expandIcon.left
				anchors.verticalCenter: parent.verticalCenter
				anchors.leftMargin: 12
				anchors.rightMargin: 8
				text: root.currentDevice ? AudioStatus.displayName(root.currentDevice) : root.emptyText
				font.pixelSize: 13
				font.family: theme.fontFamily
				color: root.devices.length > 0 ? theme.foreground : theme.textDisabled
				elide: Text.ElideRight
			}

			Text {
				id: expandIcon
				anchors.right: parent.right
				anchors.rightMargin: 12
				anchors.verticalCenter: parent.verticalCenter
				text: root.expanded ? "^" : "v"
				font.pixelSize: 13
				font.family: "IBM Plex Mono"
				font.weight: 700
				color: theme.textDisabled
			}

			MouseArea {
				id: chooserMouse
				anchors.fill: parent
				enabled: root.devices.length > 0
				cursorShape: Qt.PointingHandCursor
				hoverEnabled: true
				preventStealing: true
				z: 20

				onPressed: mouse => {
					mouse.accepted = true
				}

				onClicked: mouse => {
					mouse.accepted = true
					root.expanded = !root.expanded
				}

				onEntered: {
					root.hoveredDeviceText = root.currentDevice ? AudioStatus.displayName(root.currentDevice) : ""
				}

				onExited: {
					if (!root.expanded) {
						root.hoveredDeviceText = ""
					}
				}
			}
		}

		Rectangle {
			width: parent.width
			height: root.expanded ? Math.min(root.devices.length, root.maxVisibleRows) * root.rowHeight + 8 : 0
			visible: root.expanded
			clip: true
			radius: 8
			color: theme.surface
			border.width: 1
			border.color: theme.border

			Flickable {
				anchors.fill: parent
				anchors.margins: 4
				contentWidth: width
				contentHeight: deviceListColumn.implicitHeight
				interactive: root.devices.length > root.maxVisibleRows
				clip: true

				Column {
					id: deviceListColumn
					width: parent.width
					spacing: 0

					Repeater {
						model: ScriptModel {
							values: root.expanded ? root.devices : []
						}

						delegate: Rectangle {
							id: deviceRow
							required property var modelData
							required property int index

							readonly property bool selected: modelData && modelData.name === root.currentName

							width: parent.width
							height: root.rowHeight
							radius: 6
							color: rowMouse.containsMouse ? theme.hover : theme.surface
							border.width: selected ? 1 : 0
							border.color: selected ? root.accentColor : "transparent"

							Text {
								anchors.left: parent.left
								anchors.right: statusText.left
								anchors.verticalCenter: parent.verticalCenter
								anchors.leftMargin: 10
								anchors.rightMargin: 8
								text: AudioStatus.displayName(modelData)
								font.pixelSize: 13
								font.family: theme.fontFamily
								font.weight: deviceRow.selected ? 700 : 500
								color: deviceRow.selected ? root.accentColor : theme.foreground
								elide: Text.ElideRight
							}

							Text {
								id: statusText
								anchors.right: parent.right
								anchors.rightMargin: 10
								anchors.verticalCenter: parent.verticalCenter
								text: deviceRow.selected ? "Active" : ""
								font.pixelSize: 11
								font.family: theme.fontFamily
								color: theme.textDisabled
							}

							MouseArea {
								id: rowMouse
								anchors.fill: parent
								cursorShape: Qt.PointingHandCursor
								hoverEnabled: true
								preventStealing: true
								z: 20

								onPressed: mouse => {
									mouse.accepted = true
								}

								onClicked: mouse => {
									mouse.accepted = true
									if (deviceRow.modelData && deviceRow.modelData.name) {
										root.deviceSelected(deviceRow.modelData.name)
										root.expanded = false
										root.hoveredDeviceText = ""
									}
								}

								onEntered: {
									root.hoveredDeviceText = AudioStatus.displayName(deviceRow.modelData)
								}

								onExited: {
									if (root.hoveredDeviceText === AudioStatus.displayName(deviceRow.modelData)) {
										root.hoveredDeviceText = ""
									}
								}
							}
						}
					}
				}
			}
		}

		Rectangle {
			width: parent.width
			height: fullValueText.implicitHeight + 16
			visible: root.hoveredDeviceText !== ""
			radius: 8
			color: theme.background
			border.width: 1
			border.color: root.accentColor

			Text {
				id: fullValueText
				anchors.left: parent.left
				anchors.right: parent.right
				anchors.verticalCenter: parent.verticalCenter
				anchors.leftMargin: 10
				anchors.rightMargin: 10
				text: root.hoveredDeviceText
				font.pixelSize: 12
				font.family: theme.fontFamily
				color: theme.foreground
				wrapMode: Text.WrapAnywhere
			}
		}
	}
}
