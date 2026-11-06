pragma Singleton
import QtQuick 2.15

QtObject {
    property string name: "Atom One Light"

    // Colors - Atom One Light palette
    readonly property color background:   "#FAFAFA" // main background
    readonly property color foreground:   "#383A42" // main text color
    readonly property color primary:      "#0184BC" // blue – buttons, accents
    readonly property color accent:       "#4078F2" // cyan – links, secondary UI
    readonly property color positive:     "#50A14F" // green – success indicators
    readonly property color negative:     "#E45649" // red – errors, danger
    readonly property color warning:      "#C18401" // orange – warnings, caution
    readonly property color border:       "#E5E5E5" // panel borders, lines
    readonly property color hover:        "#F0F0F0" // hover states
    readonly property color focus:        "#A0A0A0" // focus highlight
    readonly property color selected:     "#E5E5E5" // selection bg
    readonly property color textDisabled: "#A0A0A0" // inactive text
    readonly property color surface:      "#FFFFFF" // cards, panels
    readonly property color shadow:        "#D0D0D0" // subtle outlines

    // Typography
    readonly property string fontFamily: "Inter, Noto Sans, sans-serif"

    // Application theme names
    readonly property QtObject appTheme: QtObject {
        readonly property string doomEmacs: "doom-one-light"
        readonly property string kittyThemeFile: "AtomOneLight.conf"
        readonly property string rofiTheme: "/usr/share/rofi/themes/Paper.rasi"
    }

    // Component defaults
    readonly property QtObject wsContainer: QtObject {
        property int radius: 40
        property int borderWidth: 2
    }

    readonly property QtObject button: QtObject {
        property int radius: 17
        property int borderWidth: 1
        property color background: primary
        property color hoverBackground: hover
        property color text: "#FFFFFF"
    }
}
