pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Bluetooth
import "../../components"
import "../../../"

BarBlock {
    id: root

    property var adapter: Bluetooth.defaultAdapter 
    property bool status: adapter?.enabled ?? false

    onRightClicked: if (adapter) adapter.enabled = !adapter.enabled
    
    property bool isConnected: {
        if (!adapter) return false;
        return adapter.devices.values.some(device => device.connected);
    }
    

    content: Item {
        implicitWidth: Theme.get.scaled(26)
        implicitHeight: Theme.get.scaled(26)

        // On
        Image {
            anchors.fill: parent
            source: Theme.get.icon("panel/24", "network-bluetooth")
            opacity: root.status && !root.isConnected ? 1 : 0
            fillMode: Image.PreserveAspectFit
            smooth: true
            Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
        }

        // Off
        Image {
            anchors.fill: parent
            source: Theme.get.icon("panel/24", "network-bluetooth-inactive")
            opacity: !root.status ? 1 : 0
            fillMode: Image.PreserveAspectFit
            smooth: true
            Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
        }

        // Connected
        Image {
            anchors.fill: parent
            source: Theme.get.icon("panel/24", "bluetooth-paired")
            opacity: root.status && root.isConnected ? 1 : 0
            fillMode: Image.PreserveAspectFit
            smooth: true
            Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
        }
    }
}
