pragma Singleton
import Quickshell

// Which island is open, and on which monitor. Only one island is open at a time.
Singleton {
    id: root

    property string island: ""      // "media" | "calendar" | "notifications" | ""
    property string screen: ""
    property bool toastOpen: false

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
