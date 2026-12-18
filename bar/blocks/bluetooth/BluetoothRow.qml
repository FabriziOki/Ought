pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import "../../components"
import "../../../"

ListRow {
    id: root

    required property var modelData
    // Null for a moment when a device disappears
    readonly property var device: modelData ?? ({ name: "", icon: "" })

    // Set when the user starts it, to report failures
    property bool connecting: false
    property bool pairing: false
    property bool confirmForget: false

    function connect() {
        error = ""
        connecting = true
        device.connect()
    }

    function activate() {
        error = ""
        if (busy) {
            connecting = false
            if (device.pairing) {
                pairing = false
                device.cancelPair()
            } else {
                device.disconnect()
            }
        } else if (device.connected) optionsClicked()
        else if (device.paired) connect()
        else {
            pairing = true
            device.pair()
        }
    }

    icon: device.icon ? Theme.get.icon("devices/symbolic", `${device.icon}-symbolic`) : fallbackIcon
    fallbackIcon: Theme.get.icon("panel/24", "network-bluetooth")
    title: device.name
    subtitle: {
        if (device.pairing) return "Pairing..."
        if (device.state === BluetoothDeviceState.Connecting) return "Connecting..."
        if (device.state === BluetoothDeviceState.Disconnecting) return "Disconnecting..."
        if (device.connected) return device.batteryAvailable
            ? `Connected, ${Math.round(device.battery * 100)}% battery` : "Connected"
        return device.paired ? "Saved" : "New device"
    }
    active: device.connected
    busy: device.pairing || device.state === BluetoothDeviceState.Connecting
        || device.state === BluetoothDeviceState.Disconnecting
    hasOptions: device.paired

    onClicked: activate()
    onExpandedChanged: confirmForget = false

    Connections {
        target: root.device

        function onPairingChanged() {
            if (root.device.pairing || !root.pairing) return
            pairCheck.restart()
        }
        function onPairedChanged() {
            if (!root.device.paired || !root.pairing) return
            root.pairing = false
            root.device.trusted = true
            if (!root.device.connected) root.connect()
        }
        function onStateChanged() {
            if (root.device.state === BluetoothDeviceState.Connected) {
                root.connecting = false
                root.error = ""
            } else if (root.device.state === BluetoothDeviceState.Disconnected && root.connecting) {
                root.connecting = false
                root.error = "Couldn't connect"
            }
        }
    }

    // "paired" can arrive after "pairing" ends
    Timer {
        id: pairCheck
        interval: 500
        onTriggered: {
            if (!root.pairing) return
            root.pairing = false
            root.error = "Couldn't pair"
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 10

        RowLayout {
            Layout.fillWidth: true

            Caption {
                Layout.fillWidth: true
                text: "Let it reconnect by itself"
            }
            ToggleSwitch {
                checked: root.device.trusted
                onToggled: newState => root.device.trusted = newState
            }
        }

        RowLayout {
            spacing: 6

            TextButton {
                text: root.device.connected ? "Disconnect" : "Connect"
                filled: !root.device.connected
                enabled: !root.busy
                onClicked: root.device.connected ? root.device.disconnect() : root.connect()
            }
            TextButton {
                text: root.confirmForget ? "Really forget?" : "Forget"
                textColor: Theme.get.error
                onClicked: {
                    if (root.confirmForget) root.device.forget()
                    else root.confirmForget = true
                }
            }
        }
    }
}
