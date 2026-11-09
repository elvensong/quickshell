pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Lists images under the wallpaper folder (wm-config.json "wallpaper.directory", searched recursively)
// and sets them through hyprpaper, saving the choice to hyprpaper.conf so hyprpaper shows it at login.
// Each theme variant remembers its pick in "wallpaper.perTheme" (keyed by ThemeManager.currentThemeKey).
Singleton {
	id: root

	readonly property string home: Quickshell.env("HOME")
	readonly property string confPath: home + "/.config/hypr/hyprpaper.conf"
	// awk program: drop old wallpaper settings (pre-0.8 preload/wallpaper lines and wallpaper {} blocks),
	// keep everything else, append one block for all monitors. hyprpaper >= 0.8 ignores the old line format.
	readonly property string confRewrite: "/^[[:space:]]*wallpaper[[:space:]]*[{]/ { skip = 1; next }\n"
		+ "skip { if ($0 ~ /[}]/) skip = 0; next }\n"
		+ "/^[[:space:]]*(preload|wallpaper)[[:space:]]*=/ { next }\n"
		+ "{ print }\n"
		+ "END { print \"wallpaper {\"; print \"    monitor =\"; print \"    path = \" ENVIRON[\"P\"]; print \"    fit_mode = cover\"; print \"}\" }"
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
		// Persist first, then switch live. hyprpaper may still be starting (login), so retry its IPC briefly;
		// if it never answers, or we're not on Hyprland (e.g. niri), restart it so it reads the new conf.
		Quickshell.execDetached([
			"sh", "-c",
			"tmp=\"$2.$$\"; P=\"$1\" awk \"$3\" \"$2\" > \"$tmp\" && mv \"$tmp\" \"$2\"; " +
			"if [ -n \"$HYPRLAND_INSTANCE_SIGNATURE\" ]; then " +
			"for i in 1 2 3 4 5 6 7 8 9 10; do hyprctl hyprpaper wallpaper \",$1\" >/dev/null 2>&1 && exit 0; sleep 0.5; done; fi; " +
			"pkill -x hyprpaper; setsid -f hyprpaper >/dev/null 2>&1",
			"sh", path, confPath, confRewrite
		])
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
		// "path = ..." inside a wallpaper block, or the pre-0.8 "wallpaper = monitor,path" line
		command: ["sed", "-n", "-E", "s/^[[:space:]]*path[[:space:]]*=[[:space:]]*//p; s/^[[:space:]]*wallpaper[[:space:]]*=[[:space:]]*[^,]*,[[:space:]]*//p", root.confPath]
		stdout: StdioCollector {
			onStreamFinished: root.current = root.expandHome(this.text.split("\n")[0].trim())
		}
	}
}
