import QtQuick
import Quickshell.Services.UPower
import "../bar"
import "../components"
import "../services"

Popout {
	id: popout
	edge: "top"

	onShowingChanged: if (showing) Power.refresh()

	contents: Item {
		id: content

		readonly property var battery: UPower.displayDevice
		readonly property int percent: Math.round(battery.percentage * 100)
		readonly property bool charging: battery.state === UPowerDeviceState.Charging
		readonly property color levelColor: {
			if (charging) return theme.accent
			if (percent <= 15) return theme.negative
			if (percent <= 30) return theme.warning
			return theme.positive
		}
		readonly property var chargePresets: [
			{ label: "Full", start: 0, end: 100 },
			{ label: "Balanced", start: 75, end: 80 },
			{ label: "Lifespan", start: 55, end: 60 }
		]
		readonly property var behaviours: ["auto", "inhibit-charge", "force-discharge"]
		readonly property var profiles: [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance]

		implicitWidth: 400
		implicitHeight: column.implicitHeight

		Column {
			id: column
			width: parent.width
			spacing: 10

			// Hero: big percentage + level gauge with the charge-limit marker
			Card {
				width: parent.width
				height: 108
				radius: 14

				Row {
					x: 14
					y: 14
					spacing: 14

					Rectangle {
						width: 52
						height: 52
						radius: 14
						color: Qt.rgba(content.levelColor.r, content.levelColor.g, content.levelColor.b, 0.18)

						Text {
							anchors.centerIn: parent
							text: content.charging ? "󰂄" : "󰁹"
							font.pixelSize: 28
							font.family: theme.iconFont
							color: content.levelColor
						}
					}

					Column {
						anchors.verticalCenter: parent.verticalCenter
						spacing: 2

						Text {
							text: content.battery.ready ? content.percent + "%" : "--"
							font.pixelSize: 28
							font.family: theme.monoFont
							font.weight: 700
							color: theme.foreground
						}

						Text {
							text: {
								if (!content.battery.ready) return "UPower unavailable"
								const left = Power.duration(content.charging ? content.battery.timeToFull : content.battery.timeToEmpty)
								const where = left !== "" ? left + (content.charging ? " until full" : " remaining")
									: UPower.onBattery ? "On battery" : "On AC power"
								return UPowerDeviceState.toString(content.battery.state) + " · " + where
							}
							font.pixelSize: 12
							font.family: theme.fontFamily
							color: theme.textDisabled
						}
					}
				}

				Item {
					id: gauge
					x: 14
					width: parent.width - 28
					height: 14
					anchors.bottom: parent.bottom
					anchors.bottomMargin: 12

					Rectangle {
						anchors.verticalCenter: parent.verticalCenter
						width: parent.width
						height: 8
						radius: 4
						color: theme.border

						Rectangle {
							width: parent.width * Math.min(1, content.battery.percentage)
							height: parent.height
							radius: parent.radius
							color: content.levelColor

							Behavior on width {
								NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
							}
						}
					}

					// Charging stops here
					Rectangle {
						visible: Power.endThreshold > 0 && Power.endThreshold < 100
						x: gauge.width * Power.endThreshold / 100 - 1
						width: 3
						height: parent.height
						radius: 1.5
						color: theme.foreground
					}
				}
			}

			Grid {
				width: parent.width
				columns: 2
				columnSpacing: 8
				rowSpacing: 8

				StatTile { width: (parent.width - 8) / 2; icon: ""; label: "Power draw"; value: content.battery.ready ? Math.abs(content.battery.changeRate).toFixed(1) + " W" : "--"; valueSize: 15 }
				StatTile { width: (parent.width - 8) / 2; icon: ""; iconColor: theme.negative; label: "Health"; value: Power.health >= 0 ? Power.health + "%" : "--"; valueSize: 15 }
				StatTile { width: (parent.width - 8) / 2; icon: ""; label: "Cycles"; value: Power.cycles >= 0 ? String(Power.cycles) : "--"; valueSize: 15 }
				StatTile { width: (parent.width - 8) / 2; icon: ""; label: "Energy"; value: content.battery.ready ? content.battery.energy.toFixed(1) + " / " + content.battery.energyCapacity.toFixed(1) + " Wh" : "--"; valueSize: 13 }
			}

			// Peripheral batteries (mouse, keyboard, ...)
			Repeater {
				model: UPower.devices.values.filter(d => !d.isLaptopBattery && d.type !== UPowerDeviceType.LinePower && d.type !== UPowerDeviceType.Battery)

				InfoStrip {
					required property var modelData
					text: "󰍽  " + (modelData.model || UPowerDeviceType.toString(modelData.type)) + "  ·  " + Math.round(modelData.percentage * 100) + "%"
				}
			}

			ControlGroup {
				title: "Charge limit"
				detail: Power.endThreshold >= 0 ? "starts " + Power.startThreshold + "% · stops " + Power.endThreshold + "%" : ""

				Segmented {
					width: parent.width
					enabled: Power.chargeControlWritable
					model: [{ label: "Full", icon: "󰁹" }, { label: "Balanced", icon: "󰂀" }, { label: "Lifespan", icon: "" }]
					currentIndex: content.chargePresets.findIndex(p => p.start === Power.startThreshold && p.end === Power.endThreshold)
					onSelected: index => Power.setChargeLimit(content.chargePresets[index].start, content.chargePresets[index].end)
				}

				Segmented {
					width: parent.width
					enabled: Power.chargeControlWritable
					model: [{ label: "Auto", icon: "" }, { label: "Hold", icon: "" }, { label: "Drain", icon: "" }]
					currentIndex: content.behaviours.indexOf(Power.behaviour)
					onSelected: index => Power.setBehaviour(content.behaviours[index])
				}

				Text {
					visible: !Power.chargeControlWritable
					width: parent.width
					text: "  Read-only until /etc/udev/rules.d/99-battery-charge.rules is installed"
					wrapMode: Text.Wrap
					font.pixelSize: 11
					font.family: theme.fontFamily
					color: theme.warning
				}
			}

			ControlGroup {
				visible: Power.profilesAvailable
				title: "Power profile"
				detail: PowerProfiles.degradationReason !== PerformanceDegradationReason.None
					? "degraded: " + PerformanceDegradationReason.toString(PowerProfiles.degradationReason)
					: ""

				Segmented {
					width: parent.width
					model: [{ label: "Saver", icon: "" }, { label: "Balanced", icon: "" }, { label: "Perform", icon: "" }]
					currentIndex: content.profiles.indexOf(PowerProfiles.profile)
					disabledIndexes: PowerProfiles.hasPerformanceProfile ? [] : [2]
					onSelected: index => PowerProfiles.profile = content.profiles[index]
				}
			}

			ControlGroup {
				title: "Display"

				Row {
					width: parent.width
					spacing: 10

					Text {
						width: 20
						anchors.verticalCenter: parent.verticalCenter
						text: ""
						font.pixelSize: 17
						font.family: theme.iconFont
						color: theme.warning
					}

					// Floor of 1%: 0% turns the panel fully off
					AudioSlider {
						width: parent.width - 80
						anchors.verticalCenter: parent.verticalCenter
						value: Power.brightness
						accentColor: theme.warning
						onValueRequested: value => Power.setBrightness(Math.max(1, value))
					}

					Text {
						width: 40
						anchors.verticalCenter: parent.verticalCenter
						horizontalAlignment: Text.AlignRight
						text: Power.brightness + "%"
						font.pixelSize: 13
						font.family: theme.monoFont
						font.weight: 600
						color: theme.foreground
					}
				}

				Item {
					width: parent.width
					height: 28

					Row {
						anchors.verticalCenter: parent.verticalCenter
						spacing: 10

						Text {
							width: 20
							anchors.verticalCenter: parent.verticalCenter
							text: ""
							font.pixelSize: 17
							font.family: theme.iconFont
							color: Power.caffeine ? theme.accent : theme.textDisabled
						}

						Column {
							anchors.verticalCenter: parent.verticalCenter

							Text {
								text: "Keep awake"
								font.pixelSize: 13
								font.family: theme.fontFamily
								font.weight: 600
								color: theme.foreground
							}

							Text {
								text: "No lock, screen-off or suspend"
								font.pixelSize: 10
								font.family: theme.fontFamily
								color: theme.textDisabled
							}
						}
					}

					AudioToggle {
						anchors.right: parent.right
						anchors.verticalCenter: parent.verticalCenter
						checked: Power.caffeine
						accentColor: theme.accent
						onToggled: on => Power.caffeine = on
					}
				}
			}
		}
	}
}
