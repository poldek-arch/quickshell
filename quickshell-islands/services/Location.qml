pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.core

// Where to get the weather for. One lookup at startup (skipped while a cached
// fix is fresh), never continuous tracking. Coordinates are rounded to 0.01°
// (~1 km) before they are stored or sent anywhere.
//
// Order of attempts follows Config.locationSource, see core/Config.qml.
Singleton {
    id: root

    // "locating" | "ready" | "unavailable"
    property string status: "locating"
    property string name: ""
    property string via: ""          // "geoclue" | "ip" | "manual" | "cache"
    property string message: ""      // reason, when unavailable
    property real latitude: 0
    property real longitude: 0
    // changes exactly once per new location; consumers refresh on it
    property string key: ""

    readonly property bool ready: status === "ready"

    property var cached: null        // last saved fix, or null
    property var chain: []
    property var _xhr: null

    // ------------------------------------------------------------ results

    function round2(v) { return Math.round(Number(v) * 100) / 100 }

    function accept(lat, lon, label, how, city) {
        const la = round2(lat)
        const lo = round2(lon)
        latitude = la
        longitude = lo
        name = label
        via = how
        message = ""
        status = "ready"
        key = la + "," + lo

        if (how !== "cache" && !(how === "manual" && !city)) {
            const fix = { via: how, lat: la, lon: lo, name: label, city: city || "", at: Date.now() }
            cached = fix
            file.setText(JSON.stringify(fix))
        }
    }

    function fail(reason) {
        status = "unavailable"
        message = reason || "Location unavailable"
        key = ""
    }

    // ------------------------------------------------------------- chain

    function advance(reason) {
        if (chain.length === 0) {
            fail(reason)
            return
        }
        const step = chain[0]
        chain = chain.slice(1)
        step(reason)
    }

    function begin() {
        const src = Config.locationSource
        if (src === "manual")
            chain = [stepManual]
        else if (src === "ip")
            chain = [stepFresh, stepIp, stepManual, stepStale]
        else
            chain = [stepFresh, stepGeoclue, stepManual, stepStale, stepIp]
        advance("")
    }

    function manualConfigured() {
        return (Config.manualLatitude !== null && Config.manualLongitude !== null)
            || Config.manualCity !== ""
    }

    function stepFresh(reason) {
        const c = cached
        const ttl = Config.locationCacheHours * 3600000
        if (c && c.via === Config.locationSource && Date.now() - c.at < ttl)
            accept(c.lat, c.lon, c.name, "cache")
        else
            advance(reason)
    }

    function stepStale(reason) {
        if (cached && cached.via !== "manual")
            accept(cached.lat, cached.lon, cached.name, "cache")
        else
            advance(reason)
    }

    function stepManual(reason) {
        if (Config.manualLatitude !== null && Config.manualLongitude !== null) {
            const label = Config.manualName !== "" ? Config.manualName
                        : Config.manualCity !== "" ? Config.manualCity : "Custom location"
            accept(Config.manualLatitude, Config.manualLongitude, label, "manual")
            return
        }
        if (Config.manualCity === "") {
            advance(Config.locationSource === "manual"
                    ? "Set manualCity or manualLatitude / manualLongitude in core/Config.qml"
                    : reason)
            return
        }
        const c = cached
        if (c && c.via === "manual" && c.city === Config.manualCity) {
            accept(c.lat, c.lon, c.name, "manual", c.city)
            return
        }
        request("https://geocoding-api.open-meteo.com/v1/search?count=1&language=en&name="
                + encodeURIComponent(Config.manualCity),
            json => {
                const r = json.results && json.results[0]
                if (!r) {
                    advance("City not found: " + Config.manualCity)
                    return
                }
                const label = Config.manualName !== "" ? Config.manualName : r.name
                accept(r.latitude, r.longitude, label, "manual", Config.manualCity)
            },
            () => advance("Could not look up " + Config.manualCity))
    }

    function stepGeoclue(reason) {
        geoclue.running = true
    }

    function stepIp(reason) {
        if (Config.locationSource !== "ip" && !Config.ipFallback) {
            advance(reason)
            return
        }
        request("https://ipwho.is/",
            json => {
                if (json.success === false || json.latitude === undefined) {
                    advance("IP lookup failed")
                    return
                }
                named(json.latitude, json.longitude, json.city || "", "ip")
            },
            () => advance("IP lookup failed"))
    }

    // Name a fix: the provider's own city if it gave one, an optional reverse
    // lookup (opt-in), or a neutral label.
    function named(lat, lon, city, how) {
        if (city !== "") {
            accept(lat, lon, city, how)
            return
        }
        if (!Config.reverseGeocode) {
            accept(lat, lon, "Current location", how)
            return
        }
        request("https://api.bigdatacloud.net/data/reverse-geocode-client?localityLanguage=en"
                + "&latitude=" + round2(lat) + "&longitude=" + round2(lon),
            json => accept(lat, lon, json.city || json.locality || "Current location", how),
            () => accept(lat, lon, "Current location", how))
    }

    // ---------------------------------------------------------- GeoClue

    function geoclueDone(text) {
        if (text.indexOf("MISSING") >= 0) {
            advance("GeoClue demo agent not found. Install geoclue (see README)")
            return
        }
        const la = /Latitude:\s+(-?\d+(?:[.,]\d+)?)/.exec(text)
        const lo = /Longitude:\s+(-?\d+(?:[.,]\d+)?)/.exec(text)
        if (!la || !lo) {
            advance("GeoClue returned no location. Check authorization (see README)")
            return
        }
        named(parseFloat(la[1].replace(",", ".")), parseFloat(lo[1].replace(",", ".")), "", "geoclue")
    }

    // City-level accuracy (-a 4) and a hard timeout; the demo client exits after one fix.
    Process {
        id: geoclue
        command: ["sh", "-c",
            "for p in /usr/lib/geoclue-2.0/demos/where-am-i /usr/libexec/geoclue-2.0/demos/where-am-i "
            + "/usr/lib/geoclue/demos/where-am-i; do [ -x \"$p\" ] && exec \"$p\" -t 20 -a 4; done; echo MISSING"]
        stdout: StdioCollector {
            onStreamFinished: root.geoclueDone(text)
        }
    }

    // ------------------------------------------------------------ network

    function request(url, ok, err) {
        const xhr = new XMLHttpRequest()
        _xhr = xhr
        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE || xhr !== root._xhr)
                return
            root._xhr = null
            watchdog.stop()
            if (xhr.status === 200) {
                try {
                    ok(JSON.parse(xhr.responseText))
                    return
                } catch (e) {
                    console.warn("Location: bad response:", e)
                }
            }
            err()
        }
        xhr.open("GET", url)
        xhr.send()
        watchdog.restart()
    }

    Timer {
        id: watchdog
        interval: 15000
        onTriggered: {
            const x = root._xhr
            root._xhr = null
            if (x) x.abort()
            root.advance("Location request timed out")
        }
    }

    // -------------------------------------------------------------- cache

    FileView {
        id: file
        path: Quickshell.cachePath("location.json")
        onLoaded: {
            try { root.cached = JSON.parse(text()) } catch (e) { root.cached = null }
            root.begin()
        }
        onLoadFailed: {
            root.cached = null
            root.begin()
        }
        onSaveFailed: console.warn("Location: could not write cache")
    }
}
