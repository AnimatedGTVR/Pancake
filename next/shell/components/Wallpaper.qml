import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root

    required property var theme

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusiveZone: -1
    color: "black"
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "pancake-wallpaper"

    Image {
        anchors.fill: parent
        source: root.theme.defaultWallpaper
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
    }

    Image {
        anchors.fill: parent
        source: root.theme.customWallpaper
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        opacity: source.toString().length > 0 && status === Image.Ready ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: 260 }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.theme.dark ? "#26090712" : "#0dfff4ed"

        Behavior on color {
            ColorAnimation { duration: 260 }
        }
    }
}
