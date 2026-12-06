import QtQuick
import Quickshell

Scope {
    id: root

    required property var settings
    readonly property string mode: settings.themeMode
    readonly property bool dark: mode === "dark" || (mode === "auto" && (clock.hours < 7 || clock.hours >= 19))
    readonly property string resolvedMode: dark ? "dark" : "light"

    function validColor(value): bool {
        return /^#[0-9a-fA-F]{6}$/.test(value)
    }

    function validWallpaperPath(value): bool {
        return value === "" || value.startsWith("/") || value.startsWith("file:///")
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

    readonly property color text: dark ? "#fff6ed" : "#2c2025"
    readonly property color muted: dark ? "#cbbeb4" : "#705f66"
    readonly property color fallbackAccent: dark ? "#f0a94e" : "#c85f73"
    readonly property color fallbackSecondary: dark ? "#ed8591" : "#9461a8"
    readonly property color automaticAccent: chooseAccent(wallpaperColors.colors, fallbackAccent)
    readonly property color automaticSecondary: chooseSecondary(
        wallpaperColors.colors, automaticAccent, fallbackSecondary)
    readonly property color accent: validColor(settings.accentColor)
        ? settings.accentColor
        : automaticAccent
    readonly property color secondary: validColor(settings.secondaryColor)
        ? settings.secondaryColor
        : automaticSecondary
    readonly property color success: dark ? "#55c67a" : "#318653"
    readonly property color panel: dark ? "#d820191b" : "#dffcf6f1"
    readonly property color panelStrong: dark ? "#f0211c23" : "#f7fffaf7"
    readonly property color surface: dark ? "#c829252c" : "#dff4ebe9"
    readonly property color overlay: dark ? "#d40d1018" : "#ccefe7e5"
    readonly property color border: dark ? "#30ffdfbf" : "#3b674b55"
    readonly property url defaultWallpaper: Qt.resolvedUrl(dark
        ? "../assets/blossom-night.png"
        : "../assets/blossom-day.jpg")
    readonly property string customWallpaper: wallpaperUrl(dark
        ? settings.nightWallpaper
        : settings.dayWallpaper)

    ColorQuantizer {
        id: wallpaperColors
        source: root.customWallpaper.length > 0
            ? root.customWallpaper
            : root.defaultWallpaper
        depth: 3
        rescaleSize: 64
    }

    function cycle(): void {
        if (mode === "auto")
            settings.themeMode = "light"
        else if (mode === "light")
            settings.themeMode = "dark"
        else
            settings.themeMode = "auto"
    }

    function setMode(nextMode): void {
        if (nextMode === "auto" || nextMode === "light" || nextMode === "dark")
            settings.themeMode = nextMode
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
