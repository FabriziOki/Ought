import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../../../"

Rectangle {
    id: root

    required property int profile
    property string label
    property string icon
    readonly property bool active: PowerProfiles.profile === profile

    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.preferredWidth: 1
    radius: Theme.get.cardRadius - 4
    color: active ? Theme.get.accent : mouse.containsMouse ? Theme.get.progressBarBg : "transparent"
    Behavior on color { ColorAnimation { duration: 150 } }

    Row {
        anchors.centerIn: parent
        spacing: 6

        Image {
            anchors.verticalCenter: parent.verticalCenter
            source: Theme.get.icon("panel/24", root.icon)
            sourceSize: Qt.size(18, 18)
            opacity: root.active ? 1 : 0.6
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: root.active ? Theme.get.textColor : Theme.get.textMuted
            font.family: Theme.get.fontFamily
            font.pixelSize: Theme.get.captionSize
            font.weight: root.active ? 700 : 400
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: PowerProfiles.profile = root.profile
    }
}
