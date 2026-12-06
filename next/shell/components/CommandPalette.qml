import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

PanelWindow {
    id: root

    required property var theme

    signal overviewRequested()
    signal settingsRequested()
    signal captureRequested()
    signal workspaceLayoutRequested()
    signal welcomeRequested()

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
    color: root.theme.dark ? "#90090b10" : "#70fff8f3"

    readonly property var actions: [
        { title: "Open terminal", hint: "Super + Enter", icon: "›_", command: "terminal" },
        { title: "Show overview", hint: "Super + O", icon: "▦", command: "overview" },
        { title: "Capture screen", hint: "Super + Shift + S", icon: "⌗", command: "capture" },
        { title: "Open settings", hint: "Super + ,", icon: "⚙", command: "settings" },
        { title: "Switch workspace layout", hint: "Super + Shift + O", icon: "↔", command: "workspace-layout" },
        { title: "Open welcome tour", hint: "", icon: "✦", command: "welcome" },
        { title: "Workspace 1", hint: "Super + 1", icon: "1", command: "workspace-1" },
        { title: "Workspace 2", hint: "Super + 2", icon: "2", command: "workspace-2" },
        { title: "Open files", hint: "", icon: "⌂", command: "files" }
    ]

    function open(): void {
        visible = true
        query.forceActiveFocus()
    }

    function close(): void {
        visible = false
        query.text = ""
    }

    function toggle(): void {
        if (visible)
            close()
        else
            open()
    }

    function run(command): void {
        close()

        if (command === "terminal")
            Quickshell.execDetached(["foot"])
        else if (command === "overview")
            overviewRequested()
        else if (command === "capture")
            captureRequested()
        else if (command === "settings")
            settingsRequested()
        else if (command === "workspace-layout")
            workspaceLayoutRequested()
        else if (command === "welcome")
            welcomeRequested()
        else if (command === "files")
            Quickshell.execDetached(["xdg-open", Quickshell.env("HOME")])
        else if (command.indexOf("workspace-") === 0)
            Hyprland.dispatch("workspace " + command.substring(10))
    }

    function runFirstMatch(): void {
        const needle = query.text.toLowerCase()

        for (let i = 0; i < actions.length; i++) {
            if (!needle.length || actions[i].title.toLowerCase().indexOf(needle) !== -1) {
                run(actions[i].command)
                return
            }
        }

        const windows = Hyprland.toplevels.values
        for (let j = 0; j < windows.length; j++) {
            if (windowMatches(windows[j])) {
                focusWindow(windows[j])
                return
            }
        }

        const applications = DesktopEntries.applications.values
        for (let k = 0; k < applications.length; k++) {
            if (applicationMatches(applications[k])) {
                launchApplication(applications[k])
                return
            }
        }
    }

    function focusWindow(window): void {
        close()
        if (window.wayland)
            window.wayland.activate()
    }

    function windowMatches(window): bool {
        const needle = query.text.toLowerCase()
        const title = (window.title || "").toLowerCase()
        const appId = window.wayland ? (window.wayland.appId || "").toLowerCase() : ""
        return needle.length > 0 && (title.indexOf(needle) !== -1 || appId.indexOf(needle) !== -1)
    }

    function applicationMatches(application): bool {
        const needle = query.text.toLowerCase()
        const name = (application.name || "").toLowerCase()
        const genericName = (application.genericName || "").toLowerCase()
        const keywords = (application.keywords || []).join(" ").toLowerCase()
        return needle.length > 1 && !application.noDisplay
            && (name.indexOf(needle) !== -1
                || genericName.indexOf(needle) !== -1
                || keywords.indexOf(needle) !== -1)
    }

    function launchApplication(application): void {
        close()
        application.execute()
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
            horizontalCenter: parent.horizontalCenter
            topMargin: 110
        }
        width: Math.min(680, root.width - 40)
        height: 430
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
            spacing: 12

            Text {
                text: "Pancake Commands"
                color: root.theme.text
                font.pixelSize: 13
                font.bold: true
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 52
                radius: 15
                color: root.theme.surface
                border.color: query.activeFocus ? root.theme.accent : root.theme.border

                TextInput {
                    id: query
                    anchors {
                        fill: parent
                        leftMargin: 18
                        rightMargin: 18
                    }
                    verticalAlignment: TextInput.AlignVCenter
                    color: root.theme.text
                    selectionColor: "#805f4320"
                    font.pixelSize: 16

                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                            root.runFirstMatch()
                            event.accepted = true
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !query.text.length
                        text: "Type a command…"
                        color: root.theme.muted
                        font.pixelSize: 16
                    }
                }
            }

            Flickable {
                id: results
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentHeight: resultColumn.implicitHeight
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: resultColumn
                    width: results.width
                    spacing: 6

                    Repeater {
                        model: root.actions

                        Rectangle {
                            required property var modelData
                            width: resultColumn.width
                            height: visible ? 54 : 0
                            visible: !query.text.length || modelData.title.toLowerCase().indexOf(query.text.toLowerCase()) !== -1
                            radius: 14
                            color: actionMouse.containsMouse ? "#28f0a94e" : "transparent"

                            RowLayout {
                                anchors {
                                    fill: parent
                                    leftMargin: 13
                                    rightMargin: 13
                                }
                                spacing: 13

                                Text {
                                    Layout.preferredWidth: 24
                                    text: modelData.icon
                                    color: root.theme.accent
                                    font.pixelSize: 17
                                    font.bold: true
                                    horizontalAlignment: Text.AlignHCenter
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.title
                                    color: root.theme.text
                                    font.pixelSize: 14
                                }

                                Text {
                                    text: modelData.hint
                                    color: root.theme.muted
                                    font.pixelSize: 11
                                }
                            }

                            MouseArea {
                                id: actionMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.run(modelData.command)
                            }
                        }
                    }

                    Repeater {
                        model: Hyprland.toplevels

                        Rectangle {
                            required property var modelData
                            width: resultColumn.width
                            height: visible ? 54 : 0
                            visible: root.windowMatches(modelData)
                            radius: 14
                            color: windowMouse.containsMouse ? "#28f0a94e" : "transparent"

                            RowLayout {
                                anchors {
                                    fill: parent
                                    leftMargin: 13
                                    rightMargin: 13
                                }
                                spacing: 13

                                Text {
                                    Layout.preferredWidth: 24
                                    text: modelData.wayland && modelData.wayland.appId
                                        ? modelData.wayland.appId.charAt(0).toUpperCase()
                                        : "•"
                                    color: root.theme.secondary
                                    font.pixelSize: 15
                                    font.bold: true
                                    horizontalAlignment: Text.AlignHCenter
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0

                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.title || "Untitled window"
                                        color: root.theme.text
                                        font.pixelSize: 14
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        text: modelData.wayland ? modelData.wayland.appId : "Open window"
                                        color: root.theme.muted
                                        font.pixelSize: 10
                                    }
                                }

                                Text {
                                    text: modelData.workspace ? "Workspace " + modelData.workspace.id : ""
                                    color: root.theme.muted
                                    font.pixelSize: 11
                                }
                            }

                            MouseArea {
                                id: windowMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.focusWindow(modelData)
                            }
                        }
                    }

                    Repeater {
                        model: DesktopEntries.applications

                        Rectangle {
                            required property var modelData
                            width: resultColumn.width
                            height: visible ? 54 : 0
                            visible: root.applicationMatches(modelData)
                            radius: 14
                            color: applicationMouse.containsMouse ? "#28f0a94e" : "transparent"

                            RowLayout {
                                anchors {
                                    fill: parent
                                    leftMargin: 13
                                    rightMargin: 13
                                }
                                spacing: 13

                                Image {
                                    Layout.preferredWidth: 28
                                    Layout.preferredHeight: 28
                                    sourceSize.width: 28
                                    sourceSize.height: 28
                                    source: Quickshell.iconPath(modelData.icon, "application-x-executable")
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0

                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.name
                                        color: root.theme.text
                                        font.pixelSize: 14
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.genericName || modelData.comment || "Application"
                                        color: root.theme.muted
                                        font.pixelSize: 10
                                        elide: Text.ElideRight
                                    }
                                }

                                Text {
                                    text: "Launch"
                                    color: root.theme.muted
                                    font.pixelSize: 11
                                }
                            }

                            MouseArea {
                                id: applicationMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.launchApplication(modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
