import QtQuick

// Shared non-colour settings. Every theme in this folder extends this and adds its palette.
QtObject {
    property string name: ""
    property string fontFamily: "Inter, Noto Sans, sans-serif"
    property string monoFont: "IBM Plex Mono"
    property string iconFont: "Symbols Nerd Font"

    property QtObject wsContainer: QtObject {
        property int radius: 40
        property int borderWidth: 1
    }

    property QtObject popout: QtObject {
        property int topRightRadius: 15
        property int bottomRightRadius: 15
        property int padding: 8
        property int borderWidth: 2
    }
}
