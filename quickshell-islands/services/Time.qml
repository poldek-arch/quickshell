pragma Singleton
import Quickshell
import QtQuick
import qs.core

// Shared minute-resolution clock (no polling, no subprocesses).
Singleton {
    readonly property date date: clock.date
    readonly property string hhmm: Qt.formatDateTime(clock.date, Config.timeFormat)

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
