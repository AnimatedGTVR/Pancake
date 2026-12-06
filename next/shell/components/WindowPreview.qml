import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

Rectangle {
    id: root

    required property var theme
    required property var toplevel
    property bool captureActive: false

    signal activated()

    readonly property var wayland: toplevel ? toplevel.wayland : null
    readonly property string appId: wayland && wayland.appId
        ? wayland.appId
        : toplevel && toplevel.lastIpcObject && toplevel.lastIpcObject["class"]
            ? toplevel.lastIpcObject["class"]
            : ""
    readonly property var desktopEntry: appId.length > 0
        ? DesktopEntries.heuristicLookup(appId)
        : null
    readonly property string iconSource: desktopEntry && desktopEntry.icon
        ? Quickshell.iconPath(desktopEntry.icon, true)
        : ""
    readonly property bool captureAllowed: captureActive
        && visible
        && width > 0
        && height > 0
        && toplevel
        && toplevel.monitor
        && toplevel.monitor.name.length > 0
        && toplevel.monitor.width > 0
        && toplevel.monitor.height > 0
        && wayland

    radius: 13
    color: previewMouse.containsMouse ? root.theme.surface : root.theme.panel
    border.width: toplevel && toplevel.activated ? 2 : 1
    border.color: toplevel && toplevel.activated ? root.theme.accent : root.theme.border
    clip: true

    Item {
        id: previewArea
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            bottom: footer.top
        }

        Rectangle {
            anchors.fill: parent
            color: root.theme.dark ? "#b016131a" : "#cceee6e3"

            Rectangle {
                anchors.centerIn: parent
                width: Math.min(parent.width, parent.height) * 0.48
                height: width
                radius: width / 2
                color: root.theme.dark ? "#14ffffff" : "#12000000"
            }
        }

        Image {
            anchors.centerIn: parent
            width: Math.min(42, parent.width * 0.25)
            height: width
            sourceSize: Qt.size(width, height)
            source: root.iconSource
            visible: !capture.hasContent && source.toString().length > 0
            fillMode: Image.PreserveAspectFit
        }

        Text {
            anchors.centerIn: parent
            visible: !capture.hasContent && root.iconSource.length === 0
            text: root.appId.length > 0 ? root.appId.charAt(0).toUpperCase() : "•"
            color: root.theme.accent
            font.pixelSize: 28
            font.bold: true
        }

        ScreencopyView {
            id: capture
            anchors.centerIn: parent
            captureSource: root.captureAllowed ? root.wayland : null
            live: root.captureAllowed
            paintCursor: false
            constraintSize: Qt.size(
                Math.max(1, previewArea.width),
                Math.max(1, previewArea.height))
            visible: hasContent
        }
    }

    Rectangle {
        id: footer
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: 34
        color: root.theme.panelStrong

        RowLayout {
            anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
            spacing: 7

            Rectangle {
                Layout.preferredWidth: 7
                Layout.preferredHeight: 7
                radius: 4
                color: root.toplevel && root.toplevel.activated
                    ? root.theme.accent
                    : root.theme.muted
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: -1

                Text {
                    Layout.fillWidth: true
                    text: root.toplevel && root.toplevel.title
                        ? root.toplevel.title
                        : "Untitled window"
                    color: root.theme.text
                    font.pixelSize: 10
                    font.bold: true
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    text: root.appId
                    color: root.theme.muted
                    font.pixelSize: 8
                    elide: Text.ElideRight
                }
            }
        }
    }

    MouseArea {
        id: previewMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.wayland)
                root.wayland.activate()
            root.activated()
        }
    }
}
