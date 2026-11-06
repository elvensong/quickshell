import QtQuick
import "../components"
import "../services"

Popout {
	edge: "top"

	contents: Item {
		implicitWidth: 320
		implicitHeight: column.implicitHeight

		Column {
			id: column
			width: parent.width
			spacing: 12

			PopoutHeader {
				icon: Weather.weatherConditionIcon
				title: Weather.resolvedLocation
				subtitle: Weather.weatherCondition
			}

			Row {
				width: parent.width
				spacing: 10

				Text {
					id: temperatureText
					text: Weather.temperature
					font.pixelSize: 42
					font.family: theme.monoFont
					font.weight: 600
					color: theme.foreground
				}

				Column {
					width: parent.width - temperatureText.implicitWidth - 10
					anchors.verticalCenter: parent.verticalCenter
					spacing: 4

					Text {
						width: parent.width
						text: "Apparent " + Weather.apparentTemperature
						font.pixelSize: 14
						font.family: theme.monoFont
						color: theme.foreground
						elide: Text.ElideRight
					}

					Text {
						width: parent.width
						text: Weather.weatherConditionType
						font.pixelSize: 13
						font.family: theme.fontFamily
						font.weight: 600
						color: theme.accent
						elide: Text.ElideRight
					}
				}
			}

			Grid {
				width: parent.width
				columns: 2
				columnSpacing: 8
				rowSpacing: 8

				StatTile { width: (parent.width - 8) / 2; icon: ""; label: "Humidity"; value: Weather.humidity }
				StatTile {
					width: (parent.width - 8) / 2
					icon: Weather.isRaining === "Yes" ? "󰖖" : "󰖕"
					iconColor: Weather.isRaining === "Yes" ? theme.primary : theme.accent
					label: "Rain"
					value: Weather.rain
				}
				StatTile { width: (parent.width - 8) / 2; icon: ""; label: "Clouds"; value: Weather.cloudCover }
				StatTile { width: (parent.width - 8) / 2; icon: "󰖝"; label: "Wind"; value: Weather.windSpeed }
			}

			InfoStrip {
				text: "Updated " + Weather.updatedAt
			}
		}
	}
}
