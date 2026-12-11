pragma Singleton
import Quickshell
import QtQuick

// Nerd Font (Material Design Icons) glyphs. The only place codepoints live.
Singleton {
    readonly property string volumeHigh: "\uDB81\uDD7E"
    readonly property string volumeMedium: "\uDB81\uDD80"
    readonly property string volumeLow: "\uDB81\uDD7F"
    readonly property string volumeOff: "\uDB81\uDD81"
    readonly property string bell: "\uDB80\uDC9A"
    readonly property string bellOff: "\uDB80\uDC9B"
    readonly property string play: "\uDB81\uDC0A"
    readonly property string pause: "\uDB80\uDFE4"
    readonly property string next: "\uDB81\uDCAD"
    readonly property string previous: "\uDB81\uDCAE"
    readonly property string musicNote: "\uDB80\uDF87"
    readonly property string chevronLeft: "\uDB80\uDD41"
    readonly property string chevronRight: "\uDB80\uDD42"
    readonly property string close: "\uDB80\uDD56"
    readonly property string wSunny: "\uDB81\uDD99"
    readonly property string wNight: "\uDB81\uDD94"
    readonly property string wPartlyDay: "\uDB81\uDD95"
    readonly property string wPartlyNight: "\uDB83\uDF31"
    readonly property string wCloudy: "\uDB81\uDD90"
    readonly property string wFog: "\uDB81\uDD91"
    readonly property string wRainy: "\uDB81\uDD97"
    readonly property string wPouring: "\uDB81\uDD96"
    readonly property string wSnowy: "\uDB81\uDD98"
    readonly property string wLightning: "\uDB81\uDD93"
    readonly property string wStorm: "\uDB81\uDE7E"
    readonly property string wUnknown: "\uDB81\uDD90"

    // WMO weather code -> glyph
    function weather(code, isDay) {
        switch (code) {
        case 0:  return isDay ? wSunny : wNight
        case 1:
        case 2:  return isDay ? wPartlyDay : wPartlyNight
        case 3:  return wCloudy
        case 45:
        case 48: return wFog
        case 51: case 53: case 55: case 56: case 57:
        case 61: case 63: case 66: case 67:
        case 80: case 81: return wRainy
        case 65: case 82: return wPouring
        case 71: case 73: case 75: case 77:
        case 85: case 86: return wSnowy
        case 95: return wLightning
        case 96: case 99: return wStorm
        default: return wUnknown
        }
    }

    function volume(level, muted) {
        if (muted || level <= 0.001) return volumeOff
        if (level < 0.34) return volumeLow
        if (level < 0.67) return volumeMedium
        return volumeHigh
    }
}
