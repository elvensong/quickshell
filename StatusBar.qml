import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.SystemTray

import "modules/IconButton"
import "modules/SideBar"
import "modules/Theme"
import "themes"
import "widgets/NetworkWidget"
import "widgets/SystemMonitorWidget"
import "widgets/AudioWidget"
import "widgets/WeatherWidget"
import "process/LoadConfig"

PanelWindow	{
	id: statusBar

	readonly property QtObject theme: ThemeManager.currentTheme || Theme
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
	property var wifiInfo: null
	property alias weatherDetails: weatherWidget.detailsText
	property alias weatherLocation: weatherWidget.resolvedLocation
	property alias weatherTemperature: weatherWidget.temperature
	property alias weatherFeelsLike: weatherWidget.apparentTemperature
	property alias weatherHumidity: weatherWidget.humidity
	property alias weatherRain: weatherWidget.rain
	property alias weatherIsRaining: weatherWidget.isRaining
	property alias weatherPrecipitation: weatherWidget.precipitation
	property alias weatherCloudCover: weatherWidget.cloudCover
	property alias weatherWindSpeed: weatherWidget.windSpeed
	property alias weatherCondition: weatherWidget.weatherCondition
	property alias weatherConditionType: weatherWidget.weatherConditionType
	property alias weatherConditionIcon: weatherWidget.weatherConditionIcon
	property alias weatherUpdatedAt: weatherWidget.updatedAt
	signal enterIcon(QtObject iconMA, string actionType)
	signal exitIcon(string actionType)
	signal toggleIcon(QtObject iconMA, string actionType)
	implicitHeight: 50
	color: theme.background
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

	RowLayout {
		id: barLayout
		anchors.fill: parent
		anchors.leftMargin: 6
		anchors.rightMargin: 6
		anchors.topMargin: 5
		anchors.bottomMargin: 5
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
					wifiInfo: statusBar.wifiInfo
				}
			}

			Item {
				width: 70
				height: parent.height

				StatusPanel {
					parentWindow: statusBar
					anchors.centerIn: parent
				}
			}

			Item {
				width: 108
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
		anchors.horizontalCenter: parent.horizontalCenter
		anchors.verticalCenter: parent.verticalCenter
		z: 2
	}

	Component.onCompleted: {
		weatherWidget.clicked.connect(toggleIcon)
		networkWidget.toggleIcon.connect(toggleIcon)
		clockWidget.clicked.connect(toggleIcon)
		networkWidget.enterIcon.connect(enterIcon)
		networkWidget.exitIcon.connect(exitIcon)
		systemMonitorWidget.enterIcon.connect(enterIcon)
		systemMonitorWidget.exitIcon.connect(exitIcon)
		audioWidget.toggleIcon.connect(toggleIcon)
	}
}
