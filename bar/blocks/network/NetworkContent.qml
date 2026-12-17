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
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 46
            visible: root.wiredActive
            radius: Theme.get.cardRadius
            color: Theme.get.popupItemBgOnColor

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 16
                spacing: 10

                Image {
                    source: Theme.get.icon("panel/22", "network-wired")
                    sourceSize: Qt.size(22, 22)
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        Layout.fillWidth: true
                        text: "Ethernet"
                        color: Theme.get.textColor
                        font.family: Theme.get.fontFamily
                        font.pixelSize: Theme.get.bodySize
                        font.weight: 700
                    }
                    Caption { text: root.wiredDevice?.connected ? "Connected" : "Connecting..." }
                }
                Rectangle {
                    implicitWidth: 8
                    implicitHeight: 8
                    radius: 4
                    color: Theme.get.accent
                    visible: root.wiredDevice?.connected ?? false
                }
            }
        }

        // Wi-Fi
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            spacing: 10

            Text {
                text: "Wi-Fi"
                color: Theme.get.textColor
                font.family: Theme.get.fontFamily
                font.pixelSize: Theme.get.titleSize
                font.weight: 700
            }
            Caption {
                Layout.fillWidth: true
                text: {
                    if (!root.wifiDevice) return "No adapter"
                    if (!root.wifiEnabled) return "Off"
                    return root.networks.length === 0 ? "Searching..." : ""
                }
            }
            ToggleSwitch {
                checked: root.wifiEnabled
                onToggled: newState => Networking.wifiEnabled = newState
            }
        }

        // Networks
        Flickable {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(list.implicitHeight, 340)
            visible: root.wifiEnabled && root.networks.length > 0
            contentHeight: list.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            Column {
                id: list
                width: parent.width
                spacing: 6

                Repeater {
                    model: ScriptModel { values: root.networks }

                    NetworkRow {
                        width: list.width
                        mode: root.openNetwork === modelData ? root.openMode : ""
                        onModeRequested: newMode => {
                            root.openNetwork = modelData
                            root.openMode = newMode
                        }
                    }
                }
            }
        }
    }
}
