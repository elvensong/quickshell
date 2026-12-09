import Quickshell
import Quickshell.Services.UPower
import QtQuick
import "../components"
import "../services"

// Level badge + percentage and a status line (same layout as WeatherWidget); click opens BatteryPopout.
Item {
    id: root
    required property QsWindow parentWindow
    readonly property QtObject theme: ThemeManager.currentTheme
    width: parent ? parent.width - 6 : 96
    height: 40

    signal clicked(QtObject iconMA, string actionType)

    property var battery: UPower.displayDevice
    readonly property int percent: Math.round(battery.percentage * 100)
    property bool isCharging: battery.state === UPowerDeviceState.Charging
    property bool isFullyCharged: battery.state === UPowerDeviceState.FullyCharged
    readonly property color levelColor: {
        if (isCharging) return theme.accent
        if (percent <= 15) return theme.negative
        if (percent <= 30) return theme.warning
        return theme.positive
    }

    Pill {
        id: pill
        anchors.fill: parent
        hovered: batteryMouseArea.containsMouse
        scale: batteryMouseArea.pressed ? 0.96 : 1

        Row {
            anchors.centerIn: parent
            spacing: 6

            Rectangle {
                id: badge
                width: 28
                height: 28
                radius: 10
                color: pill.hovered ? theme.selected : "transparent"
                border.width: pill.hovered ? 0 : 1
                border.color: theme.border

                Text {
                    anchors.centerIn: parent
                    font.family: theme.iconFont
                    font.pixelSize: 19
                    color: root.levelColor
                    text: {
                        if (isCharging || isFullyCharged) return "󰂄"
                        if (percent > 80) return "󰁹"
                        if (percent > 60) return "󰂀"
                        if (percent > 40) return "󰁾"
                        if (percent > 20) return "󰁼"
                        return "󰁺"
                    }
                }

                // Caffeine on: hypridle won't lock/suspend
                Rectangle {
                    visible: Power.caffeine
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: -3
                    width: 14
                    height: 14
                    radius: 7
                    color: theme.accent

                    Text {
                        anchors.centerIn: parent
                        font.family: theme.iconFont
                        font.pixelSize: 8
                        color: theme.background
                        text: ""
                    }
                }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: 46
                spacing: -1

                Text {
                    width: parent.width
                    height: 16
                    text: battery.ready ? percent + "%" : "--"
                    font.pixelSize: 14
                    font.family: theme.monoFont
                    font.weight: 700
                    color: theme.foreground
                    verticalAlignment: Text.AlignVCenter
                }

                Text {
                    width: parent.width
                    height: 12
                    text: {
                        if (!battery.ready) return "no upower"
                        if (isCharging) return Power.duration(battery.timeToFull) || "charging"
                        if (isFullyCharged) return "full"
                        if (UPower.onBattery) return Power.duration(battery.timeToEmpty) || "battery"
                        return "plugged in"
                    }
                    font.pixelSize: 9
                    font.family: theme.fontFamily
                    font.weight: 600
                    color: pill.hovered ? theme.foreground : theme.textDisabled
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        MouseArea {
            id: batteryMouseArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked(batteryMouseArea, "battery")
        }

        Behavior on scale {
            NumberAnimation {
                duration: 90
                easing.type: Easing.OutCubic
            }
        }
    }
}
