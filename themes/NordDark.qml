pragma Singleton
import QtQuick 2.15

QtObject {
    property string name: "Nord Dark"

    // Colors - Nord dark palette
    readonly property color background:   "#2E3440" // nord0 – main background
    readonly property color foreground:   "#D8DEE9" // nord6 – main text color
    readonly property color primary:      "#88C0D0" // nord8 – cyan – buttons, accents
    readonly property color accent:       "#5E81AC" // nord10 – blue – links, secondary UI
    readonly property color positive:     "#A3BE8C" // nord14-ish – success indicators
    readonly property color negative:     "#BF616A" // nord11 – errors, danger
    readonly property color warning:      "#EBCB8B" // nord13 – warnings, caution
    readonly property color border:       "#434C5E" // nord1 – panel borders, lines
    readonly property color hover:        "#4C566A" // nord2 – hover states
    readonly property color focus:        "#81A1C1" // nord9 – focus highlight
    readonly property color selected:     "#3B4252" // nord3 – selection bg
    readonly property color textDisabled: "#616E88" // faded text – inactive text
    readonly property color surface:      "#3B4252" // nord3 – cards, panels
    readonly property color shadow:       "#242933" // darker nord0 – subtle outlines

    readonly property string fontFamily: "Inter, Noto Sans, sans-serif"

    readonly property QtObject appTheme: QtObject {
        readonly property string doomEmacs: "doom-nord"
        readonly property string kittyThemeFile: "NordDark.conf"
        readonly property string rofiTheme: "/usr/share/rofi/themes/Arc-Dark.rasi"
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
