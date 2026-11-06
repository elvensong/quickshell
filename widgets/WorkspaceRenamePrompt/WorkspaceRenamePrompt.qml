import QtQuick
import QtQuick.Controls
import Quickshell.Io
import "../../modules/IconButton"
import "../../modules/Theme"
import "../../themes"

Rectangle {
	id: root

	readonly property QtObject theme: ThemeManager.currentTheme || Theme
	property bool open: false
	property int workspaceId: -1
	property string workspaceName: ""
	property string pendingName: ""
	property string errorText: ""
	readonly property bool canSubmit: open && !renameProcess.running && nameField.text.trim() !== ""

	signal closed()
	signal renamed(int workspaceId, string name)

	visible: open
	implicitWidth: open ? 270 : 0
	implicitHeight: 30
	radius: 15
	color: theme.background
	border.width: 1
	border.color: errorText !== "" ? theme.negative : theme.border
	clip: true

	function openFor(workspace) {
		if (!workspace || workspace.id < 1) {
			return
		}

		workspaceId = workspace.id
		workspaceName = workspace.name && workspace.name !== "" ? workspace.name : String(workspace.id)
		errorText = ""
		nameField.text = workspaceName
		open = true

		Qt.callLater(function() {
			nameField.forceActiveFocus()
			nameField.selectAll()
		})
	}

	function cancel() {
		open = false
		errorText = ""
		nameField.text = ""
		closed()
	}

	function submit() {
		const nextName = nameField.text.trim()

		if (renameProcess.running) {
			return
		}
		if (workspaceId < 1) {
			errorText = "No workspace"
			return
		}
		if (nextName === "") {
			errorText = "Name required"
			nameField.forceActiveFocus()
			return
		}
		if (nextName.match(/^special:/)) {
			errorText = "Reserved name"
			nameField.forceActiveFocus()
			return
		}
		if (nextName === workspaceName) {
			cancel()
			return
		}

		pendingName = nextName
		renameProcess.command = ["hyprctl", "dispatch", renameDispatcher(workspaceId, pendingName)]
		renameProcess.running = true
	}

	function renameDispatcher(id, name) {
		const escapedName = name.replace(/\\/g, "\\\\").replace(/'/g, "\\'")
		return "hl.dsp.workspace.rename({workspace=" + id + ",name='" + escapedName + "'})"
	}

	Process {
		id: renameProcess

		onExited: function(exitCode) {
			this.running = false

			if (exitCode === 0) {
				const renamedWorkspaceId = root.workspaceId
				const renamedWorkspaceName = root.pendingName
				root.cancel()
				root.renamed(renamedWorkspaceId, renamedWorkspaceName)
				return
			}

			root.errorText = "Rename failed"
			Qt.callLater(function() {
				nameField.forceActiveFocus()
				nameField.selectAll()
			})
		}
	}

	Row {
		id: promptRow
		anchors.fill: parent
		anchors.leftMargin: 7
		anchors.rightMargin: 5
		spacing: 5

		Text {
			anchors.verticalCenter: parent.verticalCenter
			text: "󰏫"
			font.pixelSize: 16
			font.family: "Symbols Nerd Font"
			color: theme.primary
		}

		TextField {
			id: nameField
			anchors.verticalCenter: parent.verticalCenter
			width: 175
			height: 24
			padding: 0
			leftPadding: 8
			rightPadding: 8
			selectByMouse: true
			placeholderText: "Workspace name"
			font.pixelSize: 13
			font.family: theme.fontFamily
			color: theme.foreground
			selectedTextColor: theme.background
			selectionColor: theme.primary
			placeholderTextColor: theme.textDisabled
			enabled: root.open && !renameProcess.running

			onTextEdited: root.errorText = ""

			Keys.onPressed: function(event) {
				if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
					root.submit()
					event.accepted = true
				} else if (event.key === Qt.Key_Escape) {
					root.cancel()
					event.accepted = true
				}
			}

			background: Rectangle {
				radius: 8
				color: theme.surface
				border.width: nameField.activeFocus ? 2 : 1
				border.color: root.errorText !== "" ? theme.negative : (nameField.activeFocus ? theme.primary : theme.border)
			}
		}

		IconButton {
			anchors.verticalCenter: parent.verticalCenter
			width: 24
			height: 24
			radius: 12
			icon: renameProcess.running ? "󰇘" : "󰄬"
			fontSize: 16
			iconColor: root.canSubmit ? theme.positive : theme.textDisabled
			hoverColor: root.canSubmit ? theme.primary : theme.textDisabled
			enabled: root.canSubmit
			opacity: enabled ? 1 : 0.55
			onClicked: root.submit()
		}

		IconButton {
			anchors.verticalCenter: parent.verticalCenter
			width: 24
			height: 24
			radius: 12
			icon: "󰅖"
			fontSize: 16
			iconColor: theme.textDisabled
			hoverColor: theme.negative
			onClicked: root.cancel()
		}
	}
}
