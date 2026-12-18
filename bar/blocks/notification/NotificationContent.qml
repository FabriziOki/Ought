pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../components"
import "../../../"

Item {
    id: root

    required property Item wrapper

    readonly property var notifications: NotificationManager.history

    // Seen while open
    Component.onCompleted: NotificationManager.unread = 0
    Connections {
        target: NotificationManager
        function onUnreadChanged() { NotificationManager.unread = 0 }
    }

    implicitWidth: 340
    implicitHeight: layout.implicitHeight + Theme.get.popupPadding * 2

    ColumnLayout {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.get.popupPadding
        spacing: Theme.get.popupGap

        // Toggle shows popups, off is do not disturb
        PopupHeader {
            title: "Notifications"
            checked: !NotificationManager.doNotDisturb
            onToggled: newState => NotificationManager.doNotDisturb = !newState
        }

        Caption {
            Layout.leftMargin: 4
            visible: root.notifications.length === 0
            text: NotificationManager.doNotDisturb ? "Nothing new, popups are off" : "Nothing new"
        }

        ScrollList {
            visible: root.notifications.length > 0
            maxHeight: 420
            values: root.notifications
            delegate: NotificationRow {
                width: parent?.width ?? 0
            }
        }

        TextButton {
            Layout.alignment: Qt.AlignRight
            visible: root.notifications.length > 0
            text: "Clear all"
            onClicked: NotificationManager.clearAll()
        }
    }
}
