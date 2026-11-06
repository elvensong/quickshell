pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Lists images under the wallpaper folder (wm-config.json "wallpaper.directory", searched recursively)
// and sets them through hyprpaper, saving the choice to hyprpaper.conf so it survives a restart.
// Each theme variant remembers its pick in "wallpaper.perTheme" (keyed by ThemeManager.currentThemeKey).
Singleton {
	id: root

	readonly property string home: Quickshell.env("HOME")
	readonly property string confPath: home + "/.config/hypr/hyprpaper.conf"
	readonly property string directory: {
		const configured = LoadConfig.config.wallpaper && LoadConfig.config.wallpaper.directory
		return expandHome(configured || "~/Pictures/Wallpapers")
	}
	property var files: []
	property string current: ""
	property bool scanning: scan.running

	function expandHome(path) {
		return path.startsWith("~/") ? home + path.slice(1) : path
	}

	function refresh() {
		scan.running = false
		scan.running = true
	}

	function rememberedFor(key) {
		const perTheme = LoadConfig.config.wallpaper && LoadConfig.config.wallpaper.perTheme
		return expandHome((perTheme && perTheme[key]) || "")
	}

	function applyForTheme() {
		const path = rememberedFor(ThemeManager.currentThemeKey)
		if (LoadConfig.loaded && path !== "" && path !== current) apply(path, false)
	}

	function apply(path, remember = true) {
		current = path
		if (remember && LoadConfig.loaded) {
			const config = LoadConfig.config
			config.wallpaper = config.wallpaper || {}
			config.wallpaper.perTheme = config.wallpaper.perTheme || {}
			config.wallpaper.perTheme[ThemeManager.currentThemeKey] = path
			LoadConfig.save()
		}
		setWallpaper.command = [
			"sh", "-c",
			// Persist first (keeps the monitor field), then switch live; restart hyprpaper if IPC is unavailable (e.g. niri).
			"p=$(printf '%s' \"$1\" | sed 's/[\\\\&|]/\\\\&/g'); " +
			"sed -i -E \"s|^(preload[[:space:]]*=[[:space:]]*).*|\\\\1$p|; s|^(wallpaper[[:space:]]*=[[:space:]]*[^,]*,).*|\\\\1$p|\" \"$2\"; " +
			"hyprctl hyprpaper wallpaper \",$1\" >/dev/null 2>&1 || { pkill -x hyprpaper; setsid -f hyprpaper >/dev/null 2>&1; }",
			"sh", path, confPath
		]
		setWallpaper.running = true
	}

	onDirectoryChanged: refresh()

	Connections {
		target: ThemeManager
		// callLater: applyThemeEntry sets several properties; act once the theme is final and config is loaded
		function onCurrentThemeKeyChanged() { Qt.callLater(root.applyForTheme) }
	}

	Component.onCompleted: readCurrent.running = true

	Process {
		id: scan
		command: ["find", "-L", root.directory, "-type", "f", "(",
			"-iname", "*.jpg", "-o", "-iname", "*.jpeg", "-o", "-iname", "*.png", "-o", "-iname", "*.webp", ")"]
		stdout: StdioCollector {
			onStreamFinished: root.files = this.text.split("\n").filter(line => line !== "").sort()
		}
	}

	Process {
		id: readCurrent
		command: ["sed", "-n", "-E", "s/^wallpaper[[:space:]]*=[[:space:]]*[^,]*,[[:space:]]*//p", root.confPath]
		stdout: StdioCollector {
			onStreamFinished: root.current = root.expandHome(this.text.split("\n")[0].trim())
		}
	}

	Process {
		id: setWallpaper
	}
}
