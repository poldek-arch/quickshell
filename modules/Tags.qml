import QtQuick

Rectangle {
    id: root

    property var tags: []
    property int count: 8
    property color accent: "#7DD3FC"

    readonly property int dotSize: 8
    readonly property int pillWidth: 22
    readonly property int extra: pillWidth - dotSize
    readonly property int gap: 8
    readonly property int pad: 12
    readonly property int step: dotSize + gap

    readonly property int activeIndex: {
        for (let i = 0; i < tags.length; i++) {
            if (tags[i].is_active)
                return tags[i].index - 1
        }
        return -1
    }

    // krawędzie pigułki, animowane z różnym czasem
    property real leftEdge: 0
    property real rightEdge: pillWidth
    property int leftDur: 0
    property int rightDur: 0
    property bool placed: false

    onActiveIndexChanged: {
        if (activeIndex < 0)
            return

        const l = activeIndex * step
        const r = l + pillWidth

        if (!placed) {
            leftDur = 0
            rightDur = 0
            placed = true
        } else if (l > leftEdge) {
            // w prawo: przód (prawa krawędź) szybko, tył wolniej
            rightDur = 140
            leftDur = 300
        } else {
            // w lewo: przód (lewa krawędź) szybko, tył wolniej
            leftDur = 140
            rightDur = 300
        }

        leftEdge = l
        rightEdge = r
    }

    implicitWidth: count * dotSize + (count - 1) * gap + extra + pad * 2
    implicitHeight: 26
    radius: 7
    color: "#000000"

    // kropki w tle
    Repeater {
        model: root.count

        delegate: Rectangle {
            id: dot

            required property int index

            readonly property var tagData: root.tags.find(
                tag => tag.index === index + 1
            )
            readonly property bool occupied: !!(tagData && tagData.client_count > 0)

            // kropki za aktywnym tagiem odsuwają się, robiąc miejsce na pigułkę
            x: root.pad + index * root.step
               + (root.activeIndex >= 0 && index > root.activeIndex ? root.extra : 0)
            y: (root.height - height) / 2
            width: root.dotSize
            height: root.dotSize
            radius: width / 2

            color: occupied ? root.accent : "#2b2b2b"

            Behavior on x {
                NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
            }
            Behavior on color {
                ColorAnimation { duration: 200 }
            }

            onOccupiedChanged: if (occupied) pop.restart()

            SequentialAnimation {
                id: pop
                NumberAnimation {
                    target: dot; property: "scale"
                    to: 1.4; duration: 90
                    easing.type: Easing.OutQuad
                }
                NumberAnimation {
                    target: dot; property: "scale"
                    to: 1.0; duration: 180
                    easing.type: Easing.OutBack
                }
            }
        }
    }

    // pigułka aktywnego tagu, rysowana nad kropkami
    Rectangle {
        visible: root.activeIndex >= 0
        z: 1

        x: root.pad + root.leftEdge
        y: (root.height - height) / 2
        width: root.rightEdge - root.leftEdge
        height: root.dotSize
        radius: height / 2
        color: "#ffffff"

        Behavior on x {
            NumberAnimation {
                duration: root.leftDur
                easing.type: Easing.OutCubic
            }
        }
        Behavior on width {
            NumberAnimation {
                duration: Math.max(root.leftDur, root.rightDur)
                easing.type: Easing.OutCubic
            }
        }
    }
}
