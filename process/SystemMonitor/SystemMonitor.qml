import Quickshell.Io
import QtQuick

Item {
    id: systemMonitor

    property real cpuUsage: 0
    property real memoryUsage: 0
    property real memoryTotal: 0
    property real memoryUsed: 0
    property string cpuText: "0%"
    property string memoryText: "0%"

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            cpuProcess.running = true
            memoryProcess.running = true
        }
    }

    Process {
        id: cpuProcess
        command: ["sh", "-c", "grep 'cpu ' /proc/stat | awk '{usage=($2+$4)*100/($2+$3+$4+$5)} END {print usage}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const output = this.text.trim();
                const cpuValue = parseFloat(output);
                if (!isNaN(cpuValue)) {
                    systemMonitor.cpuUsage = cpuValue;
                    systemMonitor.cpuText = Math.round(cpuValue) + "%";
                }
            }
        }
        onExited: {
            this.running = false
        }
    }

    Process {
        id: memoryProcess
        command: ["sh", "-c", "free | grep Mem | awk '{print $2,$3}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const output = this.text.trim();
                const parts = output.split(/\s+/);
                if (parts.length >= 2) {
                    const total = parseInt(parts[0]);
                    const used = parseInt(parts[1]);
                    if (!isNaN(total) && !isNaN(used) && total > 0) {
                        systemMonitor.memoryTotal = total;
                        systemMonitor.memoryUsed = used;
                        systemMonitor.memoryUsage = (used / total) * 100;
                        systemMonitor.memoryText = Math.round((used / total) * 100) + "%";
                    }
                }
            }
        }
        onExited: {
            this.running = false
        }
    }
}
