import Quickshell
import QtQuick
import QtQuick.Controls
import Quickshell.Io
import "../../process/SystemMonitor"
import "../../modules/Theme"
import "../../themes"

Item {
    id: root

    readonly property QtObject theme: ThemeManager.currentTheme || Theme
    width: parent ? parent.width - 6 : 110
    height: 40

    signal enterIcon(QtObject iconMA, string actionType)
    signal exitIcon(string actionType)

    SystemMonitor {
        id: systemMonitor
    }

    Process {
        id: htopProcess
        command: ["kitty", "--class", "htop-popup", "-e", "btop"]
    }

    Rectangle {
        anchors.fill: parent
        radius: theme.wsContainer.radius
        border.width: 1
        border.color: theme.border
        color: theme.surface

        Row {
            id: systemMonitorRow
            anchors.centerIn: parent
            spacing: 4

            Rectangle {
                id: cpuButton
                readonly property bool hovered: cpuMouseArea.containsMouse
                readonly property bool pressed: cpuMouseArea.pressed

                width: 52
                height: 32
                radius: 12
                color: pressed ? theme.selected : hovered ? theme.hover : "transparent"
                border.width: hovered || pressed ? 1 : 0
                border.color: hovered || pressed ? theme.primary : "transparent"
                scale: pressed ? 0.94 : 1

                Row {
                    anchors.centerIn: parent
                    spacing: 3

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: "Symbols Nerd Font"
                        font.pixelSize: 18
                        color: theme.primary
                        text: ""
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        font.pixelSize: 13
                        font.family: "IBM Plex Mono"
                        font.weight: 700
                        color: theme.foreground
                        text: systemMonitor.cpuText
                    }
                }

                MouseArea {
                    id: cpuMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: root.enterIcon(this, "cpu")
                    onExited: root.exitIcon("cpu")
                    onClicked: {
                        htopProcess.running = true
                    }
                }

                ToolTip.visible: cpuMouseArea.containsMouse
                ToolTip.delay: 450
                ToolTip.text: "CPU " + systemMonitor.cpuText

                Behavior on color {
                    ColorAnimation {
                        duration: 120
                    }
                }

                Behavior on border.color {
                    ColorAnimation {
                        duration: 120
                    }
                }

                Behavior on scale {
                    NumberAnimation {
                        duration: 90
                        easing.type: Easing.OutCubic
                    }
                }
            }

            Rectangle {
                id: memoryButton
                readonly property bool hovered: memoryMouseArea.containsMouse
                readonly property bool pressed: memoryMouseArea.pressed

                width: 52
                height: 32
                radius: 12
                color: pressed ? theme.selected : hovered ? theme.hover : "transparent"
                border.width: hovered || pressed ? 1 : 0
                border.color: hovered || pressed ? theme.accent : "transparent"
                scale: pressed ? 0.94 : 1

                Row {
                    anchors.centerIn: parent
                    spacing: 3

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: "Symbols Nerd Font"
                        font.pixelSize: 18
                        color: theme.accent
                        text: ""
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        font.pixelSize: 13
                        font.family: "IBM Plex Mono"
                        font.weight: 700
                        color: theme.foreground
                        text: systemMonitor.memoryText
                    }
                }

                MouseArea {
                    id: memoryMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: root.enterIcon(this, "memory")
                    onExited: root.exitIcon("memory")
                    onClicked: {
                        htopProcess.running = true
                    }
                }

                ToolTip.visible: memoryMouseArea.containsMouse
                ToolTip.delay: 450
                ToolTip.text: "Memory " + systemMonitor.memoryText

                Behavior on color {
                    ColorAnimation {
                        duration: 120
                    }
                }

                Behavior on border.color {
                    ColorAnimation {
                        duration: 120
                    }
                }

                Behavior on scale {
                    NumberAnimation {
                        duration: 90
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }
}
