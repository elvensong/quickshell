import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import "../services"

PanelWindow {
	id: notiPanel
	readonly property QtObject theme: ThemeManager.currentTheme
	exclusiveZone: 0
	color: "transparent"
	implicitWidth: 376
	visible: hasNotifications
	property int maxStackHeight: Math.floor(Screen.height * 0.72)
	readonly property int notificationCount: notiServer.trackedNotifications.values.length
	readonly property bool hasNotifications: notificationCount > 0

	function clearNotificationList() {
		var notifications = []
		for (var i = 0; i < notiServer.trackedNotifications.values.length; i++) {
			notifications.push(notiServer.trackedNotifications.values[i])
		}

		for (var j = 0; j < notifications.length; j++) {
			if (notifications[j]) {
				notifications[j].dismiss()
			}
		}
	}

	mask: Region {
		item: {
			if (notiPanel.hasNotifications) {
				return notiListLayout
			} else {
				return clickThroughZoneNotiPanel
			}
		}

	}

	Rectangle {
		id: clickThroughZoneNotiPanel
		anchors.centerIn: parent
		width: 1
		height: 1
	}

	anchors {
		top: true
		right: true
		bottom: true
	}

	Item {
		id: notiListLayout
		anchors.top: notiPanel.top
		anchors.left: parent.left
		anchors.right: parent.right
		anchors.topMargin: 14
		anchors.leftMargin: 12
		anchors.rightMargin: 12
		height: notiPanelSurface.height + 8

		Rectangle {
			x: 6
			y: 8
			width: notiPanelSurface.width
			height: notiPanelSurface.height
			color: theme.shadow
			opacity: 0.18
			radius: notiPanelSurface.radius
		}

		Rectangle {
			id: notiPanelSurface
			width: parent.width - 6
			height: notiPanelContent.implicitHeight + 24
			color: theme.surface
			border.color: theme.border
			border.width: 1
			radius: 22
			clip: true

			Rectangle {
				anchors.top: parent.top
				anchors.left: parent.left
				anchors.right: parent.right
				height: 4
				color: theme.accent
				opacity: 0.72
			}

			ColumnLayout {
				id: notiPanelContent
				anchors.fill: parent
				anchors.margins: 12
				anchors.topMargin: 16
				spacing: 10

				RowLayout {
					id: notiPanelHeader
					Layout.fillWidth: true
					spacing: 10

					Rectangle {
						implicitWidth: 34
						implicitHeight: 34
						radius: 11
						color: theme.hover
						border.color: theme.border
						border.width: 1

						Text {
							anchors.centerIn: parent
							text: "󰂚"
							font.pixelSize: 16
							font.family: theme.iconFont
							color: theme.accent
						}
					}

					ColumnLayout {
						Layout.fillWidth: true
						spacing: 1

						Text {
							text: "Notifications"
							font.pixelSize: 14
							font.family: theme.fontFamily
							font.weight: 800
							color: theme.foreground
						}

						Text {
							text: notiPanel.notificationCount + (notiPanel.notificationCount === 1 ? " item" : " items")
							font.pixelSize: 11
							font.family: theme.fontFamily
							color: theme.textDisabled
						}
					}

					Button {
						id: clearNotificationsBtn
						implicitWidth: 36
						implicitHeight: 36
						onClicked: notiPanel.clearNotificationList()
						ToolTip.delay: 500
						ToolTip.visible: hovered
						ToolTip.text: "Clear all"

						contentItem: Text {
							text: "󰆴"
							font.pixelSize: 16
							font.family: theme.iconFont
							horizontalAlignment: Text.AlignHCenter
							verticalAlignment: Text.AlignVCenter
							color: clearNotificationsBtn.hovered ? theme.negative : theme.textDisabled
						}

						background: Rectangle {
							radius: 11
							color: clearNotificationsBtn.hovered ? theme.hover : theme.background
							border.color: clearNotificationsBtn.hovered ? theme.negative : theme.border
							border.width: 1
						}
					}
				}

				ListView {
					id: notiListView
					Layout.fillWidth: true
					Layout.preferredHeight: Math.min(contentHeight, Math.max(120, notiPanel.maxStackHeight - notiPanelHeader.implicitHeight - 56))
					Layout.maximumHeight: Math.max(120, notiPanel.maxStackHeight - notiPanelHeader.implicitHeight - 56)
					clip: true
					boundsBehavior: Flickable.StopAtBounds
					spacing: 6
					model: notiServer.trackedNotifications
					delegate: NotificationCard {}
				}
			}
		}
	}


	NotificationServer {
		id: notiServer
		bodySupported: true
		actionsSupported: true
		imageSupported: true
		//persistentSupported: true
		keepOnReload: true

		onNotification:  (notification) => {
			const notif = notification
			console.log("Received noti:" + notification.summary + ", with timeout: " + notification.expireTimeout)
			notif.tracked = true
		}
	}
}
