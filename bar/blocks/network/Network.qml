pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Networking
import "../../components"
import "../../../"

BarBlock {
    id: root


    property var wifiDevice:  Networking.devices.values.find(d => d.type === DeviceType.Wifi)  ?? null
    property var wiredDevice: Networking.devices.values.find(d => d.type === DeviceType.Wired) ?? null

    property var currentWifiNetwork: {
        const nets = wifiDevice?.networks?.values ?? []
        return nets.find(n => n.connected) ?? null
    }

    property int signal: Math.round((currentWifiNetwork?.signalStrength ?? 0) * 100)

    // Wired first
    property string icon: {
        if (wiredDevice?.connected)                              return "network-wired"
        if (wiredDevice?.state === ConnectionState.Connecting)   return "network-wired-acquiring"
        if (!wifiDevice && !wiredDevice)                                          return "state-offline"
        if (!wifiDevice)                              return "network-wireless-offline"
        if (wifiDevice.state === ConnectionState.Connecting)      return "network-wireless-acquiring"
        if (currentWifiNetwork) {
            if (signal >= 81) return "network-wireless-100"
            if (signal >= 61) return "network-wireless-80"
            if (signal >= 41) return "network-wireless-60"
            if (signal >= 21) return "network-wireless-40"
            if (signal >= 5)  return "network-wireless-20"
            return "network-wireless-0"
        }
        return "state-offline"
    }

    readonly property var allIcons: [
        "network-wired", "network-wired-acquiring", "state-offline",
        "network-wireless-offline", "network-wireless-acquiring", "network-wireless-disconnected",
        "network-wireless-0", "network-wireless-20", "network-wireless-40",
        "network-wireless-60", "network-wireless-80", "network-wireless-100"
    ]

    content: Item {
        implicitWidth: Theme.get.scaled(28)
        implicitHeight: Theme.get.scaled(28)

        Repeater {
            model: root.allIcons
            Image {
                required property string modelData
                anchors.fill: parent
                sourceSize: Qt.size(width, height)
                fillMode: Image.PreserveAspectFit
                smooth: true
                source: Theme.get.icon("panel/22", modelData)
                opacity: root.icon === modelData ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.InOutQuad } }
            }
        }
    }
}
