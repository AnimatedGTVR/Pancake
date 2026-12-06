import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

PanelWindow {
    id: root

    required property var theme
    required property var settings

    signal commandPaletteRequested()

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
    color: root.theme.overlay

    function open(): void {
        visible = true
        search.forceActiveFocus()
    }

    function close(): void {
        visible = false
        search.text = ""
    }

    function toggle(): void {
        if (visible)
            close()
        else
            open()
    }

    Shortcut {
        sequence: "Escape"
        enabled: root.visible
        onActivated: root.close()
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"

        MouseArea {
            anchors.fill: parent
            onClicked: root.close()
        }

        ColumnLayout {
            anchors {
                fill: parent
                margins: 70
            }
            spacing: 26

            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                Text {
                    text: "Overview"
                    color: root.theme.text
                    font.pixelSize: 28
                    font.bold: true
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.maximumWidth: 560
                    Layout.preferredHeight: 46
                    radius: 15
                    color: root.theme.surface
                    border.color: search.activeFocus ? root.theme.accent : "#35fff6ed"

                    TextInput {
                        id: search
                        anchors {
                            fill: parent
                            leftMargin: 17
                            rightMargin: 17
                        }
                        verticalAlignment: TextInput.AlignVCenter
                        color: root.theme.text
                        selectionColor: "#805f4320"
                        font.pixelSize: 15

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !search.text.length
                            text: "Search windows and apps…"
                            color: root.theme.muted
                            font.pixelSize: 15
                        }

                        Keys.onPressed: event => {
                            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                root.commandPaletteRequested()
                                event.accepted = true
                            }
                        }
                    }
                }

                Text {
                    text: "Esc to close"
                    color: root.theme.muted
                    font.pixelSize: 12
                }

                Rectangle {
                    Layout.preferredWidth: 78
                    Layout.preferredHeight: 34
                    radius: 11
                    color: modeMouse.containsMouse ? root.theme.accent : root.theme.surface
                    border.width: 1
                    border.color: root.theme.border

                    Text {
                        anchors.centerIn: parent
                        text: root.settings.workspaceLayout === "horizontal" ? "Row  ›" : "Grid  ▦"
                        color: modeMouse.containsMouse ? "white" : root.theme.text
                        font.pixelSize: 10
                        font.bold: true
                    }

                    MouseArea {
                        id: modeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.settings.workspaceLayout = root.settings.workspaceLayout === "horizontal" ? "grid" : "horizontal"
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: root.settings.workspaceLayout === "horizontal" ? 4 : 2
                rowSpacing: 18
                columnSpacing: 18

                Repeater {
                    model: 4

                    Rectangle {
                        id: workspaceCard
                        required property int index
                        readonly property bool active: Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === index + 1
                        readonly property int workspaceId: index + 1

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 180
                        radius: 22
                        color: active ? root.theme.surface : root.theme.panel
                        border.width: active ? 2 : 1
                        border.color: active ? root.theme.accent : root.theme.border

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Hyprland.dispatch("workspace " + parent.workspaceId)
                                root.close()
                            }
                        }

                        ColumnLayout {
                            anchors {
                                fill: parent
                                margins: 18
                            }
                            spacing: 10

                            RowLayout {
                                Layout.fillWidth: true

                                Text {
                                    text: workspaceId
                                    color: active ? root.theme.accent : root.theme.text
                                    font.pixelSize: 26
                                    font.bold: true
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: active ? "Current workspace" : "Workspace"
                                    color: root.theme.muted
                                    font.pixelSize: 12
                                }
                            }

                            Flickable {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                contentWidth: width
                                contentHeight: previewGrid.implicitHeight
                                clip: true
                                boundsBehavior: Flickable.StopAtBounds

                                GridLayout {
                                    id: previewGrid
                                    width: parent.width
                                    columns: width > 430 ? 2 : 1
                                    rowSpacing: 7
                                    columnSpacing: 7

                                    Repeater {
                                        model: Hyprland.toplevels

                                        WindowPreview {
                                            required property var modelData
                                            readonly property bool onThisWorkspace: modelData.workspace
                                                && modelData.workspace.id === workspaceCard.workspaceId

                                            Layout.fillWidth: true
                                            Layout.preferredHeight: onThisWorkspace
                                                ? (previewGrid.columns === 2 ? 112 : 82)
                                                : 0
                                            visible: onThisWorkspace
                                            theme: root.theme
                                            toplevel: modelData
                                            captureActive: root.visible
                                                && root.settings.windowPreviews
                                                && onThisWorkspace
                                            onActivated: root.close()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
