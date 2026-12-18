pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import "../../components"
import "../../../"

Item {
    id: root

    required property Item wrapper

    property var wiredDevice: Networking.devices.values.find(d => d.type === DeviceType.Wired) ?? null
    property var wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property bool wiredActive: wiredDevice !== null
        && (wiredDevice.connected || wiredDevice.state === ConnectionState.Connecting)

    // Connected, saved, then strongest
    readonly property var networks: {
        const rank = n => (n.connected ? 200 : 0) + (n.known ? 100 : 0) + Math.round(n.signalStrength * 5)
        return [...(wifiDevice?.networks?.values ?? [])]
            .filter(n => n.name)
            .sort((a, b) => rank(b) - rank(a) || a.name.localeCompare(b.name))
    }

    property var openNetwork: null
    property string openMode: ""

    // Stay open while typing
    onOpenModeChanged: wrapper.pinned = openMode === "password"
    Connections {
        target: root.wrapper
        function onPinnedChanged() {
            if (!root.wrapper.pinned && root.openMode === "password") root.openMode = ""
        }
    }
    Component.onDestruction: {
        wrapper.pinned = false
        if (wifiDevice) wifiDevice.scannerEnabled = false
    }

    // Scan while open
    onWifiDeviceChanged: if (wifiDevice) wifiDevice.scannerEnabled = true

    implicitWidth: 260
    implicitHeight: (layout.implicitHeight / 1.5) + Theme.get.popupPadding * 2

    ColumnLayout {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.get.popupPadding
        spacing: Theme.get.popupGap

        // Ethernet
        ListRow {
            Layout.fillWidth: true
            visible: root.wiredActive
            icon: Theme.get.icon("panel/22", "network-wired")
            title: "Ethernet"
            subtitle: root.wiredDevice?.connected ? "Connected" : "Connecting..."
            active: root.wiredDevice?.connected ?? false
            busy: !active
        }

        // Wi-Fi
        PopupHeader {
            title: "Wi-Fi"
            // Scanning, nothing found yet
            busy: root.wifiEnabled && root.networks.length === 0
            checked: root.wifiEnabled
            toggleEnabled: root.wifiDevice !== null
            onToggled: newState => Networking.wifiEnabled = newState
        }

        // Networks
        ScrollList {
            visible: root.wifiEnabled && root.networks.length > 0
            values: root.networks
            delegate: NetworkRow {
                width: parent?.width ?? 0
                mode: root.openNetwork === modelData ? root.openMode : ""
                onModeRequested: newMode => {
                    root.openNetwork = modelData
                    root.openMode = newMode
                }
            }
        }
    }
}
