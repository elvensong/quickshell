pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
	id: root

	readonly property var sink: Pipewire.defaultAudioSink
	readonly property var source: Pipewire.defaultAudioSource
	readonly property bool hasOutput: sink !== null && sink !== undefined && sink.audio !== null && sink.audio !== undefined
	readonly property bool hasInput: source !== null && source !== undefined && source.audio !== null && source.audio !== undefined
	readonly property bool outputMuted: hasOutput ? sink.audio.muted : true
	readonly property bool inputMuted: hasInput ? source.audio.muted : true
	readonly property bool outputEnabled: hasOutput && !sink.audio.muted
	readonly property bool inputEnabled: hasInput && !source.audio.muted
	property int outputVolume: 0
	property int inputVolume: 0
	property var outputDevices: []
	property var inputDevices: []

	PwObjectTracker {
		objects: Pipewire.nodes.values.filter(node => node.audio && !node.isStream)
	}

	function displayName(node) {
		if (!node) return "No device"
		if (node.description && node.description !== "") return node.description
		if (node.nickname && node.nickname !== "") return node.nickname
		if (node.name && node.name !== "") return node.name
		return "Unknown device"
	}

	function outputIcon() {
		if (!hasOutput || outputMuted || outputVolume === 0) return "󰝟"
		if (outputVolume < 35) return "󰕿"
		if (outputVolume < 70) return "󰖀"
		return "󰕾"
	}

	function inputIcon() {
		return inputEnabled ? "" : ""
	}

	function indexForNodeName(devices, nodeName) {
		if (!devices || !nodeName) return -1
		for (let i = 0; i < devices.length; i++) {
			if (devices[i] && devices[i].name === nodeName) return i
		}
		return -1
	}

	function sortDevices(devices, activeNode) {
		const activeName = activeNode ? activeNode.name : ""
		return devices.sort((a, b) => {
			if (a.name === activeName && b.name !== activeName) return -1
			if (b.name === activeName && a.name !== activeName) return 1
			return displayName(a).toLowerCase().localeCompare(displayName(b).toLowerCase())
		})
	}

	function refreshDevices() {
		const values = Pipewire.nodes && Pipewire.nodes.values ? Pipewire.nodes.values : []
		const outputs = []
		const inputs = []

		for (let i = 0; i < values.length; i++) {
			const node = values[i]
			if (!node || !node.audio || node.isStream) continue
			if (node.isSink) {
				outputs.push(node)
			} else {
				inputs.push(node)
			}
		}

		outputDevices = sortDevices(outputs, sink)
		inputDevices = sortDevices(inputs, source)
		syncAudioState()
	}

	function syncAudioState() {
		outputVolume = hasOutput ? Math.round(sink.audio.volume * 100) : 0
		inputVolume = hasInput ? Math.round(source.audio.volume * 100) : 0
	}

	function setDefaultOutput(nodeName) {
		if (!nodeName || !Pipewire.nodes || !Pipewire.nodes.values) return false
		for (let i = 0; i < Pipewire.nodes.values.length; i++) {
			const node = Pipewire.nodes.values[i]
			if (node && node.name === nodeName && node.audio && node.isSink && !node.isStream) {
				Pipewire.preferredDefaultAudioSink = node
				refreshDevices()
				return true
			}
		}
		return false
	}

	function setDefaultInput(nodeName) {
		if (!nodeName || !Pipewire.nodes || !Pipewire.nodes.values) return false
		for (let i = 0; i < Pipewire.nodes.values.length; i++) {
			const node = Pipewire.nodes.values[i]
			if (node && node.name === nodeName && node.audio && !node.isSink && !node.isStream) {
				Pipewire.preferredDefaultAudioSource = node
				refreshDevices()
				return true
			}
		}
		return false
	}

	function setOutputVolume(percent) {
		if (!hasOutput) return
		const clamped = Math.max(0, Math.min(100, Math.round(percent)))
		outputVolume = clamped
		sink.audio.volume = clamped / 100
		if (clamped > 0 && sink.audio.muted) sink.audio.muted = false
	}

	function setInputVolume(percent) {
		if (!hasInput) return
		const clamped = Math.max(0, Math.min(100, Math.round(percent)))
		inputVolume = clamped
		source.audio.volume = clamped / 100
		if (clamped > 0 && source.audio.muted) source.audio.muted = false
	}

	function setOutputEnabled(enabled) {
		if (hasOutput) sink.audio.muted = !enabled
	}

	function setInputEnabled(enabled) {
		if (hasInput) source.audio.muted = !enabled
	}

	function toggleOutputMute() {
		if (hasOutput) sink.audio.muted = !sink.audio.muted
	}

	function toggleInputMute() {
		if (hasInput) source.audio.muted = !source.audio.muted
	}

	Connections {
		target: Pipewire.nodes
		function onValuesChanged() {
			root.refreshDevices()
		}
	}

	Connections {
		target: Pipewire
		function onDefaultAudioSinkChanged() {
			root.refreshDevices()
		}
		function onDefaultAudioSourceChanged() {
			root.refreshDevices()
		}
	}

	Timer {
		interval: 1000
		running: true
		repeat: true
		onTriggered: root.syncAudioState()
	}

	Component.onCompleted: refreshDevices()
}
