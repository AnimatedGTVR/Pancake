import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

PanelWindow {
    id: root

    required property var theme

    anchors { top: true; bottom: true; left: true; right: true }
    exclusiveZone: 0
    aboveWindows: true
    focusable: true
    visible: false
    color: root.theme.dark ? "#a0090b10" : "#80fff8f3"
    property string pendingAction: ""

    readonly property var actions: [
        { id: "lock", symbol: "▣", title: "Lock", detail: "Require the password to return" },
        { id: "logout", symbol: "↪", title: "Log out", detail: "Close the Pancake session" },
        { id: "suspend", symbol: "☾", title: "Suspend", detail: "Pause this computer" },
        { id: "restart", symbol: "↻", title: "Restart", detail: "Restart the operating system" },
        { id: "poweroff", symbol: "○", title: "Power off", detail: "Shut down this computer" }
    ]

    function open(): void {
        pendingAction = ""
        visible = true
    }

    function close(): void {
        pendingAction = ""
        visible = false
    }

    function toggle(): void { visible ? close() : open() }

    function run(action): void {
        if (action === "lock") {
            close()
            Quickshell.execDetached(["pancake-lock"])
            return
        }

        if (pendingAction !== action) {
            pendingAction = action
            return
        }

        close()
        if (action === "logout")
            Hyprland.dispatch("exit")
        else if (action === "suspend")
            Quickshell.execDetached(["systemctl", "suspend"])
        else if (action === "restart")
            Quickshell.execDetached(["systemctl", "reboot"])
        else if (action === "poweroff")
            Quickshell.execDetached(["systemctl", "poweroff"])
    }

    Shortcut { sequence: "Escape"; enabled: root.visible; onActivated: root.close() }
    MouseArea { anchors.fill: parent; onClicked: root.close() }

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(680, root.width - 40)
        height: 230
        radius: 26
        color: root.theme.panelStrong
        border.width: 1
        border.color: root.theme.border

        MouseArea { anchors.fill: parent; onClicked: mouse => mouse.accepted = true }

        ColumnLayout {
            anchors { fill: parent; margins: 20 }
            spacing: 15

            RowLayout {
                Layout.fillWidth: true
                Text { Layout.fillWidth: true; text: root.pendingAction ? "Select again to confirm" : "Session"; color: root.theme.text; font.pixelSize: 19; font.bold: true }
                Text { text: "Esc to close"; color: root.theme.muted; font.pixelSize: 10 }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 9

                Repeater {
                    model: root.actions

                    Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 17
                        color: root.pendingAction === modelData.id
                            ? root.theme.secondary
                            : actionMouse.containsMouse ? root.theme.surface : "transparent"
                        border.width: root.pendingAction === modelData.id ? 0 : 1
                        border.color: root.theme.border

                        ColumnLayout {
                            anchors { fill: parent; margins: 10 }
                            spacing: 5
                            Item { Layout.fillHeight: true }
                            Text { Layout.alignment: Qt.AlignHCenter; text: modelData.symbol; color: root.pendingAction === modelData.id ? "white" : root.theme.accent; font.pixelSize: 27 }
                            Text { Layout.fillWidth: true; text: root.pendingAction === modelData.id ? "Confirm" : modelData.title; color: root.pendingAction === modelData.id ? "white" : root.theme.text; font.pixelSize: 12; font.bold: true; horizontalAlignment: Text.AlignHCenter }
                            Text { Layout.fillWidth: true; text: modelData.detail; color: root.pendingAction === modelData.id ? "#eaffffff" : root.theme.muted; font.pixelSize: 9; wrapMode: Text.Wrap; horizontalAlignment: Text.AlignHCenter }
                            Item { Layout.fillHeight: true }
                        }

                        MouseArea {
                            id: actionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.run(modelData.id)
                        }
                    }
                }
            }
        }
    }
}
