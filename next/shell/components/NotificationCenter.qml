import QtQuick
import QtQuick.Layouts
import Quickshell

PanelWindow {
    id: root

    required property var theme
    required property var notifications

    anchors { top: true; bottom: true; left: true; right: true }
    exclusiveZone: 0
    aboveWindows: true
    focusable: true
    visible: false
    color: "transparent"

    function open(): void { visible = true }
    function close(): void { visible = false }
    function toggle(): void { visible ? close() : open() }

    Shortcut { sequence: "Escape"; enabled: root.visible; onActivated: root.close() }
    MouseArea { anchors.fill: parent; onClicked: root.close() }

    Rectangle {
        anchors { top: parent.top; right: parent.right; topMargin: 72; rightMargin: 16 }
        width: Math.min(390, root.width - 32)
        height: Math.min(620, root.height - 90)
        radius: 24
        color: root.theme.panelStrong
        border.width: 1
        border.color: root.theme.border

        MouseArea { anchors.fill: parent; onClicked: mouse => mouse.accepted = true }

        ColumnLayout {
            anchors { fill: parent; margins: 18 }
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                Text { Layout.fillWidth: true; text: "Notifications"; color: root.theme.text; font.pixelSize: 19; font.bold: true }
                Text {
                    text: root.notifications.count > 0 ? "Clear all" : "All clear"
                    color: root.notifications.count > 0 ? root.theme.accent : root.theme.muted
                    font.pixelSize: 11
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -8
                        enabled: root.notifications.count > 0
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.notifications.clearAll()
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                visible: root.notifications.count === 0
                text: "You’re caught up"
                color: root.theme.muted
                font.pixelSize: 14
                horizontalAlignment: Text.AlignHCenter
            }

            ListView {
                id: notificationList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 9
                model: root.notifications.visibleHistory

                delegate: Rectangle {
                    id: notificationCard
                    required property var modelData
                    property string replyText: ""

                    function submitReply(): void {
                        if (!replyText.trim().length)
                            return
                        root.notifications.sendReply(modelData.key, replyText)
                        replyText = ""
                    }

                    width: notificationList.width
                    height: Math.max(102, notificationContent.implicitHeight + 28)
                    radius: 17
                    color: root.theme.surface
                    border.width: modelData.urgency === 2 ? 1 : 0
                    border.color: root.theme.secondary

                    ColumnLayout {
                        id: notificationContent
                        anchors { fill: parent; margins: 14 }
                        spacing: 5

                        RowLayout {
                            Layout.fillWidth: true
                            Text { Layout.fillWidth: true; text: modelData.appName || "Notification"; color: root.theme.muted; font.pixelSize: 10; elide: Text.ElideRight }
                            Text { text: Qt.formatDateTime(new Date(modelData.receivedAt), "MMM d, h:mm AP"); color: root.theme.muted; font.pixelSize: 9 }
                            Text {
                                text: "×"
                                color: root.theme.muted
                                font.pixelSize: 16
                                MouseArea { anchors.fill: parent; anchors.margins: -7; cursorShape: Qt.PointingHandCursor; onClicked: root.notifications.dismissEntry(notificationCard.modelData) }
                            }
                        }

                        Text { Layout.fillWidth: true; text: modelData.summary; color: root.theme.text; font.pixelSize: 13; font.bold: true; wrapMode: Text.Wrap }
                        Text { Layout.fillWidth: true; text: modelData.body; visible: text.length > 0; color: root.theme.muted; font.pixelSize: 11; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight; textFormat: Text.PlainText }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: visible ? 38 : 0
                            visible: root.notifications.canReply(notificationCard.modelData.key)
                            radius: 11
                            color: root.theme.panel
                            border.width: replyInput.activeFocus ? 1 : 0
                            border.color: root.theme.accent

                            RowLayout {
                                anchors { fill: parent; leftMargin: 11; rightMargin: 6 }
                                spacing: 7

                                TextInput {
                                    id: replyInput
                                    Layout.fillWidth: true
                                    verticalAlignment: TextInput.AlignVCenter
                                    color: root.theme.text
                                    selectionColor: root.theme.accent
                                    font.pixelSize: 11
                                    text: notificationCard.replyText
                                    onTextEdited: notificationCard.replyText = text

                                    Keys.onPressed: event => {
                                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                            notificationCard.submitReply()
                                            event.accepted = true
                                        }
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: !replyInput.text.length
                                        text: root.notifications.replyPlaceholder(notificationCard.modelData.key)
                                        color: root.theme.muted
                                        font.pixelSize: 11
                                    }
                                }

                                Rectangle {
                                    Layout.preferredWidth: 52
                                    Layout.preferredHeight: 28
                                    radius: 9
                                    color: notificationCard.replyText.trim().length ? root.theme.accent : root.theme.surface
                                    Text { anchors.centerIn: parent; text: "Send"; color: notificationCard.replyText.trim().length ? "white" : root.theme.muted; font.pixelSize: 9; font.bold: true }
                                    MouseArea {
                                        anchors.fill: parent
                                        enabled: notificationCard.replyText.trim().length > 0
                                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                        onClicked: notificationCard.submitReply()
                                    }
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            visible: root.notifications.actionsFor(notificationCard.modelData.key).length > 0
                            Repeater {
                                model: root.notifications.actionsFor(notificationCard.modelData.key)
                                Rectangle {
                                    required property var modelData
                                    Layout.preferredWidth: actionLabel.implicitWidth + 20
                                    Layout.preferredHeight: 28
                                    radius: 9
                                    color: root.theme.panel
                                    Text { id: actionLabel; anchors.centerIn: parent; text: modelData.text; color: root.theme.accent; font.pixelSize: 10; font.bold: true }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: modelData.invoke() }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
