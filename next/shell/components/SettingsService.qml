import Quickshell
import Quickshell.Io

Scope {
    id: root

    readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME")
        || Quickshell.env("HOME") + "/.config"
    readonly property string path: configHome + "/pancake/settings.json"
    readonly property bool ready: settingsFile.loaded

    property alias themeMode: data.themeMode
    property alias accentColor: data.accentColor
    property alias secondaryColor: data.secondaryColor
    property alias dayWallpaper: data.dayWallpaper
    property alias nightWallpaper: data.nightWallpaper
    property alias dockPinned: data.dockPinned
    property alias clock24Hour: data.clock24Hour
    property alias workspaceLayout: data.workspaceLayout
    property alias windowPreviews: data.windowPreviews
    property alias onboardingComplete: data.onboardingComplete
    property alias weatherLatitude: data.weatherLatitude
    property alias weatherLongitude: data.weatherLongitude
    property alias weatherLocation: data.weatherLocation
    property alias weatherUnit: data.weatherUnit

    function reset(): void {
        data.themeMode = "auto"
        data.accentColor = ""
        data.secondaryColor = ""
        data.dayWallpaper = ""
        data.nightWallpaper = ""
        data.dockPinned = false
        data.clock24Hour = false
        data.workspaceLayout = "grid"
        data.windowPreviews = true
        data.weatherLatitude = Quickshell.env("PANCAKE_WEATHER_LAT")
        data.weatherLongitude = Quickshell.env("PANCAKE_WEATHER_LON")
        data.weatherLocation = Quickshell.env("PANCAKE_WEATHER_LOCATION") || "Weather"
        data.weatherUnit = Quickshell.env("PANCAKE_WEATHER_UNIT") === "celsius" ? "celsius" : "fahrenheit"
    }

    FileView {
        id: settingsFile
        path: root.path
        watchChanges: true
        atomicWrites: true
        printErrors: false

        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onSaved: {
            if (!loaded)
                reload()
        }
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter()
        }

        JsonAdapter {
            id: data
            property string themeMode: "auto"
            property string accentColor: ""
            property string secondaryColor: ""
            property string dayWallpaper: ""
            property string nightWallpaper: ""
            property bool dockPinned: false
            property bool clock24Hour: false
            property string workspaceLayout: "grid"
            property bool windowPreviews: true
            property bool onboardingComplete: false
            property string weatherLatitude: Quickshell.env("PANCAKE_WEATHER_LAT")
            property string weatherLongitude: Quickshell.env("PANCAKE_WEATHER_LON")
            property string weatherLocation: Quickshell.env("PANCAKE_WEATHER_LOCATION") || "Weather"
            property string weatherUnit: Quickshell.env("PANCAKE_WEATHER_UNIT") === "celsius" ? "celsius" : "fahrenheit"
        }
    }
}
