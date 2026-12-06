import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Services.UPower

PanelWindow {
    id: root

    required property var theme
    required property var weather
    required property var notifications
    required property var settings
    required property var capture
    signal overviewRequested()
    signal commandPaletteRequested()
    signal controlCenterRequested()
    signal dateCenterRequested()
    signal notificationCenterRequested()
    signal sessionMenuRequested()
    signal captureRequested()

    anchors {
        top: true
        left: true
        right: true
    }

    margins {
        top: 12
        left: 14
        right: 14
    }

    implicitHeight: 48
    exclusiveZone: 60
    color: "transparent"

    readonly property color textColor: theme.text
    readonly property color mutedColor: theme.muted
    readonly property color accentColor: theme.accent

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: root.theme.panel
        border.width: 1
        border.color: root.theme.border

        RowLayout {
            anchors {
                fill: parent
                leftMargin: 8
                rightMargin: 8
            }
            spacing: 8

            Rectangle {
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                radius: 10
                color: root.accentColor

                Text {
                    anchors.centerIn: parent
                    text: "P"
                    color: "white"
                    font.bold: true
                    font.pixelSize: 14
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton)
                            root.commandPaletteRequested()
                        else
                            root.overviewRequested()
                    }
                }
            }

            RowLayout {
                spacing: 5

                Repeater {
                    model: 9

                    Rectangle {
                        required property int index
                        readonly property bool active: Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === index + 1

                        Layout.preferredWidth: active ? 25 : 7
                        Layout.preferredHeight: 7
                        radius: 4
                        color: active ? root.accentColor : "#70fff6ed"

                        Behavior on Layout.preferredWidth {
                            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                        }

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -7
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Hyprland.dispatch("workspace " + (index + 1))
                        }
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 23
                color: "#28fff6ed"
            }

            RowLayout {
                spacing: 4

                Repeater {
                    model: Hyprland.toplevels

                    Rectangle {
                        required property var modelData
                        Layout.preferredWidth: 30
                        Layout.preferredHeight: 30
                        radius: 9
                        color: modelData.activated ? "#28f0a94e" : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: modelData.wayland && modelData.wayland.appId
                                ? modelData.wayland.appId.charAt(0).toUpperCase()
                                : "•"
                            color: root.textColor
                            font.bold: true
                            font.pixelSize: 11
                        }

                        Rectangle {
                            anchors {
                                horizontalCenter: parent.horizontalCenter
                                bottom: parent.bottom
                                bottomMargin: 1
                            }
                            width: modelData.activated ? 12 : 4
                            height: 2
                            radius: 1
                            color: root.accentColor
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (modelData.wayland)
                                    modelData.wayland.activate()
                            }
                        }
                    }
                }
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                visible: root.capture.recording
                Layout.preferredWidth: visible ? 52 : 0
                Layout.preferredHeight: 28
                radius: 10
                color: "#d65353"

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 5
                    Rectangle { Layout.preferredWidth: 7; Layout.preferredHeight: 7; radius: 4; color: "white" }
                    Text { text: "REC"; color: "white"; font.pixelSize: 9; font.bold: true }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.captureRequested()
                }
            }

            Rectangle {
                Layout.preferredWidth: 30
                Layout.preferredHeight: 30
                radius: 10
                color: notificationMouse.containsMouse ? root.theme.surface : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: root.notifications.count > 0 ? "●" : "○"
                    color: root.notifications.count > 0 ? root.theme.accent : root.theme.muted
                    font.pixelSize: root.notifications.count > 0 ? 11 : 15
                }

                Rectangle {
                    visible: root.notifications.count > 0
                    anchors { top: parent.top; right: parent.right }
                    width: 14
                    height: 14
                    radius: 7
                    color: root.theme.secondary
                    Text { anchors.centerIn: parent; text: Math.min(9, root.notifications.count); color: "white"; font.pixelSize: 8; font.bold: true }
                }

                MouseArea {
                    id: notificationMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.notificationCenterRequested()
                }
            }

            RowLayout {
                spacing: 9

                Text {
                    text: Qt.formatDateTime(clock.date, root.settings.clock24Hour ? "HH:mm" : "h:mm AP")
                    color: root.textColor
                    font.bold: true
                    font.pixelSize: 13
                }

                Text {
                    text: root.weather.available
                        ? root.weather.symbol + "  " + Math.round(root.weather.temperature) + root.weather.unitSymbol
                        : Qt.formatDateTime(clock.date, "ddd d")
                    color: root.mutedColor
                    font.pixelSize: 11
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -7
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.dateCenterRequested()
                }
            }

            Item { Layout.fillWidth: true }

            RowLayout {
                spacing: 10

                Rectangle {
                    Layout.preferredWidth: 7
                    Layout.preferredHeight: 7
                    radius: 4
                    color: root.theme.success
                }

                Text {
                    text: (Networking.wifiEnabled ? "⌁" : "×")
                        + "   ◖))   "
                        + (UPower.displayDevice.ready
                            ? Math.round(UPower.displayDevice.percentage * 100) + "%"
                            : "AC")
                    color: root.textColor
                    font.pixelSize: 11
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -7
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.controlCenterRequested()
                }
            }

            Rectangle {
                Layout.preferredWidth: 30
                Layout.preferredHeight: 30
                radius: 10
                color: sessionMouse.containsMouse ? root.theme.surface : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "⏻"
                    color: root.theme.text
                    font.pixelSize: 14
                }

                MouseArea {
                    id: sessionMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.sessionMenuRequested()
                }
            }
        }
    }
}

