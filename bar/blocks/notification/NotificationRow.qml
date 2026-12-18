pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../components"
import "../../../"

Rectangle {
    id: root

    required property var modelData
    // Null for a moment when a notification is dismissed
    readonly property var notification: modelData
    readonly property var otherActions: notification?.actions.filter(a => a.identifier !== "default") ?? []
    readonly property date time: NotificationManager.times[notification?.id] ?? new Date()

    function ago(): string {
        const min = Math.floor((clock.date - time) / 60000)
        if (min < 1) return "now"
        if (min < 60) return `${min}m`
        const h = Math.floor(min / 60)
        return h < 24 ? `${h}h` : `${Math.floor(h / 24)}d`
    }

    implicitHeight: layout.implicitHeight + 20
    radius: Theme.get.cardRadius
    color: mouse.containsMouse ? Qt.lighter(Theme.get.popupItemBgOnColor, 1.4) : Theme.get.popupItemBgOnColor
    Behavior on color { ColorAnimation { duration: 150 } }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: NotificationManager.activate(root.notification)
    }

    RowLayout {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 10
        anchors.leftMargin: 12
        spacing: 10

        Image {
            id: icon
            Layout.alignment: Qt.AlignTop
            Layout.topMargin: 2
            Layout.preferredWidth: 28
            Layout.preferredHeight: 28
            sourceSize: Qt.size(56, 56)
            fillMode: Image.PreserveAspectFit
            source: (root.notification ? NotificationManager.iconFor(root.notification) : "")
                || Theme.get.icon("apps/16", "preferences-desktop-notification-bell")
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            RowLayout {
                Layout.fillWidth: true

                Caption {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: root.notification?.appName ?? ""
                }
                Caption { text: root.ago() }
            }
            Text {
                Layout.fillWidth: true
                text: root.notification?.summary ?? ""
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.get.textColor
                font.family: Theme.get.fontFamily
                font.pixelSize: Theme.get.bodySize
                font.weight: 700
            }
            Caption {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.notification?.body ?? ""
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
            }

            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 6
                visible: root.otherActions.length > 0
                spacing: 6

                Repeater {
                    model: root.otherActions

                    TextButton {
                        required property var modelData
                        text: modelData.text
                        onClicked: {
                            modelData.invoke()
                            root.notification?.dismiss()
                        }
                    }
                }
            }
        }

        IconButton {
            Layout.alignment: Qt.AlignTop
            implicitWidth: 26
            implicitHeight: 26
            iconSize: 14
            source: Theme.get.icon("actions/24", "window-close")
            onClicked: root.notification?.dismiss()
        }
    }
}
