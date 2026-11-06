import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Controls
import "../modules/Theme"
import "../services"


Item {
    id: root
    required property QsWindow parentWindow
    readonly property QtObject theme: ThemeManager.currentTheme || Theme
    readonly property int trayIconSize: 22
    readonly property int trayButtonSize: 32
    readonly property int trayPadding: 4
    readonly property int traySpacing: 4

    implicitWidth: trayRow.implicitWidth > 0 ? trayRow.implicitWidth + trayPadding * 2 : 0
    width: implicitWidth
    height: 40
    visible: implicitWidth > 0

    Rectangle {
        anchors.fill: parent
        radius: theme.wsContainer.radius
        color: theme.surface
        border.color: theme.border
        border.width: 1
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
