import QtQuick
import "../../"

Item {
    id: root

    property alias text: label.text
    property alias color: label.color
    property alias font: label.font

    readonly property real overflow: Math.max(0, label.implicitWidth - width)
    onOverflowChanged: label.x = 0  // Reset on new text

    implicitHeight: label.implicitHeight
    clip: true

    Text {
        id: label
        color: Theme.get.textColor
        font.family: Theme.get.fontFamily

        SequentialAnimation on x {
            loops: Animation.Infinite
            running: root.overflow > 0 && root.width > 0

            PauseAnimation { duration: 2000 }
            NumberAnimation {
                to: -root.overflow
                duration: root.overflow * 30
                easing.type: Easing.InOutQuad
            }
            PauseAnimation { duration: 2000 }
            NumberAnimation {
                to: 0
                duration: root.overflow * 30
                easing.type: Easing.InOutQuad
            }
        }
    }
}
