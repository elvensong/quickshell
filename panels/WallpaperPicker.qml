import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "../components"
import "../services"

// Full-screen overlay with a thumbnail grid of every image under Wallpaper.directory.
PanelWindow {
	id: picker

	readonly property QtObject theme: ThemeManager.currentTheme
	property bool shown: false

	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
	exclusiveZone: 0
	color: "transparent"
	visible: shown

	onShownChanged: if (shown) Wallpaper.refresh()

	anchors {
		top: true
		left: true
		right: true
		bottom: true
	}

	Item {
		anchors.fill: parent
		focus: picker.shown
		Keys.onEscapePressed: picker.shown = false

		Rectangle {
			anchors.fill: parent
			color: theme.shadow
			opacity: 0.34
		}

		MouseArea {
			anchors.fill: parent
			onClicked: picker.shown = false
		}

		Rectangle {
			id: card
			width: Math.min(parent.width * 0.7, 1100)
			height: Math.min(parent.height * 0.75, 760)
			anchors.centerIn: parent
			radius: 24
			color: theme.background
			border.color: theme.border
			border.width: 1

			// Swallow clicks so they don't reach the backdrop
			MouseArea {
				anchors.fill: parent
			}

			PopoutHeader {
				id: header
				x: 20
				y: 20
				width: parent.width - 40
				icon: "󰸉"
				title: "Wallpaper"
				subtitle: Wallpaper.files.length + " images · " + Wallpaper.directory
					+ " · saved for " + ThemeManager.currentThemeFamily + " " + ThemeManager.currentThemeMode
			}

			GridView {
				id: grid
				readonly property int columns: Math.max(1, Math.floor(width / 240))

				anchors.top: header.bottom
				anchors.left: parent.left
				anchors.right: parent.right
				anchors.bottom: parent.bottom
				anchors.margins: 14
				anchors.topMargin: 16
				clip: true
				cellWidth: width / columns
				cellHeight: cellWidth * 0.62 + 26
				model: Wallpaper.files
				boundsBehavior: Flickable.StopAtBounds
				ScrollBar.vertical: ScrollBar {}

				delegate: Item {
					id: tile
					required property string modelData
					readonly property bool isCurrent: modelData === Wallpaper.current
					readonly property string relativePath: modelData.startsWith(Wallpaper.directory + "/")
						? modelData.slice(Wallpaper.directory.length + 1)
						: modelData

					width: grid.cellWidth
					height: grid.cellHeight

					ClippingRectangle {
						id: thumb
						x: 6
						y: 6
						width: parent.width - 12
						height: parent.height - 32
						radius: 12
						color: theme.surface
						border.width: tile.isCurrent ? 3 : 1
						border.color: tile.isCurrent ? theme.accent : tileMouse.containsMouse ? theme.primary : theme.border

						Image {
							id: thumbImage
							anchors.fill: parent
							source: "file://" + tile.modelData.split("/").map(encodeURIComponent).join("/")
							sourceSize.width: 400
							sourceSize.height: 250
							fillMode: Image.PreserveAspectCrop
							asynchronous: true
							opacity: status === Image.Ready ? 1 : 0

							Behavior on opacity {
								NumberAnimation {
									duration: 150
								}
							}
						}

						// Qt can't decode some formats hyprpaper can (e.g. webp without qt6-imageformats)
						Text {
							anchors.centerIn: parent
							visible: thumbImage.status === Image.Error
							text: "󰋩"
							font.pixelSize: 30
							font.family: theme.iconFont
							color: theme.textDisabled
						}

						Rectangle {
							visible: tile.isCurrent
							anchors.top: parent.top
							anchors.right: parent.right
							anchors.margins: 8
							width: 26
							height: 26
							radius: 13
							color: theme.accent

							Text {
								anchors.centerIn: parent
								text: "󰄬"
								font.pixelSize: 15
								font.family: theme.iconFont
								color: theme.background
							}
						}
					}

					Text {
						anchors.top: thumb.bottom
						anchors.topMargin: 5
						anchors.horizontalCenter: thumb.horizontalCenter
						width: thumb.width
						horizontalAlignment: Text.AlignHCenter
						text: tile.relativePath
						font.pixelSize: 11
						font.family: theme.fontFamily
						font.weight: tile.isCurrent ? 700 : 500
						color: tile.isCurrent ? theme.accent : theme.textDisabled
						elide: Text.ElideMiddle
					}

					MouseArea {
						id: tileMouse
						anchors.fill: parent
						hoverEnabled: true
						cursorShape: Qt.PointingHandCursor
						onClicked: Wallpaper.apply(tile.modelData)
					}
				}
			}

			Text {
				anchors.centerIn: grid
				visible: Wallpaper.files.length === 0
				text: Wallpaper.scanning ? "Scanning…" : "No images found in " + Wallpaper.directory
				font.pixelSize: 14
				font.family: theme.fontFamily
				color: theme.textDisabled
			}
		}
	}
}
