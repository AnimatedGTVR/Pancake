import QtQuick
import QtQuick.Layouts
import Quickshell

PanelWindow {
    id: root

    required property var theme
    required property var weather
    required property var settings

    anchors { top: true; bottom: true; left: true; right: true }
    exclusiveZone: 0
    aboveWindows: true
    focusable: true
    visible: false
    color: "transparent"
    property date displayedMonth: new Date(clock.date.getFullYear(), clock.date.getMonth(), 1)

    function open(): void {
        displayedMonth = new Date(clock.date.getFullYear(), clock.date.getMonth(), 1)
        visible = true
        weather.refresh()
    }
    function close(): void { visible = false }
    function toggle(): void { visible ? close() : open() }
    function firstWeekday(): int { return (displayedMonth.getDay() + 6) % 7 }
    function daysInMonth(): int { return new Date(displayedMonth.getFullYear(), displayedMonth.getMonth() + 1, 0).getDate() }
    function dayForCell(index): int { return index - firstWeekday() + 1 }
    function moveMonth(offset): void { displayedMonth = new Date(displayedMonth.getFullYear(), displayedMonth.getMonth() + offset, 1) }

    SystemClock { id: clock; precision: SystemClock.Minutes }
    Shortcut { sequence: "Escape"; enabled: root.visible; onActivated: root.close() }
    MouseArea { anchors.fill: parent; onClicked: root.close() }

    Rectangle {
        anchors { top: parent.top; horizontalCenter: parent.horizontalCenter; topMargin: 72 }
        width: Math.min(430, root.width - 32)
        height: 500
        radius: 24
        color: root.theme.panelStrong
        border.width: 1
        border.color: root.theme.border

        MouseArea { anchors.fill: parent; onClicked: mouse => mouse.accepted = true }

        ColumnLayout {
            anchors { fill: parent; margins: 19 }
            spacing: 14

            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    Text { text: Qt.formatDateTime(clock.date, "dddd"); color: root.theme.text; font.pixelSize: 24; font.bold: true }
                    Text { text: Qt.formatDateTime(clock.date, "MMMM d, yyyy"); color: root.theme.muted; font.pixelSize: 12 }
                }
                Text { text: Qt.formatDateTime(clock.date, root.settings.clock24Hour ? "HH:mm" : "h:mm AP"); color: root.theme.accent; font.pixelSize: 18; font.bold: true }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 76
                radius: 16
                color: root.theme.surface
                RowLayout {
                    anchors { fill: parent; leftMargin: 15; rightMargin: 15 }
                    Text { text: root.weather.available ? root.weather.symbol : "○"; color: root.theme.accent; font.pixelSize: 28 }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Text { text: root.weather.locationName; color: root.theme.text; font.pixelSize: 13; font.bold: true }
                        Text { text: root.weather.available ? root.weather.description : root.weather.status; color: root.theme.muted; font.pixelSize: 10 }
                    }
                    Text { text: root.weather.available ? Math.round(root.weather.temperature) + root.weather.unitSymbol : "—"; color: root.theme.text; font.pixelSize: 24; font.bold: true }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Text { Layout.fillWidth: true; text: Qt.formatDateTime(root.displayedMonth, "MMMM yyyy"); color: root.theme.text; font.pixelSize: 15; font.bold: true }
                Text { text: "‹"; color: root.theme.text; font.pixelSize: 24; MouseArea { anchors.fill: parent; anchors.margins: -9; cursorShape: Qt.PointingHandCursor; onClicked: root.moveMonth(-1) } }
                Item { Layout.preferredWidth: 15 }
                Text { text: "›"; color: root.theme.text; font.pixelSize: 24; MouseArea { anchors.fill: parent; anchors.margins: -9; cursorShape: Qt.PointingHandCursor; onClicked: root.moveMonth(1) } }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 7
                rowSpacing: 4
                columnSpacing: 4

                Repeater {
                    model: ["M", "T", "W", "T", "F", "S", "S"]
                    Text {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 22
                        text: modelData
                        color: root.theme.muted
                        font.pixelSize: 10
                        horizontalAlignment: Text.AlignHCenter
                    }
                }

                Repeater {
                    model: 42
                    Rectangle {
                        required property int index
                        readonly property int day: root.dayForCell(index)
                        readonly property bool valid: day > 0 && day <= root.daysInMonth()
                        readonly property bool today: valid && day === clock.date.getDate()
                            && root.displayedMonth.getMonth() === clock.date.getMonth()
                            && root.displayedMonth.getFullYear() === clock.date.getFullYear()
                        Layout.fillWidth: true
                        Layout.preferredHeight: 34
                        radius: 10
                        color: today ? root.theme.accent : "transparent"
                        Text { anchors.centerIn: parent; text: parent.valid ? parent.day : ""; color: parent.today ? "white" : root.theme.text; font.pixelSize: 11; font.bold: parent.today }
                    }
                }
            }

            Item { Layout.fillHeight: true }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: root.weather.configured ? "Weather refreshes every 15 minutes" : "Set PANCAKE_WEATHER_LAT and PANCAKE_WEATHER_LON"
                color: root.theme.muted
                font.pixelSize: 10
            }
        }
    }
}
