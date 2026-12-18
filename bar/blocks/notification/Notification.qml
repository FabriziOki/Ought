pragma ComponentBehavior: Bound

import QtQuick
import "../../components"
import "../../../"

BarBlock {
    id: root

    onRightClicked: NotificationManager.doNotDisturb = !NotificationManager.doNotDisturb

    content: Item {
        implicitWidth: Theme.get.scaled(20)
        implicitHeight: Theme.get.scaled(20)

        Image {
            anchors.fill: parent
            source: Theme.get.icon("apps/16", "preferences-desktop-notification-bell")
            fillMode: Image.PreserveAspectFit
            smooth: true
            sourceSize: Qt.size(width, height)
            opacity: NotificationManager.doNotDisturb ? 0.4 : 1
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }

        // Unread
        Rectangle {
            anchors.top: parent.top
            anchors.right: parent.right
            width: Theme.get.scaled(7)
            height: width
            radius: width / 2
            color: Theme.get.accent
            visible: NotificationManager.unread > 0
        }
    }
}
