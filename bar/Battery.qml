import Quickshell
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../modules/Theme"
import "../services"



Item {
    id: root
    required property QsWindow parentWindow
    readonly property QtObject theme: ThemeManager.currentTheme || Theme
    width: parent ? parent.width - 6 : implicitWidth
    height: 40
    implicitWidth: batteryRow.implicitWidth + 18

    property var battery: UPower.displayDevice
    property bool isCharging: battery.state === UPowerDeviceState.Charging
    property bool isFullyCharged: battery.state === UPowerDeviceState.FullyCharged

    Rectangle {
        anchors.fill: parent
        radius: theme.wsContainer.radius
        border.width: 2
        border.color: theme.border
        color: theme.surface
        anchors.margins: 0

        Row {
            id: batteryRow
            anchors.centerIn: parent
            spacing: 6

            Text {
                anchors.verticalCenter: parent.verticalCenter
                font.family: "Symbols Nerd Font"
                font.pixelSize: 20
                color: {
                    if (isCharging) return theme.accent
                    if (isFullyCharged) return theme.positive
                    if (battery.percentage <= 0.2) return theme.negative
                    return theme.foreground
                }
                text: {
                    if (isCharging || isFullyCharged) return "󰂄"
                    if (battery.percentage > 0.8) return "󰁹"
                    if (battery.percentage > 0.6) return "󰂀"
                    if (battery.percentage > 0.4) return "󰁾"
                    if (battery.percentage > 0.2) return "󰁼"
                    return "󰁺"
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: 14
                font.family: "IBM Plex Mono"
                font.weight: 500
                color: theme.foreground
                text: isFullyCharged ? "F" : Math.round(battery.percentage * 100) + "%"
            }
        }
    }
}
