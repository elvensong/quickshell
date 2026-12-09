import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Widgets
import QtQml
import QtQuick
import "../components"
import "../services"

// Virtual desktops (hyprland-virtual-desktops plugin): one button per vdesk that
// has windows or is focused, labelled with its number and name.
// Names come from ~/.config/hypr/vdesk-names; the rename prompt rewrites that file.
WrapperRectangle {
	id: barCont
	readonly property QtObject theme: ThemeManager.currentTheme
	readonly property bool renamePromptOpen: workspaceRenamePrompt.open
	property var vdesks: []
	property bool vdeskRefreshQueued: false
	readonly property var focusedVdesk: vdesks.find(d => d.focused)
	readonly property var shownVdesks: vdesks.filter(d => d.focused || d.populated).sort((a, b) => a.id - b.id)

	radius: theme.wsContainer.radius
	border.width: theme.wsContainer.borderWidth
	border.color: theme.border
	color: theme.surface
	implicitWidth: wsRow.implicitWidth + 12
	implicitHeight: 40

	function promptRename(desk) {
		if (!desk) {
			return false
		}
		workspaceRenamePrompt.openFor(desk)
		return true
	}

	// Called by StatusBar for the SUPER+SHIFT+N IPC handler
	function promptFocusedWorkspaceRename() {
		return promptRename(focusedVdesk)
	}

	function refreshVdesks() {
		if (vdeskState.running) {
			vdeskRefreshQueued = true
			return
		}
		vdeskState.running = true
	}

	function vdeskName(desk) {
		return desk.name && desk.name !== String(desk.id) ? desk.name : ""
	}

	function activateVdesk(desk) {
		Quickshell.execDetached(["hyprctl", "dispatch", "function() hl.plugin.virtual_desktops.vdesk('" + desk.id + "') end"])
	}

	Process {
		id: vdeskState
		command: ["hyprctl", "-j", "printstate"]
		stdout: StdioCollector {
			onStreamFinished: {
				try {
					const parsed = JSON.parse(this.text)
					barCont.vdesks = Array.isArray(parsed) ? parsed : []
				} catch (e) {
					console.warn("[WSContainer] Failed to parse vdesk state:", e)
				}
			}
		}
		onExited: {
			if (barCont.vdeskRefreshQueued) {
				barCont.vdeskRefreshQueued = false
				barCont.refreshVdesks()
			}
		}
	}

	Connections {
		target: Hyprland
		function onRawEvent(event) {
			// skip the chatty focus/title events; everything else can change vdesk state
			if (!["activewindow", "activewindowv2", "windowtitle", "windowtitlev2"].includes(event.name)) {
				barCont.refreshVdesks()
			}
		}
	}

	Component.onCompleted: refreshVdesks()

	Row {
		id: wsRow
		spacing: 5
		anchors.fill: parent
		anchors.margins: 5

		Repeater {
			model: barCont.shownVdesks

			Rectangle {
				id: deskButton
				required property var modelData
				readonly property string name: barCont.vdeskName(modelData)
				readonly property bool hasName: name !== ""
				readonly property bool active: modelData.focused
				readonly property bool hovered: deskMouseArea.containsMouse
				readonly property int horizontalPadding: 8

				implicitWidth: Math.max(30, contentRow.implicitWidth + horizontalPadding * 2)
				width: implicitWidth
				height: 30
				radius: height / 2
				color: active ? barCont.theme.selected : hovered ? barCont.theme.hover : "transparent"
				border.width: active || hovered ? 1 : 0
				border.color: active ? barCont.theme.primary : barCont.theme.border
				clip: true

				Behavior on color {
					ColorAnimation {
						duration: 120
					}
				}

				Behavior on border.color {
					ColorAnimation {
						duration: 120
					}
				}

				Behavior on width {
					NumberAnimation {
						duration: 120
						easing.type: Easing.OutCubic
					}
				}

				Row {
					id: contentRow
					height: 20
					spacing: deskButton.hasName ? 7 : 0
					anchors.left: parent.left
					anchors.leftMargin: deskButton.horizontalPadding
					anchors.verticalCenter: parent.verticalCenter

					Rectangle {
						width: Math.max(18, indexText.implicitWidth + 8)
						height: 20
						radius: height / 2
						color: deskButton.active ? barCont.theme.primary : "transparent"
						border.width: deskButton.active ? 0 : 1
						border.color: deskButton.hovered ? barCont.theme.primary : barCont.theme.border

						Text {
							id: indexText
							anchors.centerIn: parent
							text: String(deskButton.modelData.id)
							font.pixelSize: 12
							font.family: barCont.theme.monoFont
							font.weight: 700
							color: deskButton.active ? barCont.theme.background : barCont.theme.primary
						}
					}

					Text {
						visible: deskButton.hasName
						height: parent.height
						text: deskButton.name
						font.pixelSize: 12
						font.family: barCont.theme.fontFamily
						font.weight: deskButton.active ? 700 : 500
						color: deskButton.active || deskButton.hovered ? barCont.theme.foreground : barCont.theme.textDisabled
						verticalAlignment: Text.AlignVCenter
					}
				}

				MouseArea {
					id: deskMouseArea
					anchors.fill: parent
					acceptedButtons: Qt.LeftButton | Qt.RightButton
					cursorShape: Qt.PointingHandCursor
					hoverEnabled: true

					// left: switch to the vdesk, right: rename it
					onClicked: function(mouse) {
						if (mouse.button === Qt.RightButton) {
							barCont.promptRename(deskButton.modelData)
						} else {
							barCont.activateVdesk(deskButton.modelData)
						}
					}
				}
			}
		}

		Rectangle {
			visible: barCont.focusedVdesk !== undefined
			width: visible ? 1 : 0
			height: 20
			anchors.verticalCenter: parent.verticalCenter
			color: barCont.theme.border
		}

		IconButton {
			visible: !workspaceRenamePrompt.open && barCont.focusedVdesk !== undefined
			width: visible ? 30 : 0
			height: 30
			radius: 15
			icon: "󰏫"
			fontSize: 18
			iconColor: barCont.theme.textDisabled
			hoverColor: barCont.theme.primary
			onClicked: barCont.promptFocusedWorkspaceRename()
		}

		WorkspaceRenamePrompt {
			id: workspaceRenamePrompt
			anchors.verticalCenter: parent.verticalCenter
			onRenamed: barCont.refreshVdesks()
		}
	}
}
