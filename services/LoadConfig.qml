pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

//TODO: tidy up this theme file loading, make it load first, add per-computer config like network interfaces, video output ports etc.

Singleton {
    id: configManager
  property alias loadConfig: loadConfig
  property var config: ({})
  property bool loaded: false

  // Never writes before the file was read, so a half-initialised {} can't clobber it
  function save() {
    if (!loaded) return
    configFile.setText(JSON.stringify(config, null, 2) + "\n")
  }

  function saveTheme() {
    if (config.theme === ThemeManager.currentThemeFamily && config.mode === ThemeManager.currentThemeMode) return
    config.theme = ThemeManager.currentThemeFamily
    config.mode = ThemeManager.currentThemeMode
    save()
  }

  FileView {
    id: configFile
    path: "/home/eve/.config/wm-config.json"
  }

  Connections {
    target: ThemeManager
    // callLater: applyThemeEntry sets family then mode, save once both are final
    function onCurrentThemeFamilyChanged() { Qt.callLater(configManager.saveTheme) }
    function onCurrentThemeModeChanged() { Qt.callLater(configManager.saveTheme) }
  }

  Process {
    id: loadConfig
    //command: ["/bin/sh", "-c", "cat", "~/.config/wm-config.json"]
    command: ["cat", "/home/eve/.config/wm-config.json"]
    stdout: StdioCollector {
      onStreamFinished: {
        const output = this.text
        console.log("[ConfigManager] Raw output:", output)

        try {
            const config = JSON.parse(output)
            configManager.config = config
            console.log("Loading theme: " + config.theme + config.mode)

            if (!ThemeManager.loadTheme(config.theme, config.mode)) {
                console.error("[ConfigManager] Theme not found:", config.theme, config.mode)
            }

            configManager.loaded = true
            ThemeManager.emacsThemeSyncEnabled = true
            ThemeManager.kittyThemeSyncEnabled = true
            ThemeManager.rofiThemeSyncEnabled = true
            ThemeManager.paletteSyncEnabled = true
            ThemeManager.syncPalette()
            ThemeManager.syncEmacsTheme()
            ThemeManager.syncKittyTheme()
            ThemeManager.syncRofiTheme()
        } catch (e) {
            console.error("[ConfigManager] Failed to parse JSON:", e)
        }

      }
    }
  }
}
