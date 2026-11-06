pragma Singleton
import QtQuick
import Quickshell.Io
import "../modules/Theme"
import "../themes"

Item {
    property QtObject currentTheme: themeRegistry.length > 0 ? themeRegistry[0].component : null
    property string currentThemeKey: themeRegistry.length > 0 ? themeRegistry[0].key : ""
    property string currentThemeFamily: themeRegistry.length > 0 ? themeRegistry[0].family : ""
    property string currentThemeMode: themeRegistry.length > 0 ? themeRegistry[0].mode : ""
    property bool isDark: currentThemeMode === "Dark"
    property bool hasAlternateThemeMode: !!findThemeEntry("", currentThemeFamily, currentThemeMode === "Dark" ? "Light" : "Dark")
    property bool emacsThemeSyncEnabled: false
    property bool kittyThemeSyncEnabled: false
    property bool rofiThemeSyncEnabled: false
    property string requestedEmacsThemeName: ""
    property string lastSyncedEmacsThemeName: ""
    property string inFlightEmacsThemeName: ""
    property string requestedKittyThemeFile: ""
    property string lastSyncedKittyThemeFile: ""
    property string inFlightKittyThemeFile: ""
    property string requestedRofiTheme: ""
    property string lastSyncedRofiTheme: ""
    property string inFlightRofiTheme: ""
    readonly property var availableThemeFamilies: {
        const families = []
        for (const entry of themeRegistry) {
            if (families.indexOf(entry.family) === -1) {
                families.push(entry.family)
            }
        }
        return families
    }

    readonly property var themeRegistry: [
        { key: "AtomOneDark", family: "AtomOne", mode: "Dark", component: AtomOneDark },
        { key: "AtomOneLight", family: "AtomOne", mode: "Light", component: AtomOneLight },
        { key: "GruvboxDark", family: "Gruvbox", mode: "Dark", component: GruvboxDark },
        { key: "GruvboxLight", family: "Gruvbox", mode: "Light", component: GruvboxLight },
        { key: "NordDark", family: "Nord", mode: "Dark", component: NordDark },
        { key: "NordLight", family: "Nord", mode: "Light", component: NordLight }
    ]

    function findThemeEntry(key, family, mode) {
        for (const entry of themeRegistry) {
            if (key !== undefined && key !== "" && entry.key === key) {
                return entry
            }
            if (family !== undefined && family !== "" && entry.family === family && entry.mode === mode) {
                return entry
            }
        }

        if (family !== undefined && family !== "" && (mode === undefined || mode === "")) {
            for (const entry of themeRegistry) {
                if (entry.family === family && entry.mode === "Dark") {
                    return entry
                }
            }
            for (const entry of themeRegistry) {
                if (entry.family === family) {
                    return entry
                }
            }
        }

        return null
    }

    function applyThemeEntry(entry) {
        if (!entry) {
            return false
        }

        currentTheme = entry.component
        currentThemeKey = entry.key
        currentThemeFamily = entry.family
        currentThemeMode = entry.mode
        return true
    }

    function loadTheme(themeName, mode) {
        const exactMatch = findThemeEntry("", themeName, mode)
        if (applyThemeEntry(exactMatch)) {
            return true
        }

        const keyMatch = findThemeEntry(themeName + mode, "", "")
        if (applyThemeEntry(keyMatch)) {
            return true
        }

        const familyOnly = findThemeEntry("", themeName, "")
        return applyThemeEntry(familyOnly)
    }

    function nextThemeEntry() {
        const alternateMode = currentThemeMode === "Dark" ? "Light" : "Dark"
        const alternateEntry = findThemeEntry("", currentThemeFamily, alternateMode)
        if (alternateEntry) {
            return alternateEntry
        }
        return findThemeEntry(currentThemeKey, "", "")
    }

    function toggleTheme() {
        const nextEntry = nextThemeEntry()
        if (!nextEntry || nextEntry.key === currentThemeKey) {
            return false
        }

        return applyThemeEntry(nextEntry)
    }

    function setThemeFamily(themeFamily) {
        const preferredModeEntry = findThemeEntry("", themeFamily, currentThemeMode)
        if (applyThemeEntry(preferredModeEntry)) {
            return true
        }

        const familyEntry = findThemeEntry("", themeFamily, "")
        return applyThemeEntry(familyEntry)
    }

    function syncEmacsTheme() {
        if (!emacsThemeSyncEnabled || !currentTheme || !currentTheme.appTheme) {
            return false
        }

        requestedEmacsThemeName = currentTheme.appTheme.doomEmacs
        if (requestedEmacsThemeName === "") {
            return false
        }

        if (switchEmacsTheme.running) {
            return true
        }

        if (requestedEmacsThemeName === lastSyncedEmacsThemeName) {
            return true
        }

        inFlightEmacsThemeName = requestedEmacsThemeName
        switchEmacsTheme.command = ["emacsclient", "-e", "(my/switch-theme '" + inFlightEmacsThemeName + ")"]
        switchEmacsTheme.running = true
        return true
    }

    function kittyThemePath(themeFile) {
        return Qt.resolvedUrl("../themes/kitty/" + themeFile).toString().replace("file://", "")
    }

    function kittyActiveThemePath() {
        return "/home/eve/.config/kitty/theme.conf"
    }

    function syncKittyTheme() {
        if (!kittyThemeSyncEnabled || !currentTheme || !currentTheme.appTheme) {
            return false
        }

        requestedKittyThemeFile = currentTheme.appTheme.kittyThemeFile || ""
        if (requestedKittyThemeFile === "") {
            return false
        }

        if (switchKittyTheme.running) {
            return true
        }

        if (requestedKittyThemeFile === lastSyncedKittyThemeFile) {
            return true
        }

        inFlightKittyThemeFile = requestedKittyThemeFile
        switchKittyTheme.command = [
            "sh", "-lc",
            "src=\"$1\"; target=\"$2\"; tmp=\"${target}.quickshell-tmp\"; " +
            "cp \"$src\" \"$tmp\" && mv -f \"$tmp\" \"$target\"; " +
            "for sock in /tmp/kitty-*; do " +
            "  [ -S \"$sock\" ] || continue; " +
            "  kitten @ --to \"unix:$sock\" set-colors --all --configured \"$target\" >/dev/null 2>&1 || true; " +
            "done",
            "sh",
            kittyThemePath(inFlightKittyThemeFile),
            kittyActiveThemePath()
        ]
        switchKittyTheme.running = true
        return true
    }

    function rofiConfigPath() {
        return "/home/eve/.config/rofi/config.rasi"
    }

    function syncRofiTheme() {
        if (!rofiThemeSyncEnabled || !currentTheme || !currentTheme.appTheme) {
            return false
        }

        requestedRofiTheme = currentTheme.appTheme.rofiTheme || ""
        if (requestedRofiTheme === "") {
            return false
        }

        if (switchRofiTheme.running) {
            return true
        }

        if (requestedRofiTheme === lastSyncedRofiTheme) {
            return true
        }

        inFlightRofiTheme = requestedRofiTheme
        switchRofiTheme.command = [
            "sh", "-lc",
            "theme=\"$1\"; config=\"$2\"; tmp=\"${config}.quickshell-tmp\"; " +
            "awk -v theme=\"$theme\" 'BEGIN { done=0 } " +
            "/^[[:space:]]*@theme[[:space:]]+/ && !done { print \"@theme \\\"\" theme \"\\\"\"; done=1; next } " +
            "{ print } END { if (!done) print \"@theme \\\"\" theme \"\\\"\" }' \"$config\" > \"$tmp\" && mv -f \"$tmp\" \"$config\"",
            "sh",
            inFlightRofiTheme,
            rofiConfigPath()
        ]
        switchRofiTheme.running = true
        return true
    }

    onCurrentThemeChanged: {
        console.log("Theme changed to " + currentTheme.toString())
        syncEmacsTheme()
        syncKittyTheme()
        syncRofiTheme()
    }

    Process {
        id: switchEmacsTheme
        onExited: {
            this.running = false
            lastSyncedEmacsThemeName = inFlightEmacsThemeName

            if (requestedEmacsThemeName !== "" && requestedEmacsThemeName !== lastSyncedEmacsThemeName) {
                syncEmacsTheme()
            }
        }
    }

    Process {
        id: switchKittyTheme
        onExited: {
            this.running = false
            lastSyncedKittyThemeFile = inFlightKittyThemeFile

            if (requestedKittyThemeFile !== "" && requestedKittyThemeFile !== lastSyncedKittyThemeFile) {
                syncKittyTheme()
            }
        }
    }

    Process {
        id: switchRofiTheme
        onExited: {
            this.running = false
            lastSyncedRofiTheme = inFlightRofiTheme

            if (requestedRofiTheme !== "" && requestedRofiTheme !== lastSyncedRofiTheme) {
                syncRofiTheme()
            }
        }
    }

}
