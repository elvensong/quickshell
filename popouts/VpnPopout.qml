import QtQuick
import QtQuick.Controls
import "../components"
import "../services"

Popout {
	edge: "top"

	onShowingChanged: if (showing) VpnStatus.trigger()

	contents: Item {
		id: content
		readonly property bool connected: VpnStatus.vpnInfo.status === "connected"

		implicitWidth: 320
		implicitHeight: column.implicitHeight

		Column {
			id: column
			width: parent.width
			spacing: 12

			PopoutHeader {
				icon: content.connected ? "" : ""
				iconSize: 28
				iconColor: content.connected ? theme.primary : theme.textDisabled
				title: VpnStatus.vpnInfo.server !== "" ? VpnStatus.vpnInfo.server : "VPN"
				subtitle: VpnStatus.vpnInfo.status || "checking…"
				subtitleColor: content.connected ? theme.accent : theme.textDisabled
			}

			Grid {
				visible: content.connected
				width: parent.width
				columns: 2
				columnSpacing: 8
				rowSpacing: 8

				StatTile { width: (parent.width - 8) / 2; icon: "󰌗"; label: "Protocol"; value: VpnStatus.vpnInfo.protocol || "--"; valueSize: 15 }
				StatTile { width: (parent.width - 8) / 2; icon: "󰩟"; label: "IP"; value: VpnStatus.vpnInfo.ip || "--"; valueSize: 15 }
				StatTile { width: (parent.width - 8) / 2; icon: "󰇖"; label: "DNS"; value: VpnStatus.vpnInfo.dns || "--"; valueSize: 13 }
				StatTile { width: (parent.width - 8) / 2; icon: "󰓅"; label: "Throughput"; value: VpnStatus.vpnInfo.throughput || "--"; valueSize: 13 }
			}

			InfoStrip {
				visible: content.connected
				height: 40
				text: "Connected " + (VpnStatus.vpnInfo.connected || "--")
			}

			// nxcli is waiting for an answer (OTP passcode, OTP method, ...)
			Card {
				visible: VpnStatus.prompt !== ""
				width: parent.width
				height: promptColumn.implicitHeight + 24
				radius: 12
				border.color: theme.accent

				Column {
					id: promptColumn
					x: 12
					y: 12
					width: parent.width - 24
					spacing: 10

					Text {
						width: parent.width
						text: VpnStatus.prompt
						textFormat: Text.PlainText
						wrapMode: Text.Wrap
						font.pixelSize: 12
						font.family: theme.monoFont
						color: theme.foreground
					}

					Rectangle {
						width: parent.width
						height: 40
						radius: 10
						color: theme.background
						border.width: 1
						border.color: answerField.activeFocus ? theme.accent : theme.border

						TextField {
							id: answerField
							anchors.fill: parent
							anchors.leftMargin: 10
							anchors.rightMargin: 10
							placeholderText: /passcode/i.test(VpnStatus.prompt) ? "OTP code" : "Answer"
							placeholderTextColor: theme.textDisabled
							color: theme.foreground
							font.pixelSize: 16
							font.family: theme.monoFont
							background: null
							// Grab focus as soon as a prompt shows up
							visible: VpnStatus.prompt !== ""
							onVisibleChanged: if (visible) { text = ""; forceActiveFocus() }
							onAccepted: if (text !== "") VpnStatus.answer(text)
							Keys.onEscapePressed: VpnStatus.cancel()
						}
					}

					Row {
						spacing: 8

						Button {
							id: submitButton
							text: "Submit"
							enabled: answerField.text !== ""
							onClicked: VpnStatus.answer(answerField.text)

							background: Rectangle {
								implicitWidth: 96
								implicitHeight: 34
								radius: 9
								opacity: submitButton.enabled ? 1 : 0.5
								color: submitButton.hovered ? Qt.darker(theme.accent, 1.1) : theme.accent
							}

							contentItem: Text {
								text: submitButton.text
								font.pixelSize: 13
								font.family: theme.fontFamily
								font.weight: 600
								color: theme.background
								horizontalAlignment: Text.AlignHCenter
								verticalAlignment: Text.AlignVCenter
							}
						}

						Button {
							id: cancelButton
							text: "Cancel"
							onClicked: VpnStatus.cancel()

							background: Rectangle {
								implicitWidth: 96
								implicitHeight: 34
								radius: 9
								color: cancelButton.hovered ? theme.hover : theme.surface
								border.width: 1
								border.color: theme.border
							}

							contentItem: Text {
								text: cancelButton.text
								font.pixelSize: 13
								font.family: theme.fontFamily
								font.weight: 600
								color: theme.foreground
								horizontalAlignment: Text.AlignHCenter
								verticalAlignment: Text.AlignVCenter
							}
						}
					}
				}
			}

			Button {
				id: actionButton
				visible: VpnStatus.prompt === ""
				width: parent.width
				enabled: !VpnStatus.busy
				text: VpnStatus.busy ? (content.connected ? "Disconnecting…" : "Connecting…")
					: content.connected ? "Disconnect" : "Connect to Integro"
				onClicked: content.connected ? VpnStatus.disconnect() : VpnStatus.connect()

				background: Rectangle {
					implicitHeight: 40
					radius: 10
					opacity: actionButton.enabled ? 1 : 0.6
					color: content.connected ? (actionButton.hovered ? theme.hover : theme.surface)
						: (actionButton.hovered ? Qt.darker(theme.accent, 1.1) : theme.accent)
					border.color: content.connected ? (actionButton.hovered ? theme.negative : theme.border) : "transparent"
					border.width: 1
				}

				contentItem: Text {
					text: actionButton.text
					font.pixelSize: 14
					font.family: theme.fontFamily
					font.weight: 600
					color: content.connected ? (actionButton.hovered ? theme.negative : theme.foreground) : theme.background
					horizontalAlignment: Text.AlignHCenter
					verticalAlignment: Text.AlignVCenter
				}
			}
		}
	}
}
