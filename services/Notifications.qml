pragma Singleton

import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick

// Notification server + state shared by the toasts, the center drawer and the bar bell.
// History is the server's tracked list (kept until dismissed); toasts are the ids currently popped up.
Singleton {
	id: root

	readonly property alias server: notiServer
	readonly property var history: notiServer.trackedNotifications.values
	property var toasts: []
	property int unread: 0
	property bool dnd: false
	property bool centerOpen: false
	// Ticks so relative times ("5m") refresh
	property real now: Date.now()
	property var receivedAt: ({})
	// When an action was last invoked; see the urgent handler below
	property real invokedAt: 0
	// No keyboard/mouse input for a few seconds: toast countdowns pause until the next input
	readonly property bool userIdle: idleMonitor.isIdle

	function isToast(n) {
		return !!n && toasts.indexOf(n.id) !== -1
	}

	function removeToast(n) {
		if (n) toasts = toasts.filter(id => id !== n.id)
	}

	function dismiss(n) {
		removeToast(n)
		n.dismiss()
	}

	function dismissAll() {
		toasts = []
		for (const n of history.slice()) n.dismiss()
	}

	function dismissApp(appName) {
		for (const n of history.filter(n => n.appName === appName)) dismiss(n)
	}

	// Body click: run the app's default action (non-resident notifications close themselves on invoke)
	function activate(n) {
		const action = n.actions.find(a => a.identifier === "default")
		removeToast(n)
		if (action) {
			invokedAt = Date.now()
			action.invoke()
		} else n.dismiss()
	}

	function toggleCenter() {
		centerOpen = !centerOpen
		if (centerOpen) {
			unread = 0
			toasts = []
		}
	}

	// expireTimeout is the sender's raw value in ms (-1 = server default); critical stays until closed
	function toastTimeoutMs(n) {
		if (n.urgency === NotificationUrgency.Critical) return 0
		if (n.expireTimeout > 0) return n.expireTimeout
		return n.urgency === NotificationUrgency.Low ? 4000 : 6000
	}

	function relativeTime(n) {
		const t = receivedAt[n.id]
		if (!t) return ""
		const mins = Math.floor((now - t) / 60000)
		if (mins < 1) return "now"
		if (mins < 60) return mins + "m"
		if (mins < 1440) return Math.floor(mins / 60) + "h"
		return new Date(t).toLocaleDateString(Qt.locale(), "ddd")
	}

	NotificationServer {
		id: notiServer
		keepOnReload: true
		bodySupported: true
		bodyMarkupSupported: true
		actionsSupported: true
		imageSupported: true

		onNotification: n => {
			n.tracked = true
			root.receivedAt[n.id] = Date.now()
			if (!root.centerOpen) root.unread++
			if (!root.centerOpen && (!root.dnd || n.urgency === NotificationUrgency.Critical)) {
				root.toasts = root.toasts.concat([n.id])
			}
			// Capture the id: the object is being torn down when closed fires
			const id = n.id
			n.closed.connect(() => root.toasts = root.toasts.filter(t => t !== id))
		}
	}

	// We can't hand apps an xdg-activation token, so their self-activation (e.g. kitty) only marks the window
	// urgent. Focus it ourselves when that follows a click shortly.
	Connections {
		target: Hyprland

		function onRawEvent(event) {
			if (event.name !== "urgent" || Date.now() - root.invokedAt > 2000) return
			root.invokedAt = 0
			Hyprland.dispatch(`hl.dsp.focus({ window = "address:0x${event.data}" })`)
		}
	}

	IdleMonitor {
		id: idleMonitor
		timeout: 5
	}

	Timer {
		interval: 30000
		running: true
		repeat: true
		onTriggered: root.now = Date.now()
	}
}
