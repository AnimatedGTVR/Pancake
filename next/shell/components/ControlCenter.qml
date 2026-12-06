import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

PanelWindow {
    id: root

    required property var theme

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusiveZone: 0
    aboveWindows: true
    focusable: true
    visible: false
    color: "transparent"

    readonly property var audioSink: Pipewire.defaultAudioSink
    readonly property var battery: UPower.displayDevice
    property int brightness: 70

    function open(): void {
        visible = true
    }

    function close(): void {
        visible = false
    }

    function toggle(): void {
        visible ? close() : open()
    }

    function setVolume(value): void {
        if (audioSink && audioSink.audio)
            audioSink.audio.volume = Math.max(0, Math.min(1, value))
    }

    function setBrightness(value): void {
        brightness = Math.round(Math.max(1, Math.min(100, value)))
        Quickshell.execDetached(["brightnessctl", "set", brightness + "%"])
    }

    PwObjectTracker {
        objects: root.audioSink ? [root.audioSink] : []
    }

    Process {
        id: brightnessProbe
        command: ["brightnessctl", "-m"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                const fields = text.trim().split(",")
                if (fields.length > 3) {
                    const measured = parseInt(fields[3].replace("%", ""))
                    if (!isNaN(measured))
                        root.brightness = measured
                }
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: root.visible
        onActivated: root.close()
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.close()
    }

    Rectangle {
        anchors {
            top: parent.top
            right: parent.right
            topMargin: 72
            rightMargin: 16
        }
        width: Math.min(370, root.width - 32)
        height: 510
        radius: 24
        color: root.theme.panelStrong
        border.width: 1
        border.color: root.theme.border

        MouseArea {
            anchors.fill: parent
            onClicked: mouse => mouse.accepted = true
        }

        ColumnLayout {
            anchors {
                fill: parent
                margins: 18
            }
            spacing: 14

            RowLayout {
                Layout.fillWidth: true

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    Text {
                        text: "Control Center"
                        color: root.theme.text
                        font.pixelSize: 19
                        font.bold: true
                    }

                    Text {
                        text: root.theme.resolvedMode.charAt(0).toUpperCase() + root.theme.resolvedMode.slice(1) + " Blossom"
                        color: root.theme.muted
                        font.pixelSize: 11
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 70
                    Layout.preferredHeight: 32
                    radius: 11
                    color: root.theme.surface

                    Text {
                        anchors.centerIn: parent
                        text: root.battery ? Math.round(root.battery.percentage * 100) + "%" : "AC"
                        color: root.theme.text
                        font.pixelSize: 12
                        font.bold: true
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 9
                columnSpacing: 9

                Rectangle {
                    id: bluetoothTile
                    Layout.fillWidth: true
                    Layout.preferredHeight: 72
                    radius: 16
                    color: Networking.wifiEnabled ? root.theme.accent : root.theme.surface

                    Column {
                        anchors.centerIn: parent
                        spacing: 3
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "⌁"; color: Networking.wifiEnabled ? "white" : root.theme.text; font.pixelSize: 19 }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Networking.wifiEnabled ? "Wi-Fi on" : "Wi-Fi off"; color: Networking.wifiEnabled ? "white" : root.theme.text; font.pixelSize: 11; font.bold: true }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 72
                    radius: 16
                    readonly property bool enabled: Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled
                    color: enabled ? root.theme.secondary : root.theme.surface

                    Column {
                        anchors.centerIn: parent
                        spacing: 3
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "ᛒ"; color: bluetoothTile.enabled ? "white" : root.theme.text; font.pixelSize: 18 }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: bluetoothTile.enabled ? "Bluetooth on" : "Bluetooth off"; color: bluetoothTile.enabled ? "white" : root.theme.text; font.pixelSize: 11; font.bold: true }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        enabled: Bluetooth.defaultAdapter !== null
                        onClicked: Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled
                    }
                }
            }

            Text {
                text: "Sound"
                color: root.theme.text
                font.pixelSize: 12
                font.bold: true
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: root.audioSink && root.audioSink.audio && root.audioSink.audio.muted ? "×" : "◖))"
                    color: root.theme.text
                    font.pixelSize: 15

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -8
                        enabled: root.audioSink && root.audioSink.audio
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.audioSink.audio.muted = !root.audioSink.audio.muted
                    }
                }

                Rectangle {
                    id: volumeTrack
                    Layout.fillWidth: true
                    Layout.preferredHeight: 8
                    radius: 4
                    color: root.theme.surface

                    Rectangle {
                        width: parent.width * (root.audioSink && root.audioSink.audio ? root.audioSink.audio.volume : 0)
                        height: parent.height
                        radius: parent.radius
                        color: root.theme.accent
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onPressed: mouse => root.setVolume(mouse.x / width)
                        onPositionChanged: mouse => {
                            if (pressed)
                                root.setVolume(mouse.x / width)
                        }
                    }
                }

                Text {
                    text: root.audioSink && root.audioSink.audio ? Math.round(root.audioSink.audio.volume * 100) + "%" : "—"
                    color: root.theme.muted
                    font.pixelSize: 11
                }
            }

            Text {
                text: "Brightness"
                color: root.theme.text
                font.pixelSize: 12
                font.bold: true
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text { text: "☀"; color: root.theme.text; font.pixelSize: 15 }

                Rectangle {
                    id: brightnessTrack
                    Layout.fillWidth: true
                    Layout.preferredHeight: 8
                    radius: 4
                    color: root.theme.surface

                    Rectangle {
                        width: parent.width * root.brightness / 100
                        height: parent.height
                        radius: parent.radius
                        color: root.theme.secondary
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onPressed: mouse => root.setBrightness(mouse.x / width * 100)
                        onPositionChanged: mouse => {
                            if (pressed)
                                root.setBrightness(mouse.x / width * 100)
                        }
                    }
                }

                Text { text: root.brightness + "%"; color: root.theme.muted; font.pixelSize: 11 }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: root.theme.border
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 58
                radius: 15
                color: themeMouse.containsMouse ? root.theme.surface : "transparent"

                RowLayout {
                    anchors { fill: parent; leftMargin: 13; rightMargin: 13 }
                    Text { text: root.theme.dark ? "☾" : "☀"; color: root.theme.accent; font.pixelSize: 20 }
                    Text { Layout.fillWidth: true; text: "Blossom theme"; color: root.theme.text; font.pixelSize: 13; font.bold: true }
                    Text { text: root.theme.mode; color: root.theme.muted; font.pixelSize: 11 }
                }

                MouseArea {
                    id: themeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.theme.cycle()
                }
            }

            Item { Layout.fillHeight: true }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "Network and Bluetooth use live system services"
                color: root.theme.muted
                font.pixelSize: 10
            }
        }
    }
}
