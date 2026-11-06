import QtQuick
import "../components"
import "../services"

Popout {
	edge: "top"

	contents: Item {
		id: content
		readonly property var wifi: InternetStatus.wifi

		implicitWidth: 300
		implicitHeight: column.implicitHeight

		Column {
			id: column
			width: parent.width
			spacing: 12

			PopoutHeader {
				icon: content.wifi.ip !== "" ? "󰖩" : "󰖪"
				iconColor: content.wifi.ip !== "" ? theme.accent : theme.textDisabled
				title: content.wifi.ssid !== "" ? content.wifi.ssid : "Disconnected"
				subtitle: content.wifi.ip !== "" ? "Wi-Fi connected" : "No active Wi-Fi connection"
			}

			StatTile {
				width: parent.width
				icon: "󰩟"
				iconColor: theme.primary
				iconSize: 20
				contentSpacing: 10
				label: "IP address"
				value: content.wifi.ip || "--"
				valueSize: 18
			}

			Grid {
				width: parent.width
				columns: 2
				columnSpacing: 8
				rowSpacing: 8

				StatTile { width: (parent.width - 8) / 2; icon: "󰈀"; label: "Interface"; value: content.wifi.interfaceName || "--"; valueSize: 15 }
				StatTile { width: (parent.width - 8) / 2; icon: "󰤨"; label: "Signal"; value: content.wifi.signalStrength > 0 ? content.wifi.signalStrength + "%" : "--" }
				StatTile { width: (parent.width - 8) / 2; icon: "󰓅"; label: "Speed"; value: content.wifi.speed > 0 ? content.wifi.speed + " Mb/s" : "--" }
				StatTile { width: (parent.width - 8) / 2; icon: "󰌘"; label: "Gateway"; value: content.wifi.gateway || "--"; valueSize: 14 }
			}

			InfoStrip {
				text: "Latency " + (content.wifi.latency > 0 ? content.wifi.latency + " ms" : "--") + "  •  Loss " + content.wifi.packetLoss + "%"
			}
		}
	}
}
