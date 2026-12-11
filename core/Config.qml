pragma Singleton
import Quickshell

// User-facing settings. Everything you are likely to want to change lives here.
Singleton {
    // --- weather (Open-Meteo, no API key) ---
    readonly property string weatherName: "Warsaw"
    readonly property real weatherLatitude: 52.2297
    readonly property real weatherLongitude: 21.0122
    readonly property string weatherUnits: "metric"     // "metric" (°C) | "imperial" (°F)
    readonly property int weatherRefreshMinutes: 30
    readonly property int weatherRetryMinutes: 5        // retry interval after a failed request

    // --- date & time ---
    readonly property string locale: "en_US"            // day / month names
    readonly property int firstDayOfWeek: 1             // 0 = Sunday, 1 = Monday
    readonly property string timeFormat: "HH:mm"

    // --- behaviour ---
    readonly property real volumeStep: 0.05             // scroll step on the bell
    readonly property int toastSeconds: 5
    readonly property int mediaMaxWidth: 300            // widest the player capsule may grow
}
