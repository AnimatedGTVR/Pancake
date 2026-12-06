import QtQuick
import QtQuick.Layouts
import Quickshell

PanelWindow {
    id: root

    required property var theme
    signal settingsRequested()

    anchors { bottom: true }
    margins { bottom: root.bottomOffset }

    implicitWidth: 390
    implicitHeight: 112
    exclusiveZone: 0
    aboveWindows: true
    color: "transparent"

    property bool forcedOpen: false
    property bool pointerInside: false
    readonly property bool revealed: forcedOpen || pointerInside || hideTimer.running
    property real bottomOffset: revealed ? 12 : -(implicitHeight - 7)

    Behavior on bottomOffset {
        NumberAnimation {
            duration: 230
            easing.type: Easing.OutCubic
        }
    }

    Timer {
        id: hideTimer
        interval: 520
        repeat: false
    }

    readonly property var pinnedApps: [
        { name: "Files", icon: "folder", command: ["xdg-open", Quickshell.env("HOME")] },
        { name: "Web", icon: "web-browser", command: ["xdg-open", "https://"] },
        { name: "Terminal", icon: "utilities-terminal", command: ["foot"] },
        { name: "Music", icon: "multimedia-player", command: ["playerctl", "play-pause"] },
        { name: "Settings", icon: "preferences-system", command: [] }
    ]

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        onEntered: {
            hideTimer.stop()
            root.pointerInside = true
        }
        onExited: {
            root.pointerInside = false
            if (!root.forcedOpen)
                hideTimer.restart()
        }
    }

    Rectangle {
        anchors {
            bottom: parent.bottom
            horizontalCenter: parent.horizontalCenter
        }
        width: parent.width
        height: 76
        radius: 23
        color: root.theme.panel
        border.width: 1
        border.color: root.theme.border

        Rectangle {
            anchors {
                top: parent.top
                horizontalCenter: parent.horizontalCenter
                topMargin: 3
            }
            width: 42
            height: 3
            radius: 2
            color: root.forcedOpen ? root.theme.accent : root.theme.border
        }

        RowLayout {
            anchors.centerIn: parent
            spacing: 9
            z: 1

            Repeater {
                model: root.pinnedApps

                Rectangle {
                    required property var modelData
                    Layout.preferredWidth: 55
                    Layout.preferredHeight: 55
                    radius: 15
                    color: appMouse.containsMouse ? "#20ffffff" : "transparent"

                    Image {
                        anchors.centerIn: parent
                        width: 37
                        height: 37
                        sourceSize.width: 37
                        sourceSize.height: 37
                        source: Quickshell.iconPath(modelData.icon, "application-x-executable")
                    }

                    Rectangle {
                        anchors {
                            bottom: parent.top
                            horizontalCenter: parent.horizontalCenter
                            bottomMargin: 12
                        }
                        width: appName.implicitWidth + 18
                        height: 29
                        radius: 9
                        visible: appMouse.containsMouse && root.revealed
                        color: root.theme.panelStrong
                        border.width: 1
                        border.color: root.theme.border

                        Text {
                            id: appName
                            anchors.centerIn: parent
                            text: modelData.name
                            color: root.theme.text
                            font.pixelSize: 11
                        }
                    }

                    MouseArea {
                        id: appMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: {
                            hideTimer.stop()
                            root.pointerInside = true
                        }
                        onExited: {
                            root.pointerInside = false
                            if (!root.forcedOpen)
                                hideTimer.restart()
                        }
                        onClicked: {
                            if (modelData.name === "Settings")
                                root.settingsRequested()
                            else
                                Quickshell.execDetached(modelData.command)
                        }
                    }
                }
            }
        }

    }
}

