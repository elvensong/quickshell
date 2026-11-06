import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Services.Notifications
import "../services"

Item {
	id: notiDelegateItem
	readonly property QtObject theme: ThemeManager.currentTheme
	readonly property bool actionable: !!notiItem
	property bool hovered: notiMouseArea.containsMouse

	required property Notification modelData
	readonly property Notification notiItem: modelData
	/* required property string title */
	/* required property string body */
	width: ListView.view ? ListView.view.width : 0

	implicitHeight: cardShell.implicitHeight + 4

	Timer {
		id: notiTimeout
		interval: notiItem && notiItem.expireTimeout > 0 ? notiItem.expireTimeout : 30000
		running: notiItem && notiItem.expireTimeout !== 0
		repeat: false
		onTriggered: {
			if (!notiItem) return
			notiItem.expire()
		}
	}

	MouseArea {
		id: notiMouseArea
		anchors.fill: parent
		hoverEnabled: true
		cursorShape: Qt.PointingHandCursor

		onClicked: {
			if (!notiItem) {
				console.error("Error: notiItem is null or undefined")
				return
			}
			
			notiItem.dismiss()
		}
	}

	Item {
		id: cardShell
		anchors.fill: parent
		anchors.margins: 2
		implicitHeight: cardFrame.implicitHeight + 2

		Rectangle {
			anchors.fill: cardFrame
			anchors.topMargin: 6
			anchors.leftMargin: 8
			color: theme.shadow
			opacity: notiDelegateItem.hovered ? 0.24 : 0.14
			radius: 22
		}

		Rectangle {
			id: cardFrame
			width: parent.width - 8
			implicitHeight: cardContent.implicitHeight + 28
			anchors.horizontalCenter: parent.horizontalCenter
			color: notiDelegateItem.hovered ? theme.hover : theme.background
			border.color: notiDelegateItem.hovered ? theme.accent : theme.border
			border.width: 1
			radius: 18

			Rectangle {
				width: 6
				radius: 3
				anchors.left: parent.left
				anchors.leftMargin: 10
				anchors.top: parent.top
				anchors.bottom: parent.bottom
				anchors.topMargin: 12
				anchors.bottomMargin: 12
				color: theme.accent
				opacity: notiDelegateItem.hovered ? 0.9 : 0.7
			}

			Item {
				id: cardContent
				anchors.fill: parent
				anchors.margins: 14
				anchors.leftMargin: 28
				implicitHeight: notiLayout.implicitHeight

				ColumnLayout {
					id: notiLayout
					width: parent.width
					spacing: 10

					RowLayout {
						Layout.fillWidth: true
						spacing: 10

						Rectangle {
							implicitWidth: 32
							implicitHeight: 32
							radius: 10
							color: theme.surface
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
							spacing: 2

							Text {
								id: title
								text: notiItem ? notiItem.summary || "Notification" : ""
								font.pixelSize: 16
								font.family: theme.fontFamily
								font.weight: 700
								color: theme.foreground
								wrapMode: Text.Wrap
								maximumLineCount: 2
								elide: Text.ElideRight
								Layout.fillWidth: true
								enabled: !!notiItem
								visible: !!notiItem
							}

								Text {
									text: notiItem ? notiItem.appName || "" : ""
									font.pixelSize: 11
									font.family: theme.fontFamily
									color: theme.textDisabled
									opacity: 0.85
									visible: text !== ""
								}
						}
					}

					Rectangle {
						Layout.fillWidth: true
						implicitHeight: bodyText.implicitHeight + 18
						radius: 12
						color: theme.surface
						border.color: theme.border
						border.width: 1
						visible: bodyText.text !== ""

						Text {
							id: bodyText
							anchors.fill: parent
							anchors.margins: 10
							text: notiItem ? notiItem.body || "" : ""
							font.pixelSize: 14
							font.family: theme.fontFamily
							color: theme.foreground
							wrapMode: Text.Wrap
							clip: false
							enabled: !!notiItem
						}
					}

					RowLayout {
						id: notiActionBtnLayout
						Layout.fillWidth: true
						spacing: 8
						enabled: !!notiItem
						visible: !!notiItem

						Repeater {
							model: notiItem ? notiItem.actions || [] : []

							Button {
								id: notiItemActionBtn
								text: modelData.text
								Layout.fillWidth: true

								onClicked: {
									if (!modelData || typeof modelData.invoke !== 'function') {
										console.error("Invalid notification action")
										return
									}
									console.log("Invoking action for notification")
									modelData.invoke()
								}

								contentItem: Text {
									text: notiItemActionBtn.text
									font.pixelSize: 13
									font.family: theme.fontFamily
									font.weight: 700
									horizontalAlignment: Text.AlignHCenter
									verticalAlignment: Text.AlignVCenter
									color: theme.foreground
								}

								background: Rectangle {
									implicitHeight: 38
									radius: 11
									color: notiItemActionBtn.hovered ? theme.hover : theme.surface
									border.color: notiItemActionBtn.hovered ? theme.accent : theme.border
									border.width: 1
								}
							}
						}
					}
				}
			}
		}
	}
}
