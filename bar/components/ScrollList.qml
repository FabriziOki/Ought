import QtQuick
import QtQuick.Layouts
import Quickshell

// Scrolling list of popout rows
Flickable {
    id: root

    property var values: []
    property alias delegate: repeater.delegate
    property real maxHeight: 340

    Layout.fillWidth: true
    Layout.preferredHeight: Math.min(list.implicitHeight, maxHeight)
    contentHeight: list.implicitHeight
    boundsBehavior: Flickable.StopAtBounds
    clip: true

    Column {
        id: list
        width: root.width
        spacing: 6

        Repeater {
            id: repeater
            model: ScriptModel { values: root.values }
        }
    }
}
