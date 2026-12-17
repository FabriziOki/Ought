import QtQuick
import "../../"

Rectangle {
    id: root

    property string source
    property int iconSize: 22
    property bool filled: false
    signal clicked()

    implicitWidth: 32
    implicitHeight: 32
    radius: height / 2
    opacity: enabled ? 1 : 0.35
    color: {
        if (filled) return mouse.containsMouse ? Qt.lighter(Theme.get.accent, 1.15) : Theme.get.accent
        return mouse.containsMouse ? Theme.get.progressBarBg : "transparent"
    }
    Behavior on color { ColorAnimation { duration: 150 } }

    Image {
        anchors.centerIn: parent
        source: root.source
        sourceSize: Qt.size(root.iconSize, root.iconSize)
        opacity: root.filled || mouse.containsMouse ? 1 : 0.75
        scale: mouse.pressed ? 0.85 : 1
        Behavior on opacity { NumberAnimation { duration: 150 } }
        Behavior on scale { NumberAnimation { duration: 100 } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
