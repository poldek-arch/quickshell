import QtQuick
import qs.core

// A group of island content that fades and rises into place once the island
// has opened far enough. Higher `stage` = appears slightly later, so content
// arrives top to bottom instead of all at once. Closing plays it in reverse.
//
//   Reveal { anchors.fill: parent; progress: isl.progress; stage: 1; ... }
Item {
    id: root

    property real progress: 0      // the island's progress
    property real stage: 0

    readonly property real t: {
        const start = Theme.revealStart + stage * Theme.revealStep
        return Math.max(0, Math.min(1, (progress - start) / Theme.revealSpan))
    }

    opacity: t
    transform: Translate { y: (1 - root.t) * 8 }
}
