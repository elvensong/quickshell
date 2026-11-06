import QtQuick
import QtQuick.Controls
import "../services"

Item {
    id: root

    readonly property QtObject theme: ThemeManager.currentTheme
    signal clicked(QtObject iconMA, string actionType)

    width: parent ? parent.width - 6 : 96
    height: 40

    Rectangle {
        id: weatherButton
        readonly property bool hovered: weatherMouseArea.containsMouse
        readonly property bool pressed: weatherMouseArea.pressed

        anchors.fill: parent
        radius: theme.wsContainer.radius
        color: pressed ? theme.selected : hovered ? theme.hover : theme.surface
        border.color: hovered || pressed ? theme.primary : theme.border
        border.width: theme.wsContainer.borderWidth
        scale: pressed ? 0.96 : 1
        clip: true

        Row {
            id: weatherRow
            anchors.centerIn: parent
            spacing: 6

            Rectangle {
                id: weatherIconBadge
                width: 28
                height: 28
                radius: 10
                color: weatherButton.hovered || weatherButton.pressed ? theme.selected : "transparent"
                border.width: weatherButton.hovered || weatherButton.pressed ? 0 : 1
                border.color: theme.border

                Text {
                    anchors.centerIn: parent
                    text: Weather.weatherConditionIcon !== "" ? Weather.weatherConditionIcon : "󰔏"
                    font.pixelSize: 19
                    font.family: theme.iconFont
                    color: Weather.weatherConditionIcon !== "" ? theme.accent : theme.primary
                }
            }

            Column {
                width: Math.max(44, root.width - weatherIconBadge.width - 18)
                height: 28
                spacing: -1

                Text {
                    width: parent.width
                    height: 16
                    text: Weather.temperature !== "" ? Weather.temperature : Weather.status
                    font.pixelSize: 14
                    font.family: theme.monoFont
                    font.weight: 700
                    color: theme.foreground
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }

                Text {
                    width: parent.width
                    height: 12
                    text: Weather.weatherConditionType !== "" ? Weather.weatherConditionType : Weather.resolvedLocation
                    font.pixelSize: 9
                    font.family: theme.fontFamily
                    font.weight: 600
                    color: weatherButton.hovered || weatherButton.pressed ? theme.foreground : theme.textDisabled
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        MouseArea {
            id: weatherMouseArea
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                Weather.refreshWeather()
                root.clicked(weatherMouseArea, "weather")
            }
        }

        ToolTip.visible: weatherMouseArea.containsMouse
        ToolTip.delay: 450
        ToolTip.text: Weather.weatherCondition !== "" ? Weather.weatherCondition + " " + Weather.temperature : Weather.status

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
