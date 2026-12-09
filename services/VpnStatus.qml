// Time.qml

// with this line our type becomes a Singleton
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// your singletons should always have Singleton as the type
Singleton {
	id: root
	property alias vpnInfo: vpnInfo

	VpnInfo {
		id: vpnInfo
	}

  Process {
    id: process
    // nxcli needs a TTY: without one it only prints "Failed to set terminal to raw mode"
    command: ["script", "-qc", "nxcli status", "/dev/null"]

    stdout: StdioCollector {
		onStreamFinished: {
			const output = this.text.replace(/\r/g, "")
			// Only call it connected when nxcli actually reports connection details; errors are "unknown"
			if (output.indexOf("NetExtender is disconnected.") != -1) {
				vpnInfo.status = "disconnected";
			} else if (/(IPv4 Address|Server)\s*:/i.test(output)) {
				vpnInfo.status = "connected";
			} else {
				vpnInfo.status = "unknown";
			}
			//console.log("vpn status:" + vpnInfo.status);

			vpnInfo.server       = matchKeyValue("Server");
            vpnInfo.protocol     = matchKeyValue("Protocol");
            vpnInfo.ip         = matchKeyValue("IPv4 Address");
            vpnInfo.routes   = matchKeyValue("IPv4 Routes").split(",");
            vpnInfo.dns          = matchKeyValue("DNS").split(",");
            vpnInfo.dnsSuffix    = matchKeyValue("DNS Suffix");
            vpnInfo.throughput   = matchKeyValue("Throughput");
            vpnInfo.connected    = matchKeyValue("Connected");

			function matchKeyValue(key) {
                const re = new RegExp(key + "\\s*:\\s*(.*)", "i");
                const match = output.match(re);
                return match ? match[1].trim() : "";
            }
		}
    }
  }

	/* Timer { */
	/* 	interval: 5000 */
	/* 	running: true */
	/* 	repeat: true */
	/* 	onTriggered: { */
	/* 		//console.log("run vpnStatus"); */
	/* 		process.running = false */
	/* 		process.running = true */
	/* 	} */
	/* } */

	function trigger() {
		console.log("Trigger VpnStatus proc")
		process.running = false
		process.running = true
	}

	// Connects via ~/bin/connect_integro_vpn.sh (it holds the credentials, so they stay out of this repo)
	readonly property string connectScript: Quickshell.env("HOME") + "/bin/connect_integro_vpn.sh"
	readonly property bool busy: actionProc.running

	function connect() {
		runAction("Connect", connectScript)
	}

	function disconnect() {
		runAction("Disconnect", "nxcli disconnect")
	}

	// When nxcli stops mid-line on a question (OTP "Input the passcode:", OTP method choice, ...), the last
	// few output lines; the popout shows them with an input box and answer() sends the reply
	property string prompt: ""

	function answer(text) {
		prompt = ""
		actionProc.write(text + "\n")
	}

	// An empty label tells onExited this was a cancel, not a failure
	function cancel() {
		prompt = ""
		actionProc.label = ""
		actionProc.running = false
	}

	// nxcli needs a TTY, hence `script`; the timeout leaves time to fetch an OTP
	function runAction(label, command) {
		actionProc.label = label
		actionProc.output = ""
		actionProc.command = ["timeout", "180", "script", "-qc", command, "/dev/null"]
		actionProc.running = true
	}

	Process {
		id: actionProc
		property string label: ""
		property string output: ""
		stdinEnabled: true
		// Empty marker: get chunks as they arrive, since prompts don't end with a newline
		stdout: SplitParser {
			splitMarker: ""
			onRead: data => {
				actionProc.output += data
				const text = actionProc.output.replace(/\r/g, "")
				const lines = text.split("\n")
				const last = lines[lines.length - 1].trim()
				// A prompt ends mid-line with ':', '?' or ')'; progress text like "Connecting..." doesn't
				if (/[:?)]$/.test(last)) {
					root.prompt = lines.slice(-5).map(l => l.trim()).filter(l => l !== "").join("\n")
				}
			}
		}
		onExited: code => {
			root.prompt = ""
			const output = actionProc.output.replace(/\r/g, "").trim()
			if (actionProc.label !== "" && (code !== 0 || /fail|error|denied/i.test(output))) {
				Quickshell.execDetached(["notify-send", "-u", "critical", "-a", "VPN", label + " failed",
					code === 124 ? "Timed out after 180s" : output.split("\n").slice(-3).join("\n") || "exit code " + code])
			}
			root.trigger()
		}
	}
}
