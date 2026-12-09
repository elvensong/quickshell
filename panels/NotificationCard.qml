import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import "../services"

// One notification. Body click runs the app's default action; ✕ dismisses (toast: just hides the popup).
Item {
	id: card

	readonly property QtObject theme: ThemeManager.currentTheme
	required property Notification notification
	property bool toast: false
	property bool expanded: false
	readonly property bool hovered: hover.hovered
	readonly property bool critical: !!notification && notification.urgency === NotificationUrgency.Critical
	readonly property bool low: !!notification && notification.urgency === NotificationUrgency.Low
	readonly property color stripeColor: critical ? theme.negative : theme.accent
	readonly property int timeoutMs: toast && notification ? Notifications.toastTimeoutMs(notification) : 0
	readonly property string iconSource: {
		if (!notification) return ""
		if (notification.image) return notification.image
		return notification.appIcon ? Quickshell.iconPath(notification.appIcon, true) : ""
	}
	// 1 → 0 over the toast timeout; drives the progress bar
	property real remaining: 1

	implicitHeight: frame.height

	HoverHandler {
		id: hover
	}

	NumberAnimation {
		target: card
		property: "remaining"
		to: 0
		duration: card.timeoutMs
		running: card.timeoutMs > 0
		paused: running && (card.hovered || Notifications.userIdle)
		onFinished: Notifications.removeToast(card.notification)
	}

	Rectangle {
		id: frame
		width: parent.width
		height: content.implicitHeight + 24
		radius: 14
		clip: true
		opacity: card.low && !card.hovered ? 0.85 : 1
		color: card.critical
			? Qt.tint(theme.background, Qt.rgba(theme.negative.r, theme.negative.g, theme.negative.b, 0.12))
			: card.hovered ? theme.hover : theme.background
		border.width: 1
		border.color: card.critical ? theme.negative : card.hovered ? theme.accent : theme.border

		Behavior on color {
			ColorAnimation { duration: 120 }
		}

		Rectangle {
			visible: !card.low
			x: 6
			y: 12
			width: 4
			height: parent.height - 24
			radius: 2
			color: card.stripeColor
		}

		MouseArea {
			anchors.fill: parent
			cursorShape: Qt.PointingHandCursor
			onClicked: if (card.notification) Notifications.activate(card.notification)
		}

		Row {
			id: content
			x: 18
			y: 12
			width: parent.width - 30
			spacing: 10

			Rectangle {
				width: 36
				height: 36
				radius: 10
				color: theme.surface

				Image {
					id: icon
					anchors.fill: parent
					anchors.margins: 4
					source: card.iconSource
					sourceSize: Qt.size(64, 64)
					fillMode: Image.PreserveAspectFit
					asynchronous: true
					visible: status === Image.Ready
				}

				Text {
					anchors.centerIn: parent
					visible: !icon.visible
					text: "󰂚"
					font.pixelSize: 18
					font.family: theme.iconFont
					color: card.stripeColor
				}
			}

			Column {
				width: parent.width - 46
				spacing: 3

				Item {
					width: parent.width
					height: 16

					Text {
						anchors.left: parent.left
						anchors.right: closeButton.left
						anchors.verticalCenter: parent.verticalCenter
						text: {
							if (!card.notification) return ""
							const time = Notifications.now, ago = Notifications.relativeTime(card.notification)
							// The center's group header already names the app
							if (!card.toast) return ago
							return (card.notification.appName || "Notification") + (ago ? " · " + ago : "")
						}
						font.pixelSize: 11
						font.family: theme.fontFamily
						font.weight: 600
						color: theme.textDisabled
						elide: Text.ElideRight
					}

					Text {
						id: closeButton
						anchors.right: parent.right
						anchors.verticalCenter: parent.verticalCenter
						visible: card.toast || card.hovered
						text: "✕"
						font.pixelSize: 12
						color: closeMouse.containsMouse ? theme.negative : theme.textDisabled

						MouseArea {
							id: closeMouse
							anchors.fill: parent
							anchors.margins: -6
							hoverEnabled: true
							cursorShape: Qt.PointingHandCursor
							onClicked: {
								if (!card.notification) return
								if (card.toast) Notifications.removeToast(card.notification)
								else Notifications.dismiss(card.notification)
							}
						}
					}
				}

				Text {
					width: parent.width
					visible: text !== ""
					text: card.notification ? card.notification.summary : ""
					font.pixelSize: 14
					font.family: theme.fontFamily
					font.weight: 700
					color: theme.foreground
					wrapMode: Text.Wrap
					maximumLineCount: 2
					elide: Text.ElideRight
				}

				Text {
					id: body
					width: parent.width
					visible: text !== ""
					// StyledText collapses plain newlines
					text: card.notification ? card.notification.body.replace(/\n/g, "<br>") : ""
					textFormat: Text.StyledText
					font.pixelSize: 13
					font.family: theme.fontFamily
					color: theme.foreground
					opacity: 0.85
					wrapMode: Text.Wrap
					maximumLineCount: card.expanded ? 1000 : 3
					elide: Text.ElideRight
				}

				Text {
					visible: body.truncated || card.expanded
					text: card.expanded ? "Show less" : "Show more"
					font.pixelSize: 11
					font.family: theme.fontFamily
					font.weight: 700
					color: theme.accent

					MouseArea {
						anchors.fill: parent
						anchors.margins: -4
						cursorShape: Qt.PointingHandCursor
						onClicked: card.expanded = !card.expanded
					}
				}

				Flow {
					width: parent.width
					spacing: 6
					topPadding: 4
					visible: actionRepeater.count > 0

					Repeater {
						id: actionRepeater
						model: card.notification ? card.notification.actions.filter(a => a.identifier !== "default") : []

						Rectangle {
							required property var modelData
							width: actionLabel.implicitWidth + 22
							height: 28
							radius: 14
							color: actionMouse.containsMouse ? theme.hover : theme.surface
							border.width: 1
							border.color: actionMouse.containsMouse ? theme.accent : theme.border

							Text {
								id: actionLabel
								anchors.centerIn: parent
								text: modelData.text
								font.pixelSize: 12
								font.family: theme.fontFamily
								font.weight: 600
								color: theme.foreground
							}

							MouseArea {
								id: actionMouse
								anchors.fill: parent
								hoverEnabled: true
								cursorShape: Qt.PointingHandCursor
								onClicked: modelData.invoke()
							}
						}
					}
				}
			}
		}

		// Toast countdown; pauses while hovered or while the user is idle
		Rectangle {
			visible: card.timeoutMs > 0
			anchors.bottom: parent.bottom
			width: parent.width * card.remaining
			height: 3
			color: card.stripeColor
			opacity: 0.6
		}
	}
}
