import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import "../components"
import "../services"


PanelWindow	{
	id: statusBar

	readonly property QtObject theme: ThemeManager.currentTheme
	readonly property string currentDesktop: (Quickshell.env("XDG_CURRENT_DESKTOP") || "").toLowerCase()
	readonly property bool desktopIsNiri: currentDesktop.indexOf("niri") !== -1
	readonly property bool desktopIsHyprland: currentDesktop.indexOf("hyprland") !== -1
	readonly property bool workspaceRenamePromptOpen: workspaceLoader.item !== null && workspaceLoader.item.renamePromptOpen === true
	readonly property string workspaceComponentSource: {
		if (desktopIsNiri || (Quickshell.env("NIRI_SOCKET") !== "" && !desktopIsHyprland)) {
			return "NiriWSContainer.qml"
		}
		if (desktopIsHyprland || Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") !== "") {
			return "WSContainer.qml"
		}
		return ""
	}
	signal enterIcon(QtObject iconMA, string actionType)
	signal exitIcon(string actionType)
	signal toggleIcon(QtObject iconMA, string actionType)
	// Space between the floating bar and the screen edges; popouts hang this far below it too
	readonly property int gap: 8
	implicitHeight: 50 + gap
	color: "transparent"
	WlrLayershell.keyboardFocus: workspaceRenamePromptOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

	function openWorkspaceRenamePrompt() {
		if (!workspaceLoader.item || typeof workspaceLoader.item.promptFocusedWorkspaceRename !== "function") {
			return false
		}

		return workspaceLoader.item.promptFocusedWorkspaceRename()
	}

	anchors {
		top: true
		left: true
		right: true
	}

	Rectangle {
		id: barBackground
		anchors.fill: parent
		anchors.topMargin: statusBar.gap
		anchors.leftMargin: statusBar.gap
		anchors.rightMargin: statusBar.gap
		radius: height / 2
		color: theme.background
		border.width: 2
		border.color: Qt.rgba(theme.textDisabled.r, theme.textDisabled.g, theme.textDisabled.b, 0.85)
	}

	RowLayout {
		id: barLayout
		anchors.fill: barBackground
		anchors.margins: 5
		spacing: 8

		Loader {
			id: workspaceLoader
			active: statusBar.workspaceComponentSource !== ""
			visible: active
			source: statusBar.workspaceComponentSource
			Layout.alignment: Qt.AlignVCenter
			Layout.preferredWidth: item ? item.implicitWidth : 0
			Layout.preferredHeight: item ? item.implicitHeight : 0
		}

		Item {
			Layout.fillWidth: true
			Layout.fillHeight: true
		}

		Row {
			id: statusItems
			Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
			height: parent.height
			spacing: 8

			KeyLocks {
				anchors.verticalCenter: parent.verticalCenter
			}

			SystemTrayPanel {
				parentWindow: statusBar
				anchors.verticalCenter: parent.verticalCenter
			}

			Item {
				width: 100
				height: parent.height

				WeatherWidget {
					id: weatherWidget
					anchors.centerIn: parent
				}
			}

			Item {
				width: 76
				height: parent.height

				DockerWidget {
					id: dockerWidget
					anchors.centerIn: parent
				}
			}

			Item {
				width: 100
				height: parent.height

				Battery {
					id: batteryWidget
					parentWindow: statusBar
					anchors.centerIn: parent
				}
			}

			Item {
				width: 146
				height: parent.height

				NetworkWidget {
					id: networkWidget
					anchors.centerIn: parent
				}
			}

			Item {
				width: 116
				height: parent.height

				SystemMonitorWidget {
					id: systemMonitorWidget
					anchors.centerIn: parent
				}
			}

			Item {
				width: 118
				height: parent.height

				AudioWidget {
					id: audioWidget
					anchors.centerIn: parent
				}
			}

			NotificationBell {
				anchors.verticalCenter: parent.verticalCenter
			}

			IconButton {
				id: powerBtn
				width: 40
				height: 40
				anchors.verticalCenter: parent.verticalCenter
				actionType: "power"
				icon: "⏻"
				fontSize: 27
				iconColor: theme.negative
				onClicked: {
					statusBar.toggleIcon(powerBtn.mouseArea, powerBtn.actionType)
				}
			}
		}
	}

	Clock {
		id: clockWidget
		anchors.centerIn: barBackground
		z: 2
	}

	Component.onCompleted: {
		weatherWidget.clicked.connect(toggleIcon)
		dockerWidget.clicked.connect(toggleIcon)
		batteryWidget.clicked.connect(toggleIcon)
		networkWidget.toggleIcon.connect(toggleIcon)
		clockWidget.clicked.connect(toggleIcon)
		networkWidget.enterIcon.connect(enterIcon)
		networkWidget.exitIcon.connect(exitIcon)
		systemMonitorWidget.enterIcon.connect(enterIcon)
		systemMonitorWidget.exitIcon.connect(exitIcon)
		audioWidget.toggleIcon.connect(toggleIcon)
	}
}
