// File: modules/Internet/InternetWidget.qml
import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Io
import Quickshell.Bluetooth
import "../components"
import "../services"


Item {
    id: root
    
    readonly property QtObject theme: ThemeManager.currentTheme
    width: parent ? parent.width - 6 : 100
    height: 40
    
    signal enterIcon(QtObject iconMA, string actionType)
    signal exitIcon(string actionType)
    signal toggleIcon(QtObject iconMA, string actionType)

    property var wifi: InternetStatus.wifi
    property var ethernet: InternetStatus.ethernet

    Pill {
        anchors.fill: parent

        Row {
            id: networkWidgetRow
            anchors.centerIn: parent
            spacing: 6

            IconButton {
                id: vpnIcon
                visible: true
                width: 30
                height: 30
                fontSize: 22
                actionType: "vpn"
                icon: VpnStatus.vpnInfo.status === "connected" ? "" : ""
                iconColor: VpnStatus.vpnInfo.status === "connected" ? theme.primary : theme.textDisabled

                onEntered: VpnStatus.trigger()

                onClicked: {
                    VpnStatus.trigger()
                    root.toggleIcon(vpnIcon.mouseArea, vpnIcon.actionType)
                }
            }

            // Show WiFi icon if WiFi is connected
                IconButton {
                    id: wifiIcon
                    iconColor: (wifi !== undefined && wifi.ip !== "") ? theme.accent : theme.textDisabled
                    width: 30
                    height: 30
                    fontSize: 22
                    actionType: "network"
                    icon: (wifi !== undefined && wifi.ip !== "") ? "󰖩" : "󰖪"

                    onClicked: {
                        root.toggleIcon(wifiIcon.mouseArea, wifiIcon.actionType)
                    }
                }

            IconButton {
                id: bluetoothIcon
                readonly property var adapter: Bluetooth.defaultAdapter
                readonly property bool powered: !!adapter && adapter.enabled
                readonly property bool connected: powered && adapter.devices.values.some(d => d.connected)
                width: 30
                height: 30
                fontSize: 21
                actionType: "bluetooth"
                icon: connected ? "󰂱" : powered ? "󰂯" : "󰂲"
                iconColor: connected ? theme.accent : powered ? theme.primary : theme.textDisabled

                onClicked: root.toggleIcon(bluetoothIcon.mouseArea, bluetoothIcon.actionType)
            }

            // Show Ethernet icon if Ethernet is connected
            Text {
                visible: ethernet ? (ethernet.ip !== "") : false
                width: visible ? 30 : 0
                height: 30
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.family: "Font Awesome 6 Free"
                font.pixelSize: 20
                text: (ethernet && ethernet.ip !== "") ? "\uf6ff" : ""
                color: theme.primary
            }
        }
    }
}
