import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import QtQuick.Layouts
import QtQml
import QtQuick
import "modules/Theme"
import "themes"
import "modules/IconButton"
import "widgets/WorkspaceRenamePrompt"

WrapperRectangle {
	id: barCont
	readonly property QtObject theme: ThemeManager.currentTheme || Theme
	readonly property int activeWorkspaceId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : -1
	readonly property bool renamePromptOpen: workspaceRenamePrompt.open
	radius: theme.wsContainer.radius

	border.width: theme.wsContainer.borderWidth
	border.color: theme.border
	color: theme.surface
	implicitWidth: wsRow.implicitWidth + 12
	implicitHeight: 40

	function promptRename(workspace) {
		if (!workspace) {
			return false
		}

		workspaceRenamePrompt.openFor(workspace)
		return true
	}

	function promptFocusedWorkspaceRename() {
		return promptRename(Hyprland.focusedWorkspace)
	}

	function isSpecialWorkspace(workspace) {
		return workspace && workspace.name && workspace.name.match(/^special:[^\s]+$/)
	}

	function workspaceIndex(workspace) {
		return workspace && workspace.id !== undefined ? String(workspace.id) : ""
	}

	function workspaceName(workspace) {
		if (!workspace || !workspace.name) {
			return ""
		}

		const index = workspaceIndex(workspace)
		const name = String(workspace.name).trim()

		if (name === "" || name === index || name.match(/^special:[^\s]+$/)) {
			return ""
		}

		const prefixes = [index + " - ", index + ": ", index + ":", index + " "]
		for (const prefix of prefixes) {
			if (name.indexOf(prefix) === 0) {
				return name.slice(prefix.length).trim()
			}
		}

		return name
	}

	function monitorName(monitor) {
		return monitor && monitor.name ? String(monitor.name) : ""
	}

	function isSecondaryMonitorWorkspace(workspace) {
		const workspaceMonitor = workspace ? monitorName(workspace.monitor) : ""
		const focusedMonitor = monitorName(Hyprland.focusedMonitor)

		return workspaceMonitor !== "" && focusedMonitor !== "" && workspaceMonitor !== focusedMonitor
	}

	function monitorAccentColor(secondaryMonitor) {
		return secondaryMonitor ? theme.warning : theme.primary
	}

	function monitorSurfaceColor(secondaryMonitor, active, hovered) {
		return active ? theme.selected : hovered ? theme.hover : "transparent"
	}

	Row {
		id: wsRow
		spacing: 5
		anchors.fill: parent
		anchors.margins: 5

		Repeater {
			model: Hyprland.workspaces

			Rectangle {
				id: workspaceButton
				required property var modelData
				readonly property string index: barCont.workspaceIndex(modelData)
				readonly property string name: barCont.workspaceName(modelData)
				readonly property bool hasName: name !== ""
				readonly property bool active: modelData.id === barCont.activeWorkspaceId || modelData.active || modelData.focused
				readonly property bool hovered: workspaceMouseArea.containsMouse
				readonly property bool secondaryMonitor: barCont.isSecondaryMonitorWorkspace(modelData)
				readonly property color monitorAccent: barCont.monitorAccentColor(secondaryMonitor)
				readonly property int horizontalPadding: 8

				visible: !barCont.isSpecialWorkspace(modelData)
				implicitWidth: visible ? Math.max(30, contentRow.implicitWidth + horizontalPadding * 2) : 0
				width: implicitWidth
				height: 30
				radius: height / 2
				color: barCont.monitorSurfaceColor(secondaryMonitor, active, hovered)
				border.width: active || hovered ? 1 : 0
				border.color: active ? monitorAccent : hovered ? barCont.theme.border : barCont.theme.border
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
						color: workspaceButton.active ? workspaceButton.monitorAccent : "transparent"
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
					acceptedButtons: Qt.LeftButton | Qt.RightButton
					cursorShape: Qt.PointingHandCursor
					hoverEnabled: true

					onClicked: function(mouse) {
						if (mouse.button === Qt.RightButton) {
							barCont.promptRename(modelData)
						} else {
							modelData.activate()
						}
					}
				}

				Behavior on width {
					NumberAnimation {
						duration: 120
						easing.type: Easing.OutCubic
					}
				}
			}
		}

		Rectangle {
			visible: Hyprland.focusedWorkspace !== null
			width: visible ? 1 : 0
			height: 20
			anchors.verticalCenter: parent.verticalCenter
			color: theme.border
		}

		IconButton {
			visible: !workspaceRenamePrompt.open && Hyprland.focusedWorkspace !== null
			width: visible ? 30 : 0
			height: 30
			radius: 15
			icon: "󰏫"
			fontSize: 18
			iconColor: theme.textDisabled
			hoverColor: theme.primary
			onClicked: {
				barCont.promptRename(Hyprland.focusedWorkspace)
			}
		}

		WorkspaceRenamePrompt {
			id: workspaceRenamePrompt
			anchors.verticalCenter: parent.verticalCenter
			onRenamed: {
				Hyprland.refreshWorkspaces()
			}
		}
	}
}
