pragma Singleton
import Quickshell
import QtQuick

// Design tokens. Every colour, size and duration used by the shell comes from here.
Singleton {
    // --- colour: near-black, white for emphasis, greys for the rest ---
    readonly property color bg: "#000000"
    readonly property color hover: "#101010"
    readonly property color raised: "#181818"
    readonly property color text: "#ffffff"
    readonly property color textDim: "#8a8a8a"
    readonly property color textFaint: "#4d4d4d"
    readonly property color accent: "#7DD3FC"     // state only: playing, unread, DND, progress
    readonly property color danger: "#f87171"
    readonly property color border: Qt.rgba(1, 1, 1, 0.08)
    readonly property color borderStrong: Qt.rgba(1, 1, 1, 0.16)

    // --- type ---
    readonly property string font: "Inter"
    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property int fontSmall: 11
    readonly property int fontBase: 13
    readonly property int fontLarge: 15

    // --- geometry (bar capsules match Tags.qml: 26px tall, radius 7) ---
    readonly property int barHeight: 32
    readonly property int capsuleHeight: 26
    readonly property int capsuleRadius: 7
    readonly property int capsulePadX: 10
    readonly property int islandRadius: 14
    readonly property int islandPad: 16
    readonly property int islandGap: 4       // bar bottom -> island top
    readonly property int edgeMargin: 12
    readonly property int shadowPad: 12
    readonly property int borderWidth: 1
    readonly property int iconSize: 16

    // --- motion (all durations scale with Config.animationSpeed) ---
    readonly property real speed: Math.max(0.25, Config.animationSpeed)
    readonly property int durFast: Math.round(120 / speed)
    readonly property int durBase: Math.round(200 / speed)
    readonly property int durOpen: Math.round(440 / speed)     // island opening
    readonly property int durClose: Math.round(240 / speed)    // closing is quicker
    readonly property real revealStart: 0.16     // island progress at which content starts to appear
    readonly property real revealStep: 0.10      // extra delay per content group
    readonly property real revealSpan: 0.40      // progress range one group takes to fade in

    // cubic-bezier curves: [x1, y1, x2, y2, 1, 1]
    readonly property var easeOut: [0.16, 1, 0.3, 1, 1, 1]       // fast start, long settle, no overshoot
    readonly property var easeIn: [0.7, 0, 0.84, 0, 1, 1]
}
