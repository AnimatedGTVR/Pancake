import QtQuick
import QtQuick.Layouts
import Quickshell

PanelWindow {
    id: root

    required property var theme
    required property var capture

    anchors { top: true; bottom: true; left: true; right: true }
    exclusiveZone: 0
    aboveWindows: true
    focusable: true
    visible: false
    color: "transparent"

    readonly property var actions: [
        {
            title: "Select area",
            detail: "Save and copy part of the screen",
            glyph: "⌗",
            command: ["pancake-screenshot", "region"]
        },
        {
            title: "Entire display",
            detail: "Save and copy the full display",
            glyph: "▣",
            command: ["pancake-screenshot", "screen"]
        },
        {
            title: "Copy area",
            detail: "Copy a selection without saving it",
            glyph: "⧉",
            command: ["pancake-screenshot", "copy-region"]
        },
        {
            title: "Open screenshots",
            detail: "Browse earlier captures",
            glyph: "↗",
            command: ["pancake-screenshot", "open"]
        },
        {
            title: root.capture.recording ? "Stop recording" : "Record area",
            detail: root.capture.recording ? "Finish and save the current video" : "Select an area to record",
            glyph: root.capture.recording ? "■" : "●",
            kind: "record-region"
        },
        {
            title: root.capture.recording ? "Open recordings" : "Record display",
            detail: root.capture.recording ? "Browse saved screen recordings" : "Record the entire display",
            glyph: root.capture.recording ? "↗" : "◉",
            kind: root.capture.recording ? "open-recordings" : "record-screen"
        }
    ]

    function open(): void { visible = true }
    function close(): void { visible = false }
    function toggle(): void { visible ? close() : open() }

    Shortcut { sequence: "Escape"; enabled: root.visible; onActivated: root.close() }
    MouseArea { anchors.fill: parent; onClicked: root.close() }

    Rectangle {
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter; bottomMargin: 34 }
        width: Math.min(720, root.width - 40)
        height: 246
        radius: 25
        color: root.theme.panelStrong
        border.width: 1
        border.color: root.theme.border

        MouseArea { anchors.fill: parent; onClicked: mouse => mouse.accepted = true }

        ColumnLayout {
            anchors { fill: parent; margins: 16 }
            spacing: 11

            RowLayout {
                Layout.fillWidth: true
                Text { Layout.fillWidth: true; text: "Capture"; color: root.theme.text; font.pixelSize: 17; font.bold: true }
                Text { text: "Esc to close"; color: root.theme.muted; font.pixelSize: 10 }
            }

            GridLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: 3
                spacing: 9

                Repeater {
                    model: root.actions

                    Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 78
                        radius: 15
                        color: actionMouse.containsMouse ? root.theme.accent : root.theme.surface

                        RowLayout {
                            anchors { fill: parent; margins: 11 }
                            spacing: 9
                            Text { text: modelData.glyph; color: actionMouse.containsMouse ? "white" : root.theme.accent; font.pixelSize: 22 }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Text { text: modelData.title; color: actionMouse.containsMouse ? "white" : root.theme.text; font.pixelSize: 11; font.bold: true }
                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.detail
                                    color: actionMouse.containsMouse ? "#eaffffff" : root.theme.muted
                                    font.pixelSize: 9
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }

                        MouseArea {
                            id: actionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.close()
                                if (modelData.kind === "record-region")
                                    root.capture.toggleRegionRecording()
                                else if (modelData.kind === "record-screen")
                                    root.capture.toggleScreenRecording()
                                else if (modelData.kind === "open-recordings")
                                    root.capture.openRecordings()
                                else
                                    Quickshell.execDetached(modelData.command)
                            }
                        }
                    }
                }
            }
        }
    }
}
