pragma Singleton
import QtQuick 2.15

QtObject {
    property string name: "Atom One Dark"

    // Colors - Atom One Dark palette
    readonly property color background:   "#282C34" // main background
    readonly property color foreground:   "#ABB2BF" // main text color
    readonly property color primary:      "#61AFEF" // blue – buttons, accents
    readonly property color accent:       "#56B6C2" // cyan – links, secondary UI
    readonly property color positive:     "#98C379" // green – success indicators
    readonly property color negative:     "#E06C75" // red – errors, danger
    readonly property color warning:      "#E5C07B" // yellow – warnings, caution
    readonly property color border:       "#3E4451" // panel borders, lines
    readonly property color hover:        "#353B45" // hover states
    readonly property color focus:        "#528BFF" // focus highlight
    readonly property color selected:     "#3E4451" // selection bg
    readonly property color textDisabled: "#5C6370" // inactive text
    readonly property color surface:      "#2C313C" // cards, panels
    readonly property color shadow:       "#1E222A" // subtle outlines

    // Typography
    readonly property string fontFamily: "Inter, Noto Sans, sans-serif"

    // Application theme names
    readonly property QtObject appTheme: QtObject {
        readonly property string doomEmacs: "doom-one"
        readonly property string kittyThemeFile: "AtomOneDark.conf"
        readonly property string rofiTheme: "/home/eve/.config/rofi/my-theme.rasi"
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
