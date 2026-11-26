pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Networking
import "../../components"

BarBlock {
    id: root

    property string iconPath: "/home/oki/.local/share/icons/Gruvbox-Plus-Dark/panel/22/"

    // ── Devices (native Quickshell.Networking — no nmcli polling) ─────────────
    property var wifiDevice:  Networking.devices.values.find(d => d.type === DeviceType.Wifi)  ?? null
    property var wiredDevice: Networking.devices.values.find(d => d.type === DeviceType.Wired) ?? null

    property var currentWifiNetwork: {
        const nets = wifiDevice?.networks?.values ?? []
        return nets.find(n => n.connected) ?? null
    }

    property int signal: Math.round((currentWifiNetwork?.signalStrength ?? 0) * 100)

    // ── One icon name, picked in priority order ───────────────────────────────
    // Wired wins when it's actually up; an unplugged cable no longer hides wifi.
    property string icon: {
        if (wiredDevice?.connected)                              return "network-wired"
        if (wiredDevice?.state === ConnectionState.Connecting)   return "network-wired-acquiring"
        if (!wifiDevice)                                          return "state-offline"
        if (!Networking.wifiEnabled)                              return "network-wireless-offline"
        if (wifiDevice.state === ConnectionState.Connecting)      return "network-wireless-acquiring"
        if (currentWifiNetwork) {
            if (signal >= 81) return "network-wireless-100"
            if (signal >= 61) return "network-wireless-80"
            if (signal >= 41) return "network-wireless-60"
            if (signal >= 21) return "network-wireless-40"
            if (signal >= 5)  return "network-wireless-20"
            return "network-wireless-0"
        }
        return "network-wireless-disconnected"
    }

    readonly property var allIcons: [
        "network-wired", "network-wired-acquiring", "state-offline",
        "network-wireless-offline", "network-wireless-acquiring", "network-wireless-disconnected",
        "network-wireless-0", "network-wireless-20", "network-wireless-40",
        "network-wireless-60", "network-wireless-80", "network-wireless-100"
    ]

    // ── Block content: stacked icons, crossfade to the active one ─────────────
    content: Item {
        implicitWidth: 28
        implicitHeight: 28

        Repeater {
            model: root.allIcons
            Image {
                required property string modelData
                anchors.fill: parent
                sourceSize: Qt.size(28, 28)
                fillMode: Image.PreserveAspectFit
                smooth: true
                source: `file://${root.iconPath}${modelData}.svg`
                opacity: root.icon === modelData ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.InOutQuad } }
            }
        }
    }
}
