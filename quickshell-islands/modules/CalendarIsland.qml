import QtQuick
import qs.core
import qs.services
import qs.components

// Date, month grid and weather in one island, separated by hairlines.
// The weather sits under the month and shares its grid width, rhythm and type.
Island {
    id: isl

    readonly property int pad: Theme.islandPad
    readonly property real cellW: 40
    readonly property real colW: cellW * 7
    readonly property var loc: Qt.locale(Config.locale)
    readonly property int dateH: 48
    readonly property int monthH: 28
    readonly property int weekdaysH: 16
    readonly property int gridH: 6 * 32
    readonly property int weatherH: 132
    readonly property int gapH: 12

    property date viewDate: new Date()
    property date pendingDate: viewDate
    property int direction: 1
    property real now: Date.now()

    align: "center"
    islandWidth: colW + pad * 2
    // date | rule | month, weekdays, grid | rule | weather, with column gaps between
    islandHeight: pad * 2 + dateH + 1 + monthH + weekdaysH + gridH + 1 + weatherH + gapH * 6

    onOpenChanged: if (open) { viewDate = new Date(); now = Date.now() }

    function cells(vd) {
        const y = vd.getFullYear()
        const m = vd.getMonth()
        const first = (new Date(y, m, 1).getDay() - Config.firstDayOfWeek + 7) % 7
        const t = Time.date
        const out = []
        for (let i = 0; i < 42; i++) {
            const d = new Date(y, m, 1 - first + i)
            out.push({
                day: d.getDate(),
                inMonth: d.getMonth() === m,
                today: d.getDate() === t.getDate()
                    && d.getMonth() === t.getMonth()
                    && d.getFullYear() === t.getFullYear()
            })
        }
        return out
    }

    function go(n) {
        direction = n
        pendingDate = new Date(viewDate.getFullYear(), viewDate.getMonth() + n, 1)
        monthSwap.restart()
    }

    function weekday(i) {
        return loc.dayName((Config.firstDayOfWeek + i) % 7, Locale.ShortFormat).slice(0, 2)
    }

    Timer {
        interval: 60000
        repeat: true
        running: isl.open
        onTriggered: isl.now = Date.now()
    }

    // ================= date =================
    Reveal {
        x: isl.pad
        y: isl.pad
        width: isl.colW
        height: isl.dateH
        progress: isl.progress
        stage: 0

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
                text: isl.loc.dayName(Time.date.getDay(), Locale.LongFormat)
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 20
                font.weight: Font.Medium
            }
            Text {
                text: Time.date.getDate() + " "
                      + isl.loc.monthName(Time.date.getMonth(), Locale.LongFormat)
                      + " " + Time.date.getFullYear()
                color: Theme.textDim
                font.family: Theme.font
                font.pixelSize: Theme.fontBase
            }
        }

        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: Time.hhmm
            color: Theme.text
            font.family: Theme.mono
            font.pixelSize: 24
        }
    }

    Reveal {
        x: isl.pad
        y: isl.pad + isl.dateH + isl.gapH
        width: isl.colW
        height: 1
        progress: isl.progress
        stage: 0
        Rectangle { anchors.fill: parent; color: Theme.border }
    }

    // ================= month =================
    Reveal {
        id: month
        x: isl.pad
        y: isl.pad + isl.dateH + isl.gapH * 2 + 1
        width: isl.colW
        height: isl.monthH + isl.weekdaysH + isl.gridH + isl.gapH * 2
        progress: isl.progress
        stage: 1

        FadeText {
            y: (isl.monthH - height) / 2
            source: isl.loc.monthName(isl.viewDate.getMonth(), Locale.LongFormat)
                    + " " + isl.viewDate.getFullYear()
            font.pixelSize: Theme.fontLarge
            font.weight: Font.Medium
        }

        Row {
            anchors.right: parent.right
            height: isl.monthH
            IconButton { glyph: Icons.chevronLeft; anchors.verticalCenter: parent.verticalCenter; onClicked: isl.go(-1) }
            IconButton { glyph: Icons.chevronRight; anchors.verticalCenter: parent.verticalCenter; onClicked: isl.go(1) }
        }

        Row {
            y: isl.monthH + isl.gapH
            Repeater {
                model: 7
                Text {
                    required property int index
                    width: isl.cellW
                    horizontalAlignment: Text.AlignHCenter
                    text: isl.weekday(index)
                    color: Theme.textFaint
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSmall
                }
            }
        }

        Item {
            id: gridWrap
            y: isl.monthH + isl.gapH + isl.weekdaysH + isl.gapH
            width: parent.width
            height: isl.gridH

            property real slide: 0
            transform: Translate { x: gridWrap.slide }

            Grid {
                columns: 7

                Repeater {
                    model: isl.cells(isl.viewDate)

                    Item {
                        id: cell
                        required property var modelData

                        width: isl.cellW
                        height: 32

                        Rectangle {
                            anchors.centerIn: parent
                            width: 30
                            height: 26
                            radius: Theme.capsuleRadius - 1
                            color: cell.modelData.today ? Theme.text
                                 : hover.hovered && cell.modelData.inMonth ? Theme.raised
                                 : "transparent"
                            Behavior on color { ColorAnimation { duration: Theme.durFast } }
                        }
                        Text {
                            anchors.centerIn: parent
                            text: cell.modelData.day
                            color: cell.modelData.today ? Theme.bg
                                 : cell.modelData.inMonth ? Theme.text : Theme.textFaint
                            font.family: Theme.font
                            font.pixelSize: Theme.fontBase
                            font.weight: cell.modelData.today ? Font.DemiBold : Font.Normal
                        }
                        HoverHandler { id: hover }
                    }
                }
            }
        }
    }

    Reveal {
        x: isl.pad
        y: isl.pad + isl.dateH + isl.gapH * 2 + 1 + month.height + isl.gapH
        width: isl.colW
        height: 1
        progress: isl.progress
        stage: 1
        Rectangle { anchors.fill: parent; color: Theme.border }
    }

    // ================= weather =================
    Reveal {
        id: weather
        x: isl.pad
        y: isl.pad + isl.dateH + isl.gapH * 2 + 1 + month.height + isl.gapH * 2 + 1
        width: isl.colW
        height: isl.weatherH
        progress: isl.progress
        stage: 2

        // header: where, and how fresh
        Text {
            text: Location.ready ? Location.name : "Weather"
            color: Theme.textDim
            font.family: Theme.font
            font.pixelSize: Theme.fontSmall
            font.letterSpacing: 0.8
            font.capitalization: Font.AllUppercase
        }
        Text {
            anchors.right: parent.right
            text: Weather.loading && Weather.hasData ? "Updating…"
                : Weather.failed && Weather.hasData ? "Offline · " + Weather.ageText(isl.now)
                : Weather.hasData ? Weather.ageText(isl.now) : ""
            color: Weather.failed ? Theme.textDim : Theme.textFaint
            font.family: Theme.font
            font.pixelSize: Theme.fontSmall
        }

        // no forecast yet: locating, loading, or a reason
        Text {
            anchors.centerIn: parent
            width: parent.width - 24
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            visible: Weather.placeholder !== ""
            text: Weather.placeholder
            color: Theme.textDim
            font.family: Theme.font
            font.pixelSize: Theme.fontBase
        }

        Item {
            y: 24
            width: parent.width
            height: parent.height - 24
            opacity: Weather.hasData ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durBase } }

            Text {
                x: 0
                anchors.top: parent.top
                text: Weather.hasData ? Icons.weather(Weather.data.code, Weather.data.isDay) : ""
                color: Theme.text
                font.family: Theme.mono
                font.pixelSize: 34
            }
            Column {
                x: 52
                anchors.top: parent.top
                anchors.topMargin: -2
                spacing: 0

                Text {
                    text: Weather.hasData ? Weather.degrees(Weather.data.temp) : ""
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 26
                    font.weight: Font.Medium
                }
                Text {
                    text: Weather.hasData ? Weather.describe(Weather.data.code) : ""
                    color: Theme.textDim
                    font.family: Theme.font
                    font.pixelSize: Theme.fontBase
                }
            }
            Column {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: 2
                spacing: 3

                Text {
                    anchors.right: parent.right
                    text: Weather.hasData ? "Feels " + Weather.degrees(Weather.data.feels) : ""
                    color: Theme.textDim
                    font.family: Theme.font
                    font.pixelSize: Theme.fontBase
                }
                Text {
                    anchors.right: parent.right
                    text: Weather.hasData
                          ? "H " + Weather.degrees(Weather.data.high)
                            + "   L " + Weather.degrees(Weather.data.low) : ""
                    color: Theme.textDim
                    font.family: Theme.font
                    font.pixelSize: Theme.fontBase
                }
            }

            // next hours
            Row {
                anchors.bottom: parent.bottom
                width: parent.width

                Repeater {
                    model: Weather.hasData ? Weather.data.hours : []

                    Column {
                        required property var modelData
                        width: isl.colW / 5
                        spacing: 3

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: parent.modelData.label
                            color: Theme.textFaint
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSmall
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Icons.weather(parent.modelData.code, parent.modelData.isDay)
                            color: Theme.textDim
                            font.family: Theme.mono
                            font.pixelSize: Theme.iconSize
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Weather.degrees(parent.modelData.temp)
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: Theme.fontBase
                        }
                    }
                }
            }
        }
    }

    // month change: old grid slides out, new one slides in
    SequentialAnimation {
        id: monthSwap
        ParallelAnimation {
            NumberAnimation { target: gridWrap; property: "opacity"; to: 0; duration: 90; easing.type: Easing.InQuad }
            NumberAnimation { target: gridWrap; property: "slide"; to: -isl.direction * 10; duration: 90; easing.type: Easing.InQuad }
        }
        ScriptAction { script: { isl.viewDate = isl.pendingDate; gridWrap.slide = isl.direction * 10 } }
        ParallelAnimation {
            NumberAnimation { target: gridWrap; property: "opacity"; to: 1; duration: 180; easing.type: Easing.OutCubic }
            NumberAnimation { target: gridWrap; property: "slide"; to: 0; duration: 180; easing.type: Easing.OutCubic }
        }
    }
}
