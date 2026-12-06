import QtQuick
import QtQuick.Layouts
import Quickshell

PanelWindow {
    id: root

    required property var theme
    required property var settings

    anchors { top: true; bottom: true; left: true; right: true }
    exclusiveZone: 0
    aboveWindows: true
    focusable: true
    visible: settings.ready && !settings.onboardingComplete
    color: root.theme.overlay

    property int page: 0
    readonly property int pageCount: 4

    function finish(): void {
        settings.onboardingComplete = true
    }

    function next(): void {
        if (page < pageCount - 1)
            page += 1
        else
            finish()
    }

    function previous(): void {
        if (page > 0)
            page -= 1
    }

    onVisibleChanged: {
        if (visible)
            page = 0
    }

    Shortcut { sequence: "Escape"; enabled: root.visible; onActivated: root.finish() }

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(720, root.width - 40)
        height: Math.min(560, root.height - 60)
        radius: 30
        color: root.theme.panelStrong
        border.width: 1
        border.color: root.theme.border

        ColumnLayout {
            anchors { fill: parent; margins: 28 }
            spacing: 18

            RowLayout {
                Layout.fillWidth: true

                Rectangle {
                    Layout.preferredWidth: 42
                    Layout.preferredHeight: 42
                    radius: 14
                    color: root.theme.accent
                    Text { anchors.centerIn: parent; text: "P"; color: "white"; font.pixelSize: 18; font.bold: true }
                }

                Text {
                    Layout.fillWidth: true
                    text: "Welcome to Pancake"
                    color: root.theme.text
                    font.pixelSize: 21
                    font.bold: true
                }

                Text {
                    text: (root.page + 1) + " / " + root.pageCount
                    color: root.theme.muted
                    font.pixelSize: 11
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.centerIn: parent
                    width: Math.min(590, parent.width)
                    spacing: 16
                    visible: root.page === 0

                    Text { Layout.alignment: Qt.AlignHCenter; text: "A desktop shaped around your flow."; color: root.theme.text; font.pixelSize: 30; font.bold: true }
                    Text {
                        Layout.fillWidth: true
                        text: "Pancake combines Dwindle tiling, calm Blossom visuals, and quick Super-key commands. This short setup chooses your starting style."
                        color: root.theme.muted
                        font.pixelSize: 14
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        lineHeight: 1.35
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 10
                        Repeater {
                            model: ["Dwindle", "Workspaces", "Super commands"]
                            Rectangle {
                                required property var modelData
                                Layout.preferredWidth: label.implicitWidth + 24
                                Layout.preferredHeight: 34
                                radius: 12
                                color: root.theme.surface
                                Text { id: label; anchors.centerIn: parent; text: modelData; color: root.theme.text; font.pixelSize: 11; font.bold: true }
                            }
                        }
                    }
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    width: Math.min(590, parent.width)
                    spacing: 18
                    visible: root.page === 1

                    Text { Layout.alignment: Qt.AlignHCenter; text: "Choose your workspace view"; color: root.theme.text; font.pixelSize: 26; font.bold: true }
                    Text { Layout.alignment: Qt.AlignHCenter; text: "You can switch this later with Super + Shift + O."; color: root.theme.muted; font.pixelSize: 12 }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12
                        Repeater {
                            model: [
                                { value: "grid", title: "Grid", detail: "Four workspaces in a focused 2 × 2 view", icon: "▦" },
                                { value: "horizontal", title: "Horizontal", detail: "Four workspaces arranged in one row", icon: "↔" }
                            ]
                            Rectangle {
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.preferredHeight: 150
                                radius: 20
                                color: root.settings.workspaceLayout === modelData.value ? root.theme.accent : root.theme.surface
                                border.width: 1
                                border.color: root.settings.workspaceLayout === modelData.value ? root.theme.accent : root.theme.border
                                ColumnLayout {
                                    anchors.centerIn: parent
                                    width: parent.width - 30
                                    spacing: 7
                                    Text { Layout.alignment: Qt.AlignHCenter; text: modelData.icon; color: root.settings.workspaceLayout === modelData.value ? "white" : root.theme.accent; font.pixelSize: 35 }
                                    Text { Layout.alignment: Qt.AlignHCenter; text: modelData.title; color: root.settings.workspaceLayout === modelData.value ? "white" : root.theme.text; font.pixelSize: 15; font.bold: true }
                                    Text { Layout.fillWidth: true; text: modelData.detail; color: root.settings.workspaceLayout === modelData.value ? "#ddffffff" : root.theme.muted; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap }
                                }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.settings.workspaceLayout = modelData.value }
                            }
                        }
                    }
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    width: Math.min(590, parent.width)
                    spacing: 18
                    visible: root.page === 2

                    Text { Layout.alignment: Qt.AlignHCenter; text: "Pick a Blossom mood"; color: root.theme.text; font.pixelSize: 26; font.bold: true }
                    Text { Layout.alignment: Qt.AlignHCenter; text: "Automatic follows the time of day."; color: root.theme.muted; font.pixelSize: 12 }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Repeater {
                            model: [
                                { value: "auto", title: "Automatic", icon: "◐" },
                                { value: "light", title: "Blossom Day", icon: "☀" },
                                { value: "dark", title: "Blossom Night", icon: "☾" }
                            ]
                            Rectangle {
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.preferredHeight: 130
                                radius: 18
                                color: root.settings.themeMode === modelData.value ? root.theme.accent : root.theme.surface
                                ColumnLayout {
                                    anchors.centerIn: parent
                                    spacing: 7
                                    Text { Layout.alignment: Qt.AlignHCenter; text: modelData.icon; color: root.settings.themeMode === modelData.value ? "white" : root.theme.accent; font.pixelSize: 31 }
                                    Text { Layout.alignment: Qt.AlignHCenter; text: modelData.title; color: root.settings.themeMode === modelData.value ? "white" : root.theme.text; font.pixelSize: 12; font.bold: true }
                                }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.settings.themeMode = modelData.value }
                            }
                        }
                    }
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    width: Math.min(590, parent.width)
                    spacing: 15
                    visible: root.page === 3

                    Text { Layout.alignment: Qt.AlignHCenter; text: "You’re ready."; color: root.theme.text; font.pixelSize: 29; font.bold: true }
                    Text { Layout.alignment: Qt.AlignHCenter; text: "These shortcuts cover the essentials."; color: root.theme.muted; font.pixelSize: 12 }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        rowSpacing: 8
                        columnSpacing: 8
                        Repeater {
                            model: [
                                { keys: "Super + Space", action: "Commands" },
                                { keys: "Super + O", action: "Overview" },
                                { keys: "Super + Enter", action: "Terminal" },
                                { keys: "Super + ,", action: "Settings" },
                                { keys: "Super + C", action: "Controls" },
                                { keys: "Super + Esc", action: "Session" }
                            ]
                            Rectangle {
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.preferredHeight: 46
                                radius: 13
                                color: root.theme.surface
                                RowLayout {
                                    anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                                    Text { Layout.fillWidth: true; text: modelData.action; color: root.theme.text; font.pixelSize: 11; font.bold: true }
                                    Text { text: modelData.keys; color: root.theme.accent; font.pixelSize: 10 }
                                }
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "Skip setup"
                    color: skipMouse.containsMouse ? root.theme.accent : root.theme.muted
                    font.pixelSize: 11
                    MouseArea { id: skipMouse; anchors.fill: parent; anchors.margins: -8; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.finish() }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    visible: root.page > 0
                    Layout.preferredWidth: 86
                    Layout.preferredHeight: 40
                    radius: 13
                    color: root.theme.surface
                    Text { anchors.centerIn: parent; text: "Back"; color: root.theme.text; font.pixelSize: 11; font.bold: true }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.previous() }
                }

                Rectangle {
                    Layout.preferredWidth: root.page === root.pageCount - 1 ? 132 : 96
                    Layout.preferredHeight: 40
                    radius: 13
                    color: root.theme.accent
                    Text { anchors.centerIn: parent; text: root.page === root.pageCount - 1 ? "Start Pancake" : "Continue"; color: "white"; font.pixelSize: 11; font.bold: true }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.next() }
                }
            }
        }
    }
}
