import QtQuick
import "../bar"
import "../components"
import "../services"

Popout {
	edge: "top"

	contents: Item {
		implicitWidth: 340
		implicitHeight: column.implicitHeight

		Column {
			id: column
			width: parent.width
			spacing: 12

			PopoutHeader {
				icon: AudioStatus.outputIcon()
				iconColor: AudioStatus.outputEnabled ? theme.primary : theme.textDisabled
				title: AudioStatus.displayName(AudioStatus.sink)
				subtitle: AudioStatus.hasInput
					? "Mic " + (AudioStatus.inputEnabled ? "on" : "off") + " · " + AudioStatus.inputVolume + "%"
					: "No input device"
			}

			AudioSection {
				width: parent.width
				title: "Output"
				volumeLabel: "Vol"
				devices: AudioStatus.outputDevices
				currentNode: AudioStatus.sink
				available: AudioStatus.hasOutput
				active: AudioStatus.outputEnabled
				volume: AudioStatus.outputVolume
				accentColor: theme.primary
				onToggleRequested: AudioStatus.toggleOutputMute()
				onDeviceSelected: nodeName => AudioStatus.setDefaultOutput(nodeName)
				onVolumeRequested: value => AudioStatus.setOutputVolume(value)
			}

			AudioSection {
				width: parent.width
				title: "Input"
				volumeLabel: "Gain"
				devices: AudioStatus.inputDevices
				currentNode: AudioStatus.source
				available: AudioStatus.hasInput
				active: AudioStatus.inputEnabled
				volume: AudioStatus.inputVolume
				accentColor: theme.accent
				onToggleRequested: AudioStatus.toggleInputMute()
				onDeviceSelected: nodeName => AudioStatus.setDefaultInput(nodeName)
				onVolumeRequested: value => AudioStatus.setInputVolume(value)
			}
		}
	}
}
