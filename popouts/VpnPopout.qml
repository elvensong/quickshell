import QtQuick
import QtQuick.Controls
import Quickshell.Io
import "../components"
import "../services"

Popout {
	edge: "top"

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
				icon: content.connected ? "" : ""
				iconSize: 28
				iconColor: content.connected ? theme.primary : theme.textDisabled
				title: VpnStatus.vpnInfo.server !== "" ? VpnStatus.vpnInfo.server : "VPN"
				subtitle: VpnStatus.vpnInfo.status
				subtitleColor: content.connected ? theme.accent : theme.textDisabled
			}

			Grid {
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
				height: 40
				text: "Connected " + (VpnStatus.vpnInfo.connected || "--")
			}

			Button {
				visible: content.connected
				text: "Disconnect"
				onClicked: stopVpnProc.running = true

				background: Rectangle {
					implicitWidth: 120
					implicitHeight: 38
					color: parent.hovered ? theme.hover : theme.surface
					border.color: theme.border
					border.width: 1
					radius: 8
				}

				contentItem: Text {
					text: parent.text
					font.pixelSize: 14
					font.family: theme.fontFamily
					color: theme.foreground
					horizontalAlignment: Text.AlignHCenter
					verticalAlignment: Text.AlignVCenter
				}
			}
		}

		Process {
			id: stopVpnProc
			command: ["nxcli", "disconnect"]
		}
	}
}
