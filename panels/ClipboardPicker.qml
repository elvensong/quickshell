import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../services"

// Clipboard history (cliphist) picker: type to filter, ↑/↓, Enter copies, Shift+Del deletes, Esc closes.
// History is recorded by the `wl-paste --watch cliphist store` autostarts in hyprland.lua.
PanelWindow {
	id: picker

	readonly property QtObject theme: ThemeManager.currentTheme
	property bool open: false
	// [{ line, text, image }] — `line` is cliphist's "id<TAB>preview", which decode/delete read on stdin
	property var entries: []
	property string error: ""
	property int current: 0
	readonly property var filtered: {
		const q = search.text.toLowerCase()
		return q === "" ? entries : entries.filter(e => e.text.toLowerCase().indexOf(q) !== -1)
	}
	property real reveal: open ? 1 : 0

	function toggle() {
		open = !open
		if (open) {
			search.text = ""
			current = 0
			listProc.running = true
		}
	}

	function choose(entry) {
		if (!entry) return
		Quickshell.execDetached(["sh", "-c", 'printf "%s\\n" "$1" | cliphist decode | wl-copy', "sh", entry.line])
		open = false
	}

	function remove(entry) {
		if (!entry) return
		Quickshell.execDetached(["sh", "-c", 'printf "%s\\n" "$1" | cliphist delete', "sh", entry.line])
		entries = entries.filter(e => e !== entry)
	}

	visible: reveal > 0
	onVisibleChanged: if (visible) search.forceActiveFocus()
	color: "transparent"
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
	exclusionMode: ExclusionMode.Ignore

	Behavior on reveal {
		NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
	}

	anchors {
		top: true
		bottom: true
		left: true
		right: true
	}

	Process {
		id: listProc
		command: ["cliphist", "list"]
		onExited: code => picker.error = code === 0 ? "" : "cliphist isn't installed or failed (sudo pacman -S cliphist)"
		stdout: StdioCollector {
			onStreamFinished: {
				picker.entries = this.text.split("\n").filter(l => l !== "").map(line => {
					const preview = line.slice(line.indexOf("\t") + 1)
					return { line: line, text: preview, image: preview.startsWith("[[ binary data") }
				})
			}
		}
	}

	Process {
		id: wipeProc
		command: ["cliphist", "wipe"]
		onExited: picker.entries = []
	}

	Rectangle {
		anchors.fill: parent
		color: theme.shadow
		opacity: 0.3 * picker.reveal

		MouseArea {
			anchors.fill: parent
			onClicked: picker.open = false
		}
	}

	Rectangle {
		id: card
		width: Math.min(680, parent.width - 32)
		height: Math.min(560, parent.height - 64)
		anchors.horizontalCenter: parent.horizontalCenter
		y: parent.height * 0.16 + 20 * (1 - picker.reveal)
		opacity: picker.reveal
		radius: 18
		color: theme.surface
		border.width: 1
		border.color: theme.border

		// Swallow clicks so they don't reach the backdrop
		MouseArea {
			anchors.fill: parent
		}

		Rectangle {
			id: searchBox
			x: 14
			y: 14
			width: parent.width - 28
			height: 46
			radius: 12
			color: theme.background
			border.width: 1
			border.color: search.activeFocus ? theme.accent : theme.border

			Text {
				id: searchIcon
				x: 14
				anchors.verticalCenter: parent.verticalCenter
				text: ""
				font.pixelSize: 16
				font.family: theme.iconFont
				color: theme.textDisabled
			}

			TextField {
				id: search
				anchors.left: searchIcon.right
				anchors.leftMargin: 10
				anchors.right: countLabel.left
				anchors.rightMargin: 10
				anchors.verticalCenter: parent.verticalCenter
				placeholderText: "Search clipboard history"
				placeholderTextColor: theme.textDisabled
				color: theme.foreground
				font.pixelSize: 15
				font.family: theme.fontFamily
				background: null
				onTextChanged: picker.current = 0

				Keys.onEscapePressed: picker.open = false
				Keys.onUpPressed: picker.current = Math.max(0, picker.current - 1)
				Keys.onDownPressed: picker.current = Math.min(picker.filtered.length - 1, picker.current + 1)
				Keys.onReturnPressed: picker.choose(picker.filtered[picker.current])
				Keys.onEnterPressed: picker.choose(picker.filtered[picker.current])
				Keys.onDeletePressed: event => {
					if (event.modifiers & Qt.ShiftModifier) picker.remove(picker.filtered[picker.current])
					else event.accepted = false
				}
			}

			Text {
				id: countLabel
				anchors.right: clearButton.left
				anchors.rightMargin: 12
				anchors.verticalCenter: parent.verticalCenter
				text: picker.filtered.length + " / " + picker.entries.length
				font.pixelSize: 11
				font.family: theme.monoFont
				color: theme.textDisabled
			}

			Text {
				id: clearButton
				anchors.right: parent.right
				anchors.rightMargin: 14
				anchors.verticalCenter: parent.verticalCenter
				text: "󰆴"
				font.pixelSize: 16
				font.family: theme.iconFont
				color: clearMouse.containsMouse ? theme.negative : theme.textDisabled

				MouseArea {
					id: clearMouse
					anchors.fill: parent
					anchors.margins: -6
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: wipeProc.running = true
				}

				ToolTip.visible: clearMouse.containsMouse
				ToolTip.text: "Clear history"
			}
		}

		ListView {
			id: list
			x: 14
			y: searchBox.y + searchBox.height + 10
			width: parent.width - 28
			height: parent.height - y - 38
			clip: true
			spacing: 4
			model: picker.filtered
			currentIndex: picker.current
			highlightMoveDuration: 0
			boundsBehavior: Flickable.StopAtBounds

			delegate: Rectangle {
				id: row
				required property var modelData
				required property int index
				readonly property bool selected: index === picker.current

				width: list.width
				height: 40
				radius: 10
				color: selected ? theme.selected : rowMouse.containsMouse ? theme.hover : "transparent"
				border.width: selected ? 1 : 0
				border.color: theme.accent

				Text {
					id: rowIcon
					x: 12
					anchors.verticalCenter: parent.verticalCenter
					text: row.modelData.image ? "" : ""
					font.pixelSize: 14
					font.family: theme.iconFont
					color: row.selected ? theme.accent : theme.textDisabled
				}

				Text {
					anchors.left: rowIcon.right
					anchors.leftMargin: 12
					anchors.right: parent.right
					anchors.rightMargin: 12
					anchors.verticalCenter: parent.verticalCenter
					text: row.modelData.image
						? "Image · " + row.modelData.text.replace(/^\[\[ binary data /, "").replace(/ \]\]$/, "")
						: row.modelData.text.replace(/\s+/g, " ").trim()
					textFormat: Text.PlainText
					font.pixelSize: 13
					font.family: row.modelData.image ? theme.fontFamily : theme.monoFont
					color: theme.foreground
					elide: Text.ElideRight
				}

				MouseArea {
					id: rowMouse
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: picker.choose(row.modelData)
				}
			}
		}

		Text {
			anchors.centerIn: list
			visible: picker.filtered.length === 0
			text: picker.error !== "" ? picker.error : picker.entries.length === 0 ? "Clipboard history is empty" : "No matches"
			font.pixelSize: 13
			font.family: theme.fontFamily
			color: picker.error !== "" ? theme.warning : theme.textDisabled
		}

		Text {
			anchors.bottom: parent.bottom
			anchors.bottomMargin: 12
			anchors.horizontalCenter: parent.horizontalCenter
			text: "↑↓ select   ⏎ copy   ⇧Del delete   Esc close"
			font.pixelSize: 11
			font.family: theme.fontFamily
			color: theme.textDisabled
		}
	}
}
