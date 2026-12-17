import QtQuick
import "../../"

Rectangle {
    id: root

    property string text
    property bool filled: false
    property color textColor: Theme.get.textColor
    signal clicked()

    implicitWidth: label.implicitWidth + 24
    implicitHeight: 30
    radius: height / 2
    opacity: enabled ? 1 : 0.4
    color: {
        if (filled) return mouse.containsMouse ? Qt.lighter(Theme.get.accent, 1.15) : Theme.get.accent
        return mouse.containsMouse ? Qt.lighter(Theme.get.progressBarBg, 1.2) : Theme.get.progressBarBg
    }
    Behavior on color { ColorAnimation { duration: 150 } }

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.textColor
        font.family: Theme.get.fontFamily
        font.pixelSize: Theme.get.captionSize
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
