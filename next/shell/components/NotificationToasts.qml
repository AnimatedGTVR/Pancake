import QtQuick
import QtQuick.Layouts
import Quickshell

PanelWindow {
    id: root

    required property var theme
    required property var notifications

    anchors { top: true; right: true }
    margins { top: 72; right: 16 }
    implicitWidth: 360
    implicitHeight: Math.min(430, toastColumn.implicitHeight)
    exclusiveZone: 0
    aboveWindows: true
    color: "transparent"

    Column {
        id: toastColumn
        width: parent.width
        spacing: 9

        Repeater {
            model: root.notifications.server.trackedNotifications

            Rectangle {
                required property var modelData
                property bool showing: true
                width: toastColumn.width
                height: showing ? Math.max(92, toastContent.implicitHeight + 28) : 0
                visible: height > 0
                opacity: showing ? 1 : 0
                radius: 18
                color: root.theme.panelStrong
                border.width: 1
                border.color: modelData.urgency === 2 ? root.theme.secondary : root.theme.border
                clip: true

                Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: 150 } }

                Timer {
                    interval: modelData.expireTimeout > 0 ? Math.max(2500, modelData.expireTimeout) : 6000
                    running: parent.showing && modelData.urgency !== 2
                    onTriggered: parent.showing = false
                }

                RowLayout {
                    id: toastContent
                    anchors { fill: parent; margins: 14 }
                    spacing: 12

                    Image {
                        Layout.preferredWidth: 34
                        Layout.preferredHeight: 34
                        sourceSize.width: 34
                        sourceSize.height: 34
                        source: modelData.appIcon
                            ? Quickshell.iconPath(modelData.appIcon, "dialog-information")
                            : Quickshell.iconPath("dialog-information")
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        Text { Layout.fillWidth: true; text: modelData.appName || "Notification"; color: root.theme.muted; font.pixelSize: 10; elide: Text.ElideRight }
                        Text { Layout.fillWidth: true; text: modelData.summary; color: root.theme.text; font.pixelSize: 13; font.bold: true; elide: Text.ElideRight }
                        Text { Layout.fillWidth: true; text: modelData.body; visible: text.length > 0; color: root.theme.muted; font.pixelSize: 11; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; textFormat: Text.PlainText }
                    }

                    Text {
                        text: "×"
                        color: root.theme.muted
                        font.pixelSize: 17
                        MouseArea { anchors.fill: parent; anchors.margins: -8; cursorShape: Qt.PointingHandCursor; onClicked: root.notifications.dismissNotification(modelData) }
                    }
                }
            }
        }
    }
}
