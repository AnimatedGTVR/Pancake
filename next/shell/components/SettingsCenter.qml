import QtQuick
import QtQuick.Layouts
import Quickshell

PanelWindow {
    id: root

    required property var theme
    required property var settings
    required property var weather

    anchors { top: true; bottom: true; left: true; right: true }
    exclusiveZone: 0
    aboveWindows: true
    focusable: true
    visible: false
    color: root.theme.dark ? "#90090b10" : "#70fff8f3"
    property bool resetArmed: false
    property string draftLatitude: ""
    property string draftLongitude: ""
    property string draftLocation: ""
    property string draftAccent: ""
    property string draftSecondary: ""
    property string draftDayWallpaper: ""
    property string draftNightWallpaper: ""
    property string appearanceError: ""

    function open(): void {
        draftLatitude = settings.weatherLatitude
        draftLongitude = settings.weatherLongitude
        draftLocation = settings.weatherLocation
        draftAccent = settings.accentColor
        draftSecondary = settings.secondaryColor
        draftDayWallpaper = settings.dayWallpaper
        draftNightWallpaper = settings.nightWallpaper
        appearanceError = ""
        resetArmed = false
        visible = true
    }

    function close(): void {
        resetArmed = false
        visible = false
    }

    function toggle(): void { visible ? close() : open() }

    function saveWeather(): void {
        settings.weatherLatitude = draftLatitude.trim()
        settings.weatherLongitude = draftLongitude.trim()
        settings.weatherLocation = draftLocation.trim() || "Weather"
        weather.refresh()
    }

    function validColor(value): bool {
        return value === "" || /^#[0-9a-fA-F]{6}$/.test(value)
    }

    function validWallpaper(value): bool {
        return value === "" || value.startsWith("/") || value.startsWith("file:///")
    }

    function choosePalette(accent, secondary): void {
        draftAccent = accent
        draftSecondary = secondary
        settings.accentColor = accent
        settings.secondaryColor = secondary
        appearanceError = ""
    }

    function saveAppearance(): void {
        const accent = draftAccent.trim()
        const secondary = draftSecondary.trim()
        const day = draftDayWallpaper.trim()
        const night = draftNightWallpaper.trim()

        if (!validColor(accent) || !validColor(secondary)) {
            appearanceError = "Colors must use #RRGGBB format."
            return
        }
        if (!validWallpaper(day) || !validWallpaper(night)) {
            appearanceError = "Wallpaper paths must be absolute local paths."
            return
        }

        settings.accentColor = accent
        settings.secondaryColor = secondary
        settings.dayWallpaper = day
        settings.nightWallpaper = night
        appearanceError = "Appearance saved"
    }

    Shortcut { sequence: "Escape"; enabled: root.visible; onActivated: root.close() }
    MouseArea { anchors.fill: parent; onClicked: root.close() }

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(620, root.width - 40)
        height: Math.min(650, root.height - 70)
        radius: 26
        color: root.theme.panelStrong
        border.width: 1
        border.color: root.theme.border

        MouseArea { anchors.fill: parent; onClicked: mouse => mouse.accepted = true }

        Flickable {
            anchors { fill: parent; margins: 22 }
            contentHeight: settingsColumn.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: settingsColumn
                width: parent.width
                spacing: 15

                Text { text: "Pancake Settings"; color: root.theme.text; font.pixelSize: 22; font.bold: true }
                Text { text: "Appearance"; color: root.theme.muted; font.pixelSize: 11; font.bold: true }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Repeater {
                        model: ["auto", "light", "dark"]
                        Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 45
                            radius: 13
                            color: root.settings.themeMode === modelData ? root.theme.accent : root.theme.surface
                            Text { anchors.centerIn: parent; text: modelData.charAt(0).toUpperCase() + modelData.slice(1); color: root.settings.themeMode === modelData ? "white" : root.theme.text; font.pixelSize: 12; font.bold: true }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.settings.themeMode = modelData }
                        }
                    }
                }

                Text { text: "Accent palette"; color: root.theme.muted; font.pixelSize: 10; font.bold: true }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Repeater {
                        model: [
                            { name: "Dynamic", accent: "", secondary: "" },
                            { name: "Violet", accent: "#7566e8", secondary: "#a95fc4" },
                            { name: "Rose", accent: "#c85f73", secondary: "#9d5aa8" },
                            { name: "Mint", accent: "#348466", secondary: "#3979a8" },
                            { name: "Amber", accent: "#b86b22", secondary: "#b64f69" }
                        ]

                        Rectangle {
                            required property var modelData
                            readonly property bool selected: root.settings.accentColor === modelData.accent
                                && root.settings.secondaryColor === modelData.secondary
                            Layout.fillWidth: true
                            Layout.preferredHeight: 58
                            radius: 14
                            color: selected ? root.theme.surface : "transparent"
                            border.width: selected ? 2 : 1
                            border.color: selected ? root.theme.text : root.theme.border

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 4

                                Rectangle {
                                    Layout.alignment: Qt.AlignHCenter
                                    Layout.preferredWidth: 25
                                    Layout.preferredHeight: 25
                                    radius: 13
                                    gradient: Gradient {
                                        GradientStop { position: 0; color: modelData.accent || root.theme.automaticAccent }
                                        GradientStop { position: 1; color: modelData.secondary || root.theme.automaticSecondary }
                                    }
                                }

                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: modelData.name
                                    color: root.theme.text
                                    font.pixelSize: 9
                                    font.bold: true
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.choosePalette(modelData.accent, modelData.secondary)
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Repeater {
                        model: [
                            { label: "Primary color · #RRGGBB", field: "accent" },
                            { label: "Secondary color · #RRGGBB", field: "secondary" }
                        ]

                        Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 46
                            radius: 13
                            color: root.theme.surface

                            TextInput {
                                id: colorInput
                                anchors { fill: parent; leftMargin: 13; rightMargin: 13 }
                                verticalAlignment: TextInput.AlignVCenter
                                color: root.theme.text
                                selectionColor: root.theme.accent
                                font.pixelSize: 11
                                text: modelData.field === "accent" ? root.draftAccent : root.draftSecondary
                                onTextEdited: {
                                    if (modelData.field === "accent")
                                        root.draftAccent = text
                                    else
                                        root.draftSecondary = text
                                    root.appearanceError = ""
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: !colorInput.text.length
                                    text: modelData.label
                                    color: root.theme.muted
                                    font.pixelSize: 10
                                }
                            }
                        }
                    }
                }

                Text { text: "Wallpaper paths"; color: root.theme.muted; font.pixelSize: 10; font.bold: true }

                Repeater {
                    model: [
                        { label: "Day wallpaper · bundled default", field: "day" },
                        { label: "Night wallpaper · bundled default", field: "night" }
                    ]

                    Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 46
                        radius: 13
                        color: root.theme.surface

                        TextInput {
                            id: wallpaperInput
                            anchors { fill: parent; leftMargin: 13; rightMargin: 13 }
                            verticalAlignment: TextInput.AlignVCenter
                            color: root.theme.text
                            selectionColor: root.theme.accent
                            font.pixelSize: 11
                            text: modelData.field === "day" ? root.draftDayWallpaper : root.draftNightWallpaper
                            onTextEdited: {
                                if (modelData.field === "day")
                                    root.draftDayWallpaper = text
                                else
                                    root.draftNightWallpaper = text
                                root.appearanceError = ""
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: !wallpaperInput.text.length
                                text: modelData.label
                                color: root.theme.muted
                                font.pixelSize: 10
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    radius: 12
                    color: root.appearanceError && root.appearanceError !== "Appearance saved"
                        ? root.theme.secondary
                        : root.theme.accent

                    Text {
                        anchors.centerIn: parent
                        text: root.appearanceError || "Save custom appearance"
                        color: "white"
                        font.pixelSize: 11
                        font.bold: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.saveAppearance()
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 58
                    radius: 15
                    color: root.theme.surface
                    RowLayout {
                        anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Text { text: "Keep dock visible"; color: root.theme.text; font.pixelSize: 13; font.bold: true }
                            Text { text: "Disable automatic edge hiding"; color: root.theme.muted; font.pixelSize: 10 }
                        }
                        Text { text: root.settings.dockPinned ? "On" : "Off"; color: root.settings.dockPinned ? root.theme.accent : root.theme.muted; font.pixelSize: 12; font.bold: true }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.settings.dockPinned = !root.settings.dockPinned }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 58
                    radius: 15
                    color: root.theme.surface
                    RowLayout {
                        anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Text { text: "24-hour clock"; color: root.theme.text; font.pixelSize: 13; font.bold: true }
                            Text { text: root.settings.clock24Hour ? "Example: 21:30" : "Example: 9:30 PM"; color: root.theme.muted; font.pixelSize: 10 }
                        }
                        Text { text: root.settings.clock24Hour ? "24h" : "12h"; color: root.theme.accent; font.pixelSize: 12; font.bold: true }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.settings.clock24Hour = !root.settings.clock24Hour }
                }

                Text { text: "Workspaces"; color: root.theme.muted; font.pixelSize: 11; font.bold: true }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Repeater {
                        model: [
                            { value: "grid", label: "Grid", detail: "2 × 2 overview" },
                            { value: "horizontal", label: "Horizontal", detail: "Single workspace row" }
                        ]

                        Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 58
                            radius: 15
                            color: root.settings.workspaceLayout === modelData.value ? root.theme.accent : root.theme.surface

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 1
                                Text { Layout.alignment: Qt.AlignHCenter; text: modelData.label; color: root.settings.workspaceLayout === modelData.value ? "white" : root.theme.text; font.pixelSize: 12; font.bold: true }
                                Text { Layout.alignment: Qt.AlignHCenter; text: modelData.detail; color: root.settings.workspaceLayout === modelData.value ? "#ddffffff" : root.theme.muted; font.pixelSize: 9 }
                            }

                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.settings.workspaceLayout = modelData.value }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 58
                    radius: 15
                    color: root.theme.surface

                    RowLayout {
                        anchors { fill: parent; leftMargin: 14; rightMargin: 14 }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Text { text: "Live window previews"; color: root.theme.text; font.pixelSize: 13; font.bold: true }
                            Text { text: "Show compositor thumbnails in Overview"; color: root.theme.muted; font.pixelSize: 10 }
                        }

                        Text {
                            text: root.settings.windowPreviews ? "On" : "Off"
                            color: root.settings.windowPreviews ? root.theme.accent : root.theme.muted
                            font.pixelSize: 12
                            font.bold: true
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.settings.windowPreviews = !root.settings.windowPreviews
                    }
                }

                Text { text: "Weather"; color: root.theme.muted; font.pixelSize: 11; font.bold: true }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Repeater {
                        model: [
                            { label: "Latitude", field: "latitude" },
                            { label: "Longitude", field: "longitude" }
                        ]
                        Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 50
                            radius: 13
                            color: root.theme.surface
                            TextInput {
                                id: coordinateInput
                                anchors { fill: parent; leftMargin: 13; rightMargin: 13 }
                                verticalAlignment: TextInput.AlignVCenter
                                color: root.theme.text
                                font.pixelSize: 12
                                text: modelData.field === "latitude" ? root.draftLatitude : root.draftLongitude
                                onTextEdited: {
                                    if (modelData.field === "latitude")
                                        root.draftLatitude = text
                                    else
                                        root.draftLongitude = text
                                }
                                Text { anchors.verticalCenter: parent.verticalCenter; visible: !coordinateInput.text.length; text: modelData.label; color: root.theme.muted; font.pixelSize: 11 }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 50
                    radius: 13
                    color: root.theme.surface
                    TextInput {
                        id: weatherLocation
                        anchors { fill: parent; leftMargin: 13; rightMargin: 13 }
                        verticalAlignment: TextInput.AlignVCenter
                        color: root.theme.text
                        font.pixelSize: 12
                        text: root.draftLocation
                        onTextEdited: root.draftLocation = text
                        Text { anchors.verticalCenter: parent.verticalCenter; visible: !weatherLocation.text.length; text: "Location name"; color: root.theme.muted; font.pixelSize: 11 }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 12
                        color: root.theme.surface
                        Text { anchors.centerIn: parent; text: root.settings.weatherUnit === "celsius" ? "Celsius" : "Fahrenheit"; color: root.theme.text; font.pixelSize: 11; font.bold: true }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.settings.weatherUnit = root.settings.weatherUnit === "celsius" ? "fahrenheit" : "celsius" }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 12
                        color: root.theme.accent
                        Text { anchors.centerIn: parent; text: "Save weather"; color: "white"; font.pixelSize: 11; font.bold: true }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.saveWeather() }
                    }
                }

                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: root.theme.border }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    radius: 12
                    color: root.theme.surface
                    Text { anchors.centerIn: parent; text: "Run welcome tour again"; color: root.theme.text; font.pixelSize: 11; font.bold: true }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.close()
                            root.settings.onboardingComplete = false
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    radius: 12
                    color: root.resetArmed ? root.theme.secondary : root.theme.surface
                    Text { anchors.centerIn: parent; text: root.resetArmed ? "Click again to reset" : "Reset Pancake settings"; color: root.resetArmed ? "white" : root.theme.text; font.pixelSize: 11; font.bold: true }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.resetArmed) {
                                root.settings.reset()
                                root.open()
                            } else {
                                root.resetArmed = true
                            }
                        }
                    }
                }

                Text { Layout.fillWidth: true; text: root.settings.path; color: root.theme.muted; font.pixelSize: 9; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideMiddle }
            }
        }
    }
}
