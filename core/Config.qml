pragma Singleton
import Quickshell

// User-facing settings. Everything you are likely to want to change lives here.
Singleton {
    // ---------------------------------------------------------------- location
    // How the weather location is found:
    //   "geoclue" – system location service (needs `geoclue`, see README)
    //   "ip"      – approximate, from your IP address via ipwho.is (your IP is sent to them)
    //   "manual"  – use manualCity / manualLatitude+manualLongitude below
    // If the chosen method fails, the shell tries: manual settings -> last known
    // location -> IP lookup (only when ipFallback is true).
    readonly property string locationSource: "geoclue"

    readonly property string manualCity: "Nowa Sarzyna"             // e.g. "Berlin" (only the name is sent, to Open-Meteo geocoding)
    readonly property var manualLatitude: null          // e.g. 52.52  (takes priority over manualCity)
    readonly property var manualLongitude: null         // e.g. 13.405
    readonly property string manualName: ""             // optional label shown above the weather

    readonly property bool ipFallback: false            // allow the IP lookup when nothing else works
    readonly property bool reverseGeocode: false        // look up a city name for GeoClue / IP fixes
                                                        // (sends the rounded coordinates to bigdatacloud.net)
    readonly property int locationCacheHours: 24        // how long a GeoClue / IP fix is reused

    // ----------------------------------------------------------------- weather
    readonly property string weatherUnits: "metric"     // "metric" (°C) | "imperial" (°F)
    readonly property int weatherRefreshMinutes: 30
    readonly property int weatherRetryMinutes: 5        // retry interval after a failed request

    // ------------------------------------------------------------- date & time
    readonly property string locale: "en_US"            // day / month names
    readonly property int firstDayOfWeek: 1             // 0 = Sunday, 1 = Monday
    readonly property string timeFormat: "HH:mm"

    // --------------------------------------------------------------- behaviour
    readonly property real volumeStep: 0.05             // scroll step on the bell
    readonly property int toastSeconds: 5
    readonly property string toastMonitor: ""           // monitor name for toasts ("" = first monitor)
    readonly property int mediaMaxWidth: 300            // widest the player capsule may grow
    readonly property real animationSpeed: 1.0          // 1 = default, 2 = twice as fast, 0.5 = slower
}
