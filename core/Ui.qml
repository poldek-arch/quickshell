pragma Singleton
import Quickshell

// Which island is open, and on which monitor. Only one island is open at a time.
Singleton {
    id: root

    property string island: ""      // "media" | "calendar" | "notifications" | ""
    property string screen: ""
    property bool toastOpen: false

    // The one monitor that shows toasts, so a notification is never shown twice.
    readonly property string toastScreen: {
        const list = Quickshell.screens
        for (let i = 0; i < list.length; i++)
            if (list[i].name === Config.toastMonitor) return list[i].name
        return list.length > 0 ? list[0].name : ""
    }

    function isOpen(name, screenName) {
        return island === name && screen === screenName
    }

    function toggle(name, screenName) {
        toastOpen = false
        if (isOpen(name, screenName)) {
            island = ""
        } else {
            island = name
            screen = screenName
        }
    }

    function close() { island = "" }
}
