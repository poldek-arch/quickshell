pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.core

// Weather from Open-Meteo (free, no key) for the place Location resolved.
// One request per refresh interval, cached on disk so a restart does not hit
// the network again. Only rounded coordinates leave the machine.
Singleton {
    id: root

    property var data: null          // parsed forecast, see apply()
    property real updatedAt: 0       // ms epoch of the data in `data`
    property bool loading: false
    property bool failed: false      // last request failed (data may still be shown)

    readonly property bool hasData: data !== null
    readonly property string cacheKey: Location.key + "," + Config.weatherUnits

    // what to show instead of a forecast, "" when there is one
    readonly property string placeholder: {
        if (hasData) return ""
        if (Location.status === "unavailable") return Location.message
        if (Location.status === "locating") return "Locating…"
        return failed ? "Weather unavailable" : "Loading weather…"
    }

    property var _xhr: null

    function describe(code) {
        switch (code) {
        case 0:  return "Clear sky"
        case 1:  return "Mostly clear"
        case 2:  return "Partly cloudy"
        case 3:  return "Overcast"
        case 45: case 48: return "Fog"
        case 51: case 53: case 55: return "Drizzle"
        case 56: case 57: return "Freezing drizzle"
        case 61: return "Light rain"
        case 63: return "Rain"
        case 65: return "Heavy rain"
        case 66: case 67: return "Freezing rain"
        case 71: return "Light snow"
        case 73: return "Snow"
        case 75: return "Heavy snow"
        case 77: return "Snow grains"
        case 80: case 81: return "Rain showers"
        case 82: return "Violent showers"
        case 85: case 86: return "Snow showers"
        case 95: return "Thunderstorm"
        case 96: case 99: return "Thunderstorm, hail"
        default: return "Unknown"
        }
    }

    function degrees(v) {
        return Math.round(v) + "°"
    }

    // "5 min ago" style label for the age of the data.
    function ageText(now) {
        if (!updatedAt) return ""
        const m = Math.max(0, Math.round((now - updatedAt) / 60000))
        if (m < 1) return "just now"
        if (m < 60) return m + " min ago"
        const h = Math.round(m / 60)
        if (h < 24) return h + " h ago"
        return Math.round(h / 24) + " d ago"
    }

    function apply(json) {
        const c = json.current
        const h = json.hourly
        const d = json.daily

        const hourKey = c.time.slice(0, 13)
        let start = h.time.findIndex(t => t.slice(0, 13) === hourKey)
        if (start < 0) start = 0

        // next five slots, two hours apart
        const hours = []
        for (let k = 1; k <= 5; k++) {
            const i = start + k * 2
            if (i >= h.time.length) break
            hours.push({
                label: h.time[i].slice(11, 16),
                temp: h.temperature_2m[i],
                code: h.weather_code[i],
                isDay: h.is_day[i] === 1
            })
        }

        data = {
            temp: c.temperature_2m,
            feels: c.apparent_temperature,
            code: c.weather_code,
            isDay: c.is_day === 1,
            high: d.temperature_2m_max[0],
            low: d.temperature_2m_min[0],
            hours: hours
        }
    }

    function refresh() {
        if (loading || !Location.ready) return
        loading = true

        const url = "https://api.open-meteo.com/v1/forecast"
            + "?latitude=" + Location.latitude
            + "&longitude=" + Location.longitude
            + "&current=temperature_2m,apparent_temperature,weather_code,is_day"
            + "&hourly=temperature_2m,weather_code,is_day"
            + "&daily=temperature_2m_max,temperature_2m_min"
            + "&forecast_days=2&timezone=auto"
            + "&temperature_unit=" + (Config.weatherUnits === "imperial" ? "fahrenheit" : "celsius")

        const xhr = new XMLHttpRequest()
        const forKey = cacheKey
        _xhr = xhr

        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE || xhr !== root._xhr)
                return
            root._xhr = null
            watchdog.stop()
            root.loading = false

            if (xhr.status === 200) {
                try {
                    root.apply(JSON.parse(xhr.responseText))
                    root.updatedAt = Date.now()
                    root.failed = false
                    cache.setText(JSON.stringify({
                        key: forKey,
                        updatedAt: root.updatedAt,
                        data: root.data
                    }))
                    return
                } catch (e) {
                    console.warn("Weather: bad response:", e)
                }
            }
            root.failed = true
        }

        xhr.open("GET", url)
        xhr.send()
        watchdog.restart()
    }

    function restore(text) {
        if (!Location.ready) return
        try {
            const c = JSON.parse(text)
            if (c.key !== cacheKey || !c.data) {
                refresh()
                return
            }
            data = c.data
            updatedAt = c.updatedAt
            if (Date.now() - updatedAt > Config.weatherRefreshMinutes * 60000)
                refresh()
        } catch (e) {
            refresh()
        }
    }

    function abortRequest() {
        const x = _xhr
        _xhr = null
        watchdog.stop()
        loading = false
        if (x) x.abort()
    }

    // A new location invalidates everything shown so far.
    Connections {
        target: Location
        function onKeyChanged() {
            root.abortRequest()
            root.data = null
            root.updatedAt = 0
            root.failed = false
            if (Location.ready)
                cache.reload()
        }
    }

    FileView {
        id: cache
        path: Quickshell.cachePath("weather.json")
        onLoaded: root.restore(text())
        onLoadFailed: root.refresh()
        onSaveFailed: console.warn("Weather: could not write cache")
    }

    Timer {
        interval: (root.failed ? Config.weatherRetryMinutes : Config.weatherRefreshMinutes) * 60000
        repeat: true
        running: Location.ready
        onTriggered: root.refresh()
    }

    // aborts a request that never completes
    Timer {
        id: watchdog
        interval: 20000
        onTriggered: {
            root.abortRequest()
            root.failed = true
        }
    }
}
