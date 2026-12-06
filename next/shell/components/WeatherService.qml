import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    required property var settings
    readonly property string latitude: settings.weatherLatitude
    readonly property string longitude: settings.weatherLongitude
    readonly property string locationName: settings.weatherLocation
    readonly property string unit: settings.weatherUnit === "celsius" ? "celsius" : "fahrenheit"
    property real temperature: 0
    property int weatherCode: -1
    property string status: configured ? "Loading…" : "Set a location to enable weather"
    property bool available: false
    readonly property bool configured: latitude.length > 0 && longitude.length > 0
    readonly property string unitSymbol: unit === "celsius" ? "°C" : "°F"

    readonly property string symbol: {
        if (weatherCode === 0) return "☀"
        if (weatherCode <= 3) return "◑"
        if (weatherCode === 45 || weatherCode === 48) return "≋"
        if (weatherCode >= 51 && weatherCode <= 67) return "☂"
        if (weatherCode >= 71 && weatherCode <= 77) return "❄"
        if (weatherCode >= 80 && weatherCode <= 82) return "☂"
        if (weatherCode >= 85 && weatherCode <= 86) return "❄"
        if (weatherCode >= 95) return "ϟ"
        return "○"
    }

    readonly property string description: {
        if (weatherCode === 0) return "Clear sky"
        if (weatherCode === 1) return "Mostly clear"
        if (weatherCode === 2) return "Partly cloudy"
        if (weatherCode === 3) return "Overcast"
        if (weatherCode === 45 || weatherCode === 48) return "Fog"
        if (weatherCode >= 51 && weatherCode <= 57) return "Drizzle"
        if (weatherCode >= 61 && weatherCode <= 67) return "Rain"
        if (weatherCode >= 71 && weatherCode <= 77) return "Snow"
        if (weatherCode >= 80 && weatherCode <= 82) return "Rain showers"
        if (weatherCode >= 85 && weatherCode <= 86) return "Snow showers"
        if (weatherCode >= 95) return "Thunderstorm"
        return "Unavailable"
    }

    function refresh(): void {
        if (!configured || weatherProcess.running)
            return

        status = "Updating…"
        weatherProcess.command = [
            "curl", "-fsS", "--max-time", "8",
            "https://api.open-meteo.com/v1/forecast?latitude=" + latitude
                + "&longitude=" + longitude
                + "&current=temperature_2m,weather_code"
                + "&temperature_unit=" + unit
        ]
        weatherProcess.running = true
    }

    Process {
        id: weatherProcess

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const payload = JSON.parse(text)
                    if (payload.current) {
                        root.temperature = payload.current.temperature_2m
                        root.weatherCode = payload.current.weather_code
                        root.available = true
                        root.status = "Updated"
                    }
                } catch (error) {
                    root.available = false
                    root.status = "Weather data could not be read"
                }
            }
        }

        onExited: exitCode => {
            if (exitCode !== 0) {
                root.available = false
                root.status = "Weather service unavailable"
            }
        }
    }

    Timer {
        interval: 15 * 60 * 1000
        repeat: true
        running: root.configured
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
