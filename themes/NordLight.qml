pragma Singleton
import QtQuick 2.15

QtObject {
    property string name: "Nord Light"

    // Colors - Nord light palette
    readonly property color background:   "#ECEFF4" // snow storm – main background
    readonly property color foreground:   "#2E3440" // nord0 – main text color
    readonly property color primary:      "#5E81AC" // nord10 – buttons, accents
    readonly property color accent:       "#81A1C1" // nord9 – secondary UI
    readonly property color positive:     "#A3BE8C" // green – success indicators
    readonly property color negative:     "#BF616A" // red – errors, danger
    readonly property color warning:      "#D08770" // nord12 – warnings, caution
    readonly property color border:       "#D8DEE9" // snow storm – panel borders, lines
    readonly property color hover:        "#E5E9F0" // soft hover states
    readonly property color focus:        "#88C0D0" // nord8 – focus highlight
    readonly property color selected:     "#E5E9F0" // selection bg
    readonly property color textDisabled: "#7B8798" // softened nord text
    readonly property color surface:      "#FFFFFF" // cards, panels
    readonly property color shadow:       "#C8D0DD" // subtle outlines

    readonly property string fontFamily: "Inter, Noto Sans, sans-serif"

    readonly property QtObject appTheme: QtObject {
        readonly property string doomEmacs: "doom-nord-light"
        readonly property string kittyThemeFile: "NordLight.conf"
        readonly property string rofiTheme: "/usr/share/rofi/themes/Arc.rasi"
    }

    readonly property QtObject wsContainer: QtObject {
        property int radius: 40
        property int borderWidth: 2
    }

    readonly property QtObject button: QtObject {
        property int radius: 17
        property int borderWidth: 1
        property color background: primary
        property color hoverBackground: hover
        property color text: background
    }
}
