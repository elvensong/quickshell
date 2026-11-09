import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Effects
import QtQuick.Controls
import "../components"
import "../services"


Item {
    id: root
    required property QsWindow parentWindow
    readonly property QtObject theme: ThemeManager.currentTheme
    readonly property int trayIconSize: 22
    readonly property int trayButtonSize: 32
    readonly property int trayPadding: 4
    readonly property int traySpacing: 4

    implicitWidth: trayRow.implicitWidth > 0 ? trayRow.implicitWidth + trayPadding * 2 : 0
    width: implicitWidth
    height: 40
    visible: implicitWidth > 0

    Pill {
        anchors.fill: parent
    }

    Row {
        id: trayRow
        spacing: root.traySpacing
        anchors.centerIn: parent

        Repeater {
            model: SystemTray.items

            delegate: Rectangle {
                id: trayButton
                required property var modelData
                readonly property bool hovered: trayMouseArea.containsMouse
                readonly property bool pressed: trayMouseArea.pressed

                width: root.trayButtonSize
                height: root.trayButtonSize
                radius: 12
                color: pressed ? theme.selected : hovered ? theme.hover : "transparent"
                border.color: hovered || pressed ? theme.primary : "transparent"
                border.width: hovered || pressed ? 1 : 0
                scale: pressed ? 0.94 : 1
                clip: true

                MouseArea {
                    id: trayMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.LeftButton) {
                            modelData.activate()
                        } else {
                            modelData.display(parentWindow, 0, 0)
                        }
                    }
                }

                Image {
                    id: iconImg
                    width: trayButton.hovered ? root.trayIconSize + 1 : root.trayIconSize
                    height: width
                    anchors.centerIn: parent
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    opacity: trayButton.hovered || trayButton.pressed ? 1 : 0.86
                    source: modelData.icon
                    sourceSize.width: root.trayIconSize
                    sourceSize.height: root.trayIconSize
                    // Symbolic icons (e.g. fcitx5's keyboard) are drawn dark grey; tint them to the text colour so
                    // they stay visible on dark themes. Full-colour app icons are left alone.
                    layer.enabled: modelData.icon.indexOf("-symbolic") !== -1
                    layer.effect: MultiEffect {
                        brightness: 1.0
                        colorization: 1.0
                        colorizationColor: theme.foreground
                    }

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 120
                        }
                    }
                }

                ToolTip.visible: trayMouseArea.containsMouse && modelData.title !== ""
                ToolTip.delay: 450
                ToolTip.text: modelData.title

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
