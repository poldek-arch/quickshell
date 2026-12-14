import QtQuick
import qs.core
import qs.services
import qs.components

// Fixed width on purpose: the capsule never changes size, so the clock
// stays exactly centred.
Capsule {
    width: 76

    FadeText {
        anchors.centerIn: parent
        source: Time.hhmm
        font.family: Theme.mono
        font.pixelSize: 16
        font.weight: Font.Medium
    }
}
