import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import "../modules/Theme"
import "../services"

WrapperRectangle {
	id: barCont

	readonly property QtObject theme: ThemeManager.currentTheme || Theme
	readonly property bool isNiri: Quickshell.env("NIRI_SOCKET") !== ""
		|| (Quickshell.env("XDG_CURRENT_DESKTOP") || "").toLowerCase().indexOf("niri") !== -1
	readonly property bool renamePromptOpen: false
	property var workspaces: []
	property string currentOutput: ""
	readonly property var outputWorkspaces: {
		const focused = workspaces.find(ws => ws.is_focused) || workspaces.find(ws => ws.is_active)
		const output = focused && focused.output ? focused.output : currentOutput
		const filtered = output ? workspaces.filter(ws => ws.output === output) : workspaces
		return filtered.slice().sort((a, b) => a.idx - b.idx)
	}

	radius: theme.wsContainer.radius
	border.width: theme.wsContainer.borderWidth
	border.color: theme.border
	color: theme.surface
	implicitWidth: wsRow.implicitWidth + 12
	implicitHeight: 40
	visible: isNiri && outputWorkspaces.length > 0

	function refreshWorkspaces() {
		if (!isNiri || fetchWorkspaces.running) {
			return
		}
		fetchWorkspaces.running = true
	}

	function setWorkspaces(nextWorkspaces) {
		workspaces = nextWorkspaces
		const focused = workspaces.find(ws => ws.is_focused) || workspaces.find(ws => ws.is_active)
		currentOutput = focused && focused.output ? focused.output : currentOutput
	}

	function workspaceIndex(workspace) {
		return workspace.idx !== undefined ? String(workspace.idx) : String(workspace.id)
	}

	function workspaceName(workspace) {
		return workspace.name && workspace.name !== "" ? workspace.name : ""
	}

	function focusWorkspace(workspace) {
		if (!workspace || focusWorkspaceProcess.running) {
			return
		}
		const reference = workspace.name && workspace.name !== "" ? workspace.name : String(workspace.idx)
		focusWorkspaceProcess.command = ["niri", "msg", "action", "focus-workspace", reference]
		focusWorkspaceProcess.running = true
	}

	Process {
		id: fetchWorkspaces
		command: ["niri", "msg", "-j", "workspaces"]
		stdout: StdioCollector {
			onStreamFinished: {
				try {
					const parsed = JSON.parse(this.text)
					barCont.setWorkspaces(Array.isArray(parsed) ? parsed : [])
				} catch (e) {
					console.warn("[NiriWSContainer] Failed to parse workspaces:", e)
					barCont.setWorkspaces([])
				}
			}
		}
		onExited: {
			this.running = false
		}
	}

	Process {
		id: focusWorkspaceProcess
		onExited: {
			this.running = false
			barCont.refreshWorkspaces()
		}
	}

	Timer {
		interval: 1000
		running: barCont.isNiri
		repeat: true
		triggeredOnStart: true
		onTriggered: barCont.refreshWorkspaces()
	}

	Row {
		id: wsRow
		spacing: 5
		anchors.fill: parent
		anchors.margins: 5

		Repeater {
			model: barCont.outputWorkspaces

			Rectangle {
				id: workspaceButton
				required property var modelData
				readonly property string index: barCont.workspaceIndex(modelData)
				readonly property string name: barCont.workspaceName(modelData)
				readonly property bool hasName: name !== ""
				readonly property bool active: modelData.is_focused || modelData.is_active
				readonly property bool hovered: workspaceMouseArea.containsMouse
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

				Row {
					id: contentRow
					height: 20
					spacing: workspaceButton.hasName ? 7 : 0
					anchors.left: parent.left
					anchors.leftMargin: workspaceButton.horizontalPadding
					anchors.verticalCenter: parent.verticalCenter

					Rectangle {
						id: indexBadge
						width: Math.max(18, indexText.implicitWidth + 8)
						height: 20
						radius: height / 2
						color: workspaceButton.active ? barCont.theme.primary : "transparent"
						border.width: workspaceButton.active ? 0 : 1
						border.color: workspaceButton.hovered ? barCont.theme.primary : barCont.theme.border

						Text {
							id: indexText
							anchors.centerIn: parent
							text: workspaceButton.index
							font.pixelSize: 12
							font.family: "IBM Plex Mono"
							font.weight: 700
							color: workspaceButton.active ? barCont.theme.background : barCont.theme.primary
						}
					}

					Text {
						visible: workspaceButton.hasName
						height: parent.height
						text: workspaceButton.name
						font.pixelSize: 12
						font.family: barCont.theme.fontFamily
						font.weight: workspaceButton.active ? 700 : 500
						color: workspaceButton.active || workspaceButton.hovered ? barCont.theme.foreground : barCont.theme.textDisabled
						verticalAlignment: Text.AlignVCenter
					}
				}

				MouseArea {
					id: workspaceMouseArea
					anchors.fill: parent
					cursorShape: Qt.PointingHandCursor
					hoverEnabled: true
					onClicked: barCont.focusWorkspace(modelData)
				}

				Behavior on width {
					NumberAnimation {
						duration: 120
						easing.type: Easing.OutCubic
					}
				}
			}
		}
	}
}
