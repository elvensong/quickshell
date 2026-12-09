import QtQuick
import QtQuick.Controls
import Quickshell.Bluetooth
import "../bar"
import "../components"
import "../services"

Popout {
	id: popout
	edge: "top"

	// Stop scanning when the popout closes; discovery drains battery and spams the device list
	onShowingChanged: if (!showing && Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.discovering = false

	contents: Item {
		id: content

		readonly property var adapter: Bluetooth.defaultAdapter
		readonly property bool powered: !!adapter && adapter.enabled
		// Connected, then paired, then discovered devices that have a real name
		// (unnamed ones report their MAC, e.g. "0C-CD-B4-32-07-FB", as the name)
		readonly property var devices: !adapter ? [] : adapter.devices.values
			.filter(d => d.paired || d.connected || (d.name && !/^([0-9A-F]{2}[-:]){5}[0-9A-F]{2}$/i.test(d.name)))
			.sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))

		function iconFor(device) {
			const icon = device.icon || ""
			if (icon.indexOf("audio") === 0) return ""
			if (icon === "input-mouse") return "󰍽"
			if (icon === "input-keyboard") return ""
			if (icon === "phone") return ""
			if (icon === "computer") return ""
			return "󰂯"
		}

		function statusFor(device) {
			if (device.pairing) return "Pairing…"
			if (device.state === BluetoothDeviceState.Connecting) return "Connecting…"
			if (device.state === BluetoothDeviceState.Disconnecting) return "Disconnecting…"
			if (device.connected) return "Connected" + (device.batteryAvailable ? " · " + Math.round(device.battery * 100) + "%" : "")
			return device.paired ? "Paired" : "Available"
		}

		implicitWidth: 360
		implicitHeight: column.implicitHeight

		Column {
			id: column
			width: parent.width
			spacing: 12

			Item {
				width: parent.width
				height: header.implicitHeight

				PopoutHeader {
					id: header
					width: parent.width - 60
					icon: content.powered ? "󰂯" : "󰂲"
					iconSize: 28
					iconColor: content.powered ? theme.accent : theme.textDisabled
					title: content.adapter ? content.adapter.name : "Bluetooth"
					subtitle: !content.adapter ? "No adapter found"
						: !content.powered ? "Off"
						: content.devices.filter(d => d.connected).length + " connected"
				}

				AudioToggle {
					visible: !!content.adapter
					anchors.right: parent.right
					anchors.verticalCenter: parent.verticalCenter
					checked: content.powered
					onToggled: on => content.adapter.enabled = on
				}
			}

			Column {
				visible: content.powered
				width: parent.width
				spacing: 6

				// Scrolls past ~5 devices (scan results get long) instead of growing down the screen
				ListView {
					id: deviceList
					width: parent.width
					height: Math.min(contentHeight, 290)
					clip: true
					spacing: 6
					boundsBehavior: Flickable.StopAtBounds
					model: content.devices

					ScrollBar.vertical: ScrollBar {
						policy: deviceList.contentHeight > deviceList.height ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
					}

					delegate: Card {
						id: row
						required property var modelData
						readonly property bool busy: modelData.pairing
							|| modelData.state === BluetoothDeviceState.Connecting
							|| modelData.state === BluetoothDeviceState.Disconnecting

						// Leave room for the scrollbar when it shows
						width: deviceList.width - (deviceList.contentHeight > deviceList.height ? 10 : 0)
						height: 52
						radius: 12
						border.color: modelData.connected ? theme.accent : theme.border

						Text {
							id: deviceIcon
							x: 14
							anchors.verticalCenter: parent.verticalCenter
							text: content.iconFor(row.modelData)
							font.pixelSize: 20
							font.family: theme.iconFont
							color: row.modelData.connected ? theme.accent : theme.textDisabled
						}

						Column {
							anchors.left: deviceIcon.right
							anchors.leftMargin: 12
							anchors.right: actions.left
							anchors.rightMargin: 8
							anchors.verticalCenter: parent.verticalCenter

							Text {
								width: parent.width
								text: row.modelData.name || row.modelData.address
								font.pixelSize: 13
								font.family: theme.fontFamily
								font.weight: 700
								color: theme.foreground
								elide: Text.ElideRight
							}

							Text {
								width: parent.width
								text: content.statusFor(row.modelData)
								font.pixelSize: 11
								font.family: theme.fontFamily
								color: row.modelData.connected ? theme.accent : theme.textDisabled
								elide: Text.ElideRight
							}
						}

						Row {
							id: actions
							anchors.right: parent.right
							anchors.rightMargin: 10
							anchors.verticalCenter: parent.verticalCenter
							spacing: 6

							Rectangle {
								anchors.verticalCenter: parent.verticalCenter
								width: actionLabel.implicitWidth + 22
								height: 28
								radius: 14
								opacity: row.busy ? 0.5 : 1
								color: actionMouse.containsMouse ? theme.hover : theme.background
								border.width: 1
								border.color: actionMouse.containsMouse ? theme.accent : theme.border

								Text {
									id: actionLabel
									anchors.centerIn: parent
									text: row.modelData.connected ? "Disconnect" : row.modelData.paired ? "Connect" : "Pair"
									font.pixelSize: 12
									font.family: theme.fontFamily
									font.weight: 600
									color: theme.foreground
								}

								MouseArea {
									id: actionMouse
									anchors.fill: parent
									enabled: !row.busy
									hoverEnabled: true
									cursorShape: Qt.PointingHandCursor
									onClicked: {
										const d = row.modelData
										if (d.connected) {
											d.disconnect()
										} else if (d.paired) {
											d.connect()
										} else {
											// Trusted devices reconnect on their own later
											d.trusted = true
											d.pair()
										}
									}
								}
							}

							Text {
								visible: row.modelData.paired
								anchors.verticalCenter: parent.verticalCenter
								text: "✕"
								font.pixelSize: 12
								color: forgetMouse.containsMouse ? theme.negative : theme.textDisabled

								MouseArea {
									id: forgetMouse
									anchors.fill: parent
									anchors.margins: -6
									hoverEnabled: true
									cursorShape: Qt.PointingHandCursor
									onClicked: row.modelData.forget()
								}
							}
						}
					}
				}

				InfoStrip {
					visible: content.devices.length === 0
					text: "No devices yet — scan to find one"
				}
			}

			Rectangle {
				visible: content.powered
				width: parent.width
				height: 38
				radius: 12
				color: scanMouse.containsMouse ? theme.hover : theme.surface
				border.width: 1
				border.color: content.adapter && content.adapter.discovering ? theme.accent : theme.border

				Text {
					anchors.centerIn: parent
					text: content.adapter && content.adapter.discovering ? "Scanning… (click to stop)" : "Scan for devices"
					font.pixelSize: 13
					font.family: theme.fontFamily
					font.weight: 600
					color: theme.foreground
				}

				MouseArea {
					id: scanMouse
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: content.adapter.discovering = !content.adapter.discovering
				}
			}
		}
	}
}
