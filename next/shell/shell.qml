//@ pragma IconTheme Adwaita

import QtQuick
import Quickshell
import Quickshell.Io
import "components"

ShellRoot {
    id: root

    SettingsService {
        id: settings
    }

    BlossomTheme {
        id: theme
        settings: settings
    }

    WeatherService {
        id: weather
        settings: settings
    }

    NotificationService {
        id: notifications
    }

    CaptureService {
        id: capture
    }

    function toggleOverview(): void {
        commandPalette.close()
        controlCenter.close()
        dateCenter.close()
        notificationCenter.close()
        sessionMenu.close()
        settingsCenter.close()
        captureCenter.close()
        overview.toggle()
    }

    function toggleCommandPalette(): void {
        overview.close()
        controlCenter.close()
        dateCenter.close()
        notificationCenter.close()
        sessionMenu.close()
        settingsCenter.close()
        captureCenter.close()
        commandPalette.toggle()
    }

    function toggleDock(): void {
        settings.dockPinned = !settings.dockPinned
    }

    function cycleTheme(): void {
        theme.cycle()
    }

    function toggleWorkspaceLayout(): void {
        settings.workspaceLayout = settings.workspaceLayout === "horizontal" ? "grid" : "horizontal"
    }

    function toggleControlCenter(): void {
        overview.close()
        commandPalette.close()
        dateCenter.close()
        notificationCenter.close()
        sessionMenu.close()
        settingsCenter.close()
        captureCenter.close()
        controlCenter.toggle()
    }

    function toggleDateCenter(): void {
        overview.close()
        commandPalette.close()
        controlCenter.close()
        notificationCenter.close()
        sessionMenu.close()
        settingsCenter.close()
        captureCenter.close()
        dateCenter.toggle()
    }

    function toggleNotificationCenter(): void {
        overview.close()
        commandPalette.close()
        controlCenter.close()
        dateCenter.close()
        sessionMenu.close()
        settingsCenter.close()
        captureCenter.close()
        notificationCenter.toggle()
    }

    function toggleSessionMenu(): void {
        overview.close()
        commandPalette.close()
        controlCenter.close()
        dateCenter.close()
        notificationCenter.close()
        settingsCenter.close()
        captureCenter.close()
        sessionMenu.toggle()
    }

    function toggleSettings(): void {
        overview.close()
        commandPalette.close()
        controlCenter.close()
        dateCenter.close()
        notificationCenter.close()
        sessionMenu.close()
        captureCenter.close()
        settingsCenter.toggle()
    }

    function toggleCaptureCenter(): void {
        overview.close()
        commandPalette.close()
        controlCenter.close()
        dateCenter.close()
        notificationCenter.close()
        sessionMenu.close()
        settingsCenter.close()
        captureCenter.toggle()
    }

    function showWelcome(): void {
        overview.close()
        commandPalette.close()
        controlCenter.close()
        dateCenter.close()
        notificationCenter.close()
        sessionMenu.close()
        settingsCenter.close()
        captureCenter.close()
        settings.onboardingComplete = false
    }

    function lockScreen(): void {
        Quickshell.execDetached(["pancake-lock"])
    }

    IpcHandler {
        target: "shell"

        function toggleOverview(): void {
            root.toggleOverview()
        }

        function toggleCommandPalette(): void {
            root.toggleCommandPalette()
        }

        function toggleDock(): void {
            root.toggleDock()
        }

        function cycleTheme(): void {
            root.cycleTheme()
        }

        function setTheme(mode: string): void {
            theme.setMode(mode)
        }

        function setAccent(accent: string, secondary: string): void {
            const primaryColor = accent.trim()
            const secondaryColor = secondary.trim()
            if ((primaryColor === "" || theme.validColor(primaryColor))
                    && (secondaryColor === "" || theme.validColor(secondaryColor))) {
                settings.accentColor = primaryColor
                settings.secondaryColor = secondaryColor
            }
        }

        function setWallpapers(day: string, night: string): void {
            const dayPath = day.trim()
            const nightPath = night.trim()
            if (theme.validWallpaperPath(dayPath) && theme.validWallpaperPath(nightPath)) {
                settings.dayWallpaper = dayPath
                settings.nightWallpaper = nightPath
            }
        }

        function setDockPinned(pinned: bool): void {
            settings.dockPinned = pinned
        }

        function setClock24Hour(enabled: bool): void {
            settings.clock24Hour = enabled
        }

        function setWorkspaceLayout(layout: string): void {
            settings.workspaceLayout = layout === "horizontal" ? "horizontal" : "grid"
        }

        function setWindowPreviews(enabled: bool): void {
            settings.windowPreviews = enabled
        }

        function toggleWorkspaceLayout(): void {
            root.toggleWorkspaceLayout()
        }

        function setWeather(latitude: string, longitude: string, location: string, unit: string): void {
            settings.weatherLatitude = latitude
            settings.weatherLongitude = longitude
            settings.weatherLocation = location
            settings.weatherUnit = unit === "celsius" ? "celsius" : "fahrenheit"
            weather.refresh()
        }

        function resetSettings(): void {
            settings.reset()
        }

        function showWelcome(): void {
            root.showWelcome()
        }

        function toggleSettings(): void {
            root.toggleSettings()
        }

        function toggleCaptureCenter(): void {
            root.toggleCaptureCenter()
        }

        function screenshotRegion(): void {
            Quickshell.execDetached(["pancake-screenshot", "region"])
        }

        function screenshotScreen(): void {
            Quickshell.execDetached(["pancake-screenshot", "screen"])
        }

        function toggleControlCenter(): void {
            root.toggleControlCenter()
        }

        function toggleDateCenter(): void {
            root.toggleDateCenter()
        }

        function toggleNotificationCenter(): void {
            root.toggleNotificationCenter()
        }

        function toggleSessionMenu(): void {
            root.toggleSessionMenu()
        }

        function lockScreen(): void {
            root.lockScreen()
        }
    }

    Variants {
        model: Quickshell.screens

        Wallpaper {
            required property var modelData
            screen: modelData
            theme: theme
        }
    }

    Overview {
        id: overview
        theme: theme
        settings: settings
        onCommandPaletteRequested: root.toggleCommandPalette()
    }

    CommandPalette {
        id: commandPalette
        theme: theme
        onOverviewRequested: root.toggleOverview()
        onSettingsRequested: root.toggleSettings()
        onCaptureRequested: root.toggleCaptureCenter()
        onWorkspaceLayoutRequested: root.toggleWorkspaceLayout()
        onWelcomeRequested: root.showWelcome()
    }

    ControlCenter {
        id: controlCenter
        theme: theme
    }

    DateCenter {
        id: dateCenter
        theme: theme
        weather: weather
        settings: settings
    }

    NotificationCenter {
        id: notificationCenter
        theme: theme
        notifications: notifications
    }

    SessionMenu {
        id: sessionMenu
        theme: theme
    }

    SettingsCenter {
        id: settingsCenter
        theme: theme
        settings: settings
        weather: weather
    }

    CaptureCenter {
        id: captureCenter
        theme: theme
        capture: capture
    }

    WelcomeCenter {
        theme: theme
        settings: settings
    }

    NotificationToasts {
        theme: theme
        notifications: notifications
    }

    Variants {
        model: Quickshell.screens

        TopBar {
            required property var modelData
            screen: modelData
            theme: theme
            weather: weather
            notifications: notifications
            settings: settings
            capture: capture
            onOverviewRequested: root.toggleOverview()
            onCommandPaletteRequested: root.toggleCommandPalette()
            onControlCenterRequested: root.toggleControlCenter()
            onDateCenterRequested: root.toggleDateCenter()
            onNotificationCenterRequested: root.toggleNotificationCenter()
            onSessionMenuRequested: root.toggleSessionMenu()
            onCaptureRequested: root.toggleCaptureCenter()
        }
    }

    Variants {
        model: Quickshell.screens

        Dock {
            required property var modelData
            screen: modelData
            theme: theme
            forcedOpen: settings.dockPinned
            onSettingsRequested: root.toggleSettings()
        }
    }
}

