pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Lists images under the wallpaper folder (wm-config.json "wallpaper.directory", searched recursively)
// and sets them through hyprpaper, saving the choice to hyprpaper.conf so it survives a restart.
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

	function apply(path) {
		current = path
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
