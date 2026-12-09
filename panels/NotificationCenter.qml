import QtQuick
import Quickshell
import Quickshell.Wayland
import "../bar"
import "../services"

// History drawer sliding in from the right. Esc or a click outside closes it.
PanelWindow {
	id: center

	readonly property QtObject theme: ThemeManager.currentTheme
	// 0 = off screen, 1 = fully shown. The window stays mapped until the slide-out finishes.
	property real reveal: Notifications.centerOpen ? 1 : 0
	// Newest first, grouped by app in order of each app's latest notification
	readonly property var groups: {
		const byApp = {}
		const order = []
		for (const n of Notifications.history.slice().reverse()) {
			const app = n.appName || "Other"
			if (!byApp[app]) {
				byApp[app] = { app: app, icon: n.appIcon, items: [] }
				order.push(byApp[app])
			}
			byApp[app].items.push(n)
		}
		return order
	}

	visible: reveal > 0
	onVisibleChanged: if (visible) drawer.forceActiveFocus()
	color: "transparent"
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: Notifications.centerOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

	Behavior on reveal {
		NumberAnimation {
			duration: 320
			easing.type: Easing.OutCubic
		}
	}

	anchors {
		top: true
		bottom: true
		left: true
		right: true
	}

	// Backdrop: dims the screen and closes on click
	Rectangle {
		anchors.fill: parent
		color: theme.shadow
		opacity: 0.25 * center.reveal

		MouseArea {
			anchors.fill: parent
			onClicked: Notifications.toggleCenter()
		}
	}

	Rectangle {
		id: drawer
		width: 420
		height: parent.height - 16
		y: 8
		x: parent.width - (width + 8) * center.reveal
		radius: 18
		color: theme.surface
		border.width: 1
		border.color: theme.border
		focus: true

		Keys.onEscapePressed: Notifications.toggleCenter()

		// Swallow clicks so they don't reach the backdrop
		MouseArea {
			anchors.fill: parent
		}

		Column {
			id: header
			x: 16
			y: 16
			width: parent.width - 32
			spacing: 14

			Row {
				width: parent.width
				spacing: 12

				Rectangle {
					width: 40
					height: 40
					radius: 12
					color: theme.hover

					Text {
						anchors.centerIn: parent
						text: Notifications.dnd ? "󰂛" : "󰂚"
						font.pixelSize: 20
						font.family: theme.iconFont
						color: Notifications.dnd ? theme.textDisabled : theme.accent
					}
				}

				Column {
					width: parent.width - 52 - clearAll.width - 12
					anchors.verticalCenter: parent.verticalCenter
					spacing: 1

					Text {
						text: "Notifications"
						font.pixelSize: 16
						font.family: theme.fontFamily
						font.weight: 800
						color: theme.foreground
					}

					Text {
						text: Notifications.history.length === 0 ? "Nothing new"
							: Notifications.history.length + (Notifications.history.length === 1 ? " notification" : " notifications")
						font.pixelSize: 11
						font.family: theme.fontFamily
						color: theme.textDisabled
					}
				}

				Rectangle {
					id: clearAll
					anchors.verticalCenter: parent.verticalCenter
					visible: Notifications.history.length > 0
					width: clearLabel.implicitWidth + 24
					height: 30
					radius: 15
					color: clearMouse.containsMouse ? theme.hover : theme.background
					border.width: 1
					border.color: clearMouse.containsMouse ? theme.negative : theme.border

					Text {
						id: clearLabel
						anchors.centerIn: parent
						text: "Clear all"
						font.pixelSize: 12
						font.family: theme.fontFamily
						font.weight: 600
						color: clearMouse.containsMouse ? theme.negative : theme.foreground
					}

					MouseArea {
						id: clearMouse
						anchors.fill: parent
						hoverEnabled: true
						cursorShape: Qt.PointingHandCursor
						onClicked: Notifications.dismissAll()
					}
				}
			}

			Rectangle {
				width: parent.width
				height: 44
				radius: 12
				color: theme.background
				border.width: 1
				border.color: theme.border

				Column {
					x: 12
					anchors.verticalCenter: parent.verticalCenter

					Text {
						text: "Do not disturb"
						font.pixelSize: 13
						font.family: theme.fontFamily
						font.weight: 600
						color: theme.foreground
					}

					Text {
						text: "Only critical notifications pop up"
						font.pixelSize: 10
						font.family: theme.fontFamily
						color: theme.textDisabled
					}
				}

				AudioToggle {
					anchors.right: parent.right
					anchors.rightMargin: 12
					anchors.verticalCenter: parent.verticalCenter
					checked: Notifications.dnd
					onToggled: on => Notifications.dnd = on
				}
			}
		}

		Flickable {
			x: 16
			y: header.y + header.height + 14
			width: parent.width - 32
			height: parent.height - y - 16
			contentHeight: groupColumn.height
			clip: true
			boundsBehavior: Flickable.StopAtBounds

			Column {
				id: groupColumn
				width: parent.width
				spacing: 16

				Repeater {
					model: center.groups

					Column {
						id: group
						required property var modelData
						width: groupColumn.width
						spacing: 8

						Item {
							width: parent.width
							height: 20

							Row {
								anchors.verticalCenter: parent.verticalCenter
								spacing: 8

								Image {
									width: 16
									height: 16
									anchors.verticalCenter: parent.verticalCenter
									source: group.modelData.icon ? Quickshell.iconPath(group.modelData.icon, true) : ""
									sourceSize: Qt.size(32, 32)
									visible: status === Image.Ready
								}

								Text {
									anchors.verticalCenter: parent.verticalCenter
									text: group.modelData.app
									font.pixelSize: 12
									font.family: theme.fontFamily
									font.weight: 700
									color: theme.foreground
								}

								Text {
									anchors.verticalCenter: parent.verticalCenter
									text: group.modelData.items.length
									font.pixelSize: 11
									font.family: theme.monoFont
									color: theme.textDisabled
								}
							}

							Text {
								anchors.right: parent.right
								anchors.verticalCenter: parent.verticalCenter
								text: "Clear"
								font.pixelSize: 11
								font.family: theme.fontFamily
								font.weight: 600
								color: groupClear.containsMouse ? theme.negative : theme.textDisabled

								MouseArea {
									id: groupClear
									anchors.fill: parent
									anchors.margins: -4
									hoverEnabled: true
									cursorShape: Qt.PointingHandCursor
									onClicked: Notifications.dismissApp(group.modelData.app === "Other" ? "" : group.modelData.app)
								}
							}
						}

						Repeater {
							model: group.modelData.items

							NotificationCard {
								required property var modelData
								width: group.width
								notification: modelData
							}
						}
					}
				}
			}
		}

		// Empty state
		Column {
			visible: Notifications.history.length === 0
			anchors.centerIn: parent
			spacing: 8

			Text {
				anchors.horizontalCenter: parent.horizontalCenter
				text: "󰂚"
				font.pixelSize: 44
				font.family: theme.iconFont
				color: theme.textDisabled
				opacity: 0.5
			}

			Text {
				anchors.horizontalCenter: parent.horizontalCenter
				text: "All caught up"
				font.pixelSize: 14
				font.family: theme.fontFamily
				font.weight: 600
				color: theme.textDisabled
			}
		}
	}
}
