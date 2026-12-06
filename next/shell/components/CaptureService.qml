import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    property bool recording: false
    property string outputPath: ""

    function refresh(): void {
        if (!statusProcess.running) {
            statusProcess.command = ["pancake-record", "status"]
            statusProcess.running = true
        }
    }

    function toggleRegionRecording(): void {
        Quickshell.execDetached(["pancake-record", recording ? "stop" : "start-region"])
        settleTimer.restart()
    }

    function toggleScreenRecording(): void {
        Quickshell.execDetached(["pancake-record", recording ? "stop" : "start-screen"])
        settleTimer.restart()
    }

    function openRecordings(): void {
        Quickshell.execDetached(["pancake-record", "open"])
    }

    Process {
        id: statusProcess
        stdout: StdioCollector {
            onStreamFinished: {
                const result = text.trim()
                root.recording = result.indexOf("recording\t") === 0
                root.outputPath = root.recording ? result.substring(10) : ""
            }
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Timer {
        id: settleTimer
        interval: 650
        repeat: false
        onTriggered: root.refresh()
    }
}
