import Quickshell
import Quickshell.Io
import QtQuick
import "../components"
import "../services"

// Caps Lock / Caps Word pill, hidden while both are off. Hyprland pushes changes (see "Key lock indicator"
// in hyprland.lua): Caps Lock via `qs ipc call keylocks refreshCaps`, Caps Word (ZMK firmware, sends F24
// when toggled) via `qs ipc call keylocks capsWord true|false`.
Item {
	id: root

	readonly property QtObject theme: ThemeManager.currentTheme
	property bool capsLock: false
	property bool capsWord: false

	visible: capsLock || capsWord
	width: visible ? pill.implicitWidth : 0
	height: 40

	IpcHandler {
		target: "keylocks"

		function refreshCaps(): void { capsQuery.running = true }
		function capsWord(on: bool): void { root.capsWord = on }
	}

	Process {
		id: capsQuery
		command: ["hyprctl", "-j", "devices"]
		stdout: StdioCollector {
			onStreamFinished: {
				try {
					root.capsLock = JSON.parse(this.text).keyboards.some(k => k.capsLock)
				} catch (e) {
					console.warn("[KeyLocks] Failed to parse hyprctl devices:", e)
				}
			}
		}
	}

	Component.onCompleted: capsQuery.running = true

	Pill {
		id: pill
		anchors.fill: parent
		implicitWidth: label.implicitWidth + 24
		border.color: theme.warning

		Text {
			id: label
			anchors.centerIn: parent
			text: "󰪛 " + (root.capsLock ? "CAPS" : "Caps Word")
			font.pixelSize: 14
			font.family: theme.iconFont
			font.weight: 700
			color: theme.warning
		}
	}
}
