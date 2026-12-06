//@ pragma IconTheme Adwaita

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland

ShellRoot {
    id: root

    property string queuedResponse: ""
    property bool queuedResponseReady: false
    property bool unlockAccepted: false
    property string statusText: "Enter your password to unlock"
    property bool statusIsError: false
    property string themeMode: settingsData.themeMode

    readonly property bool dark: themeMode === "dark"
        || (themeMode === "auto" && (clock.hours < 7 || clock.hours >= 19))
    readonly property color textColor: dark ? "#fff6ed" : "#2c2025"
    readonly property color mutedColor: dark ? "#cbbeb4" : "#705f66"
    readonly property color fallbackAccent: dark ? "#f0a94e" : "#c85f73"
    readonly property color fallbackSecondary: dark ? "#ed8591" : "#9461a8"
    readonly property color automaticAccent: chooseAccent(wallpaperColors.colors, fallbackAccent)
    readonly property color automaticSecondary: chooseSecondary(
        wallpaperColors.colors, automaticAccent, fallbackSecondary)
    readonly property color accentColor: validColor(settingsData.accentColor)
        ? settingsData.accentColor
        : automaticAccent
    readonly property color secondaryColor: validColor(settingsData.secondaryColor)
        ? settingsData.secondaryColor
        : automaticSecondary
    readonly property color panelColor: dark ? "#e8211c23" : "#f2fffaf7"
    readonly property color fieldColor: dark ? "#c829252c" : "#eaf4ebe9"
    readonly property color borderColor: dark ? "#46ffdfbf" : "#52674b55"
    readonly property string assetDir: Quickshell.env("PANCAKE_ASSET_DIR")
        || "/usr/share/pancake/shell/assets"
    readonly property url defaultWallpaper: "file://" + assetDir + (dark
        ? "/blossom-night.png"
        : "/blossom-day.jpg")
    readonly property string customWallpaper: wallpaperUrl(dark
        ? settingsData.nightWallpaper
        : settingsData.dayWallpaper)
    readonly property string displayName: Quickshell.env("USER")
        || Quickshell.env("LOGNAME")
        || "Pancake user"

    signal refocusRequested()

    function validColor(value): bool {
        return /^#[0-9a-fA-F]{6}$/.test(value)
    }

    function wallpaperUrl(path): string {
        const value = path.trim()
        if (!value.length)
            return ""
        return encodeURI(value.startsWith("file://") ? value : "file://" + value)
    }

    function luminance(color): real {
        return color.r * 0.2126 + color.g * 0.7152 + color.b * 0.0722
    }

    function saturation(color): real {
        const maximum = Math.max(color.r, color.g, color.b)
        const minimum = Math.min(color.r, color.g, color.b)
        return maximum === 0 ? 0 : (maximum - minimum) / maximum
    }

    function distance(first, second): real {
        return Math.abs(first.r - second.r)
            + Math.abs(first.g - second.g)
            + Math.abs(first.b - second.b)
    }

    function normalizeAccent(color): color {
        const light = luminance(color)
        if (light > 0.58)
            return Qt.darker(color, 1 + (light - 0.50) * 2.4)
        if (light < 0.26)
            return Qt.lighter(color, 1 + (0.34 - light) * 2.2)
        return color
    }

    function chooseAccent(colors, fallback): color {
        if (!colors || colors.length === 0)
            return fallback

        const target = dark ? 0.48 : 0.42
        let best = fallback
        let bestScore = -100
        for (let index = 0; index < colors.length; index += 1) {
            const candidate = colors[index]
            const light = luminance(candidate)
            const score = saturation(candidate) * 2.2 - Math.abs(light - target) * 1.5
            if (light > 0.12 && light < 0.88 && score > bestScore) {
                best = candidate
                bestScore = score
            }
        }
        return normalizeAccent(best)
    }

    function chooseSecondary(colors, primary, fallback): color {
        if (!colors || colors.length < 2)
            return fallback

        const target = dark ? 0.48 : 0.42
        let best = fallback
        let bestScore = -100
        for (let index = 0; index < colors.length; index += 1) {
            const candidate = colors[index]
            const separation = distance(candidate, primary)
            const light = luminance(candidate)
            const score = saturation(candidate) * 1.5
                + separation * 0.9
                - Math.abs(light - target)
            if (light > 0.12 && light < 0.88 && separation > 0.18 && score > bestScore) {
                best = candidate
                bestScore = score
            }
        }
        return normalizeAccent(best)
    }

    function fail(message): void {
        queuedResponse = ""
        queuedResponseReady = false
        statusText = message
        statusIsError = true
        refocusRequested()
    }

    function sendQueuedResponse(): void {
        if (!pam.responseRequired || !queuedResponseReady)
            return

        const response = queuedResponse
        queuedResponse = ""
        queuedResponseReady = false
        Qt.callLater(function() { pam.respond(response) })
    }

    function submit(response): void {
        if (pam.active) {
            if (pam.responseRequired) {
                statusText = "Checking…"
                statusIsError = false
                pam.respond(response)
            }
            return
        }

        queuedResponse = response
        queuedResponseReady = true
        statusText = "Checking…"
        statusIsError = false
        if (!pam.start())
            fail("Authentication could not start. Try again.")
    }

    Component.onCompleted: Quickshell.watchFiles = false

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    ColorQuantizer {
        id: wallpaperColors
        source: root.customWallpaper.length > 0
            ? root.customWallpaper
            : root.defaultWallpaper
        depth: 3
        rescaleSize: 64
    }

    FileView {
        id: settingsFile
        path: (Quickshell.env("XDG_CONFIG_HOME")
            || Quickshell.env("HOME") + "/.config") + "/pancake/settings.json"
        watchChanges: false
        printErrors: false

        JsonAdapter {
            id: settingsData
            property string themeMode: "auto"
            property bool clock24Hour: false
            property string accentColor: ""
            property string secondaryColor: ""
            property string dayWallpaper: ""
            property string nightWallpaper: ""
        }
    }

    PamContext {
        id: pam
        config: "pancake"

        onPamMessage: {
            if (message.length > 0) {
                root.statusText = message
                root.statusIsError = messageIsError
            }
            root.sendQueuedResponse()
        }

        onCompleted: result => {
            root.queuedResponse = ""
            root.queuedResponseReady = false
            if (result === PamResult.Success) {
                root.unlockAccepted = true
                sessionLock.locked = false
            } else if (result === PamResult.MaxTries) {
                root.fail("Too many attempts. Wait a moment, then try again.")
            } else if (result === PamResult.Error) {
                root.fail("Authentication service unavailable. Try again.")
            } else {
                root.fail("That password did not work. Try again.")
            }
        }

        onError: error => root.fail("Authentication service unavailable. Try again.")
    }

    WlSessionLock {
        id: sessionLock
        locked: true

        onSecureChanged: {
            if (root.unlockAccepted && !secure)
                Qt.quit()
        }

        WlSessionLockSurface {
            id: surface
            color: root.dark ? "#120e12" : "#eee3df"

            onVisibleChanged: {
                if (visible)
                    Qt.callLater(function() { password.forceActiveFocus() })
            }

            Connections {
                target: root
                function onRefocusRequested(): void {
                    password.text = ""
                    Qt.callLater(function() { password.forceActiveFocus() })
                }
            }

            Item {
                anchors.fill: parent

                Image {
                    anchors.fill: parent
                    source: root.defaultWallpaper
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                }

                Image {
                    anchors.fill: parent
                    source: root.customWallpaper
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
                    color: root.dark ? "#4f090b10" : "#30fff8f3"
                }

                Rectangle {
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                    }
                    height: parent.height * 0.42
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#00000000" }
                        GradientStop { position: 1; color: root.dark ? "#ba090b10" : "#9afff8f3" }
                    }
                }

                ColumnLayout {
                    anchors {
                        top: parent.top
                        horizontalCenter: parent.horizontalCenter
                        topMargin: Math.max(54, parent.height * 0.08)
                    }
                    spacing: -4

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: Qt.formatDateTime(clock.date, settingsData.clock24Hour ? "HH:mm" : "h:mm")
                        color: root.textColor
                        font.pixelSize: Math.min(92, Math.max(54, surface.width * 0.065))
                        font.weight: Font.Light
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: Qt.formatDateTime(clock.date, "dddd, MMMM d")
                        color: root.mutedColor
                        font.pixelSize: 17
                        font.weight: Font.Medium
                    }
                }

                Rectangle {
                    anchors {
                        horizontalCenter: parent.horizontalCenter
                        bottom: parent.bottom
                        bottomMargin: Math.max(62, parent.height * 0.09)
                    }
                    width: Math.min(410, parent.width - 40)
                    height: 238
                    radius: 30
                    color: root.panelColor
                    border.width: 1
                    border.color: root.borderColor

                    ColumnLayout {
                        anchors { fill: parent; margins: 24 }
                        spacing: 12

                        Rectangle {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: 58
                            Layout.preferredHeight: 58
                            radius: 29
                            gradient: Gradient {
                                GradientStop { position: 0; color: root.accentColor }
                                GradientStop { position: 1; color: root.secondaryColor }
                            }

                            Text {
                                anchors.centerIn: parent
                                text: root.displayName.slice(0, 1).toUpperCase()
                                color: "white"
                                font.pixelSize: 25
                                font.bold: true
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: root.displayName
                            color: root.textColor
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            font.pixelSize: 17
                            font.bold: true
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 46
                            radius: 15
                            color: root.fieldColor
                            border.width: password.activeFocus ? 2 : 1
                            border.color: password.activeFocus ? root.accentColor : root.borderColor

                            TextInput {
                                id: password
                                anchors { fill: parent; leftMargin: 15; rightMargin: 46 }
                                verticalAlignment: TextInput.AlignVCenter
                                color: root.textColor
                                selectionColor: root.accentColor
                                selectedTextColor: "white"
                                font.pixelSize: 15
                                echoMode: pam.responseRequired && pam.responseVisible
                                    ? TextInput.Normal
                                    : TextInput.Password
                                passwordCharacter: "•"
                                enabled: !pam.active || pam.responseRequired
                                inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                                onAccepted: {
                                    const response = text
                                    text = ""
                                    root.submit(response)
                                }
                            }

                            Text {
                                anchors {
                                    left: parent.left
                                    leftMargin: 15
                                    verticalCenter: parent.verticalCenter
                                }
                                visible: password.text.length === 0 && !password.activeFocus
                                text: pam.responseRequired && pam.message.length > 0
                                    ? pam.message
                                    : "Password"
                                color: root.mutedColor
                                font.pixelSize: 13
                            }

                            Rectangle {
                                anchors { right: parent.right; rightMargin: 7; verticalCenter: parent.verticalCenter }
                                width: 32
                                height: 32
                                radius: 11
                                color: submitMouse.containsMouse ? root.secondaryColor : root.accentColor

                                Text {
                                    anchors.centerIn: parent
                                    text: "→"
                                    color: "white"
                                    font.pixelSize: 18
                                    font.bold: true
                                }

                                MouseArea {
                                    id: submitMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        const response = password.text
                                        password.text = ""
                                        root.submit(response)
                                    }
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: root.statusText
                            color: root.statusIsError ? "#ef6b70" : root.mutedColor
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.Wrap
                            font.pixelSize: 11
                        }
                    }
                }

                Text {
                    anchors { left: parent.left; bottom: parent.bottom; margins: 20 }
                    text: sessionLock.secure ? "Pancake · Session secured" : "Pancake · Securing session…"
                    color: root.mutedColor
                    font.pixelSize: 10
                }

                MouseArea {
                    anchors.fill: parent
                    z: -1
                    onClicked: password.forceActiveFocus()
                }
            }
        }
    }
}
