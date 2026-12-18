pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import "../../components"
import "../../../"

ListRow {
    id: root

    required property var modelData

    // "", "options" or "password"
    property string mode: ""
    signal modeRequested(string mode)

    // Null for a moment when a network disappears
    readonly property var network: modelData ?? ({ name: "", signalStrength: 0, nmSettings: [] })
    readonly property int signalStrength: Math.round(network.signalStrength * 100)
    readonly property bool connecting: network.state === ConnectionState.Connecting
    readonly property bool isOpen: [WifiSecurityType.Open, WifiSecurityType.Owe].includes(network.security)
    readonly property bool usesPassword: [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(network.security)

    property bool confirmForget: false

    readonly property var settings: network.nmSettings[0] ?? null
    property bool autoconnect: true

    function readSettings() {
        autoconnect = settings?.read()?.connection?.autoconnect ?? true
    }

    function activate() {
        error = ""
        if (network.connected || connecting) toggleOptions()
        else if (network.known || isOpen) network.connect()
        else if (usesPassword) modeRequested(mode === "password" ? "" : "password")
        else error = "Enterprise, not supported here"
    }

    function toggleOptions() {
        modeRequested(mode === "" ? "options" : "")
    }

    function submit() {
        if (password.text.length < 8) return
        error = ""
        network.connectWithPsk(password.text)
    }

    onSettingsChanged: readSettings()
    Component.onCompleted: readSettings()

    onModeChanged: {
        confirmForget = false
        password.text = ""
        password.revealed = false
        if (mode === "password") password.focusInput()
    }

    Connections {
        target: root.settings
        function onSettingsChanged() { root.readSettings() }
    }

    Connections {
        target: root.network
        function onConnectedChanged() {
            if (!root.network.connected) return
            root.error = ""
            if (root.mode === "password") root.modeRequested("")
        }
        function onConnectionFailed(reason) {
            const auth = [ConnectionFailReason.NoSecrets, ConnectionFailReason.WifiAuthTimeout].includes(reason)
            root.error = auth ? "Wrong password?" : "Couldn't connect"
            if (auth && root.usesPassword) root.modeRequested("password")
        }
    }

    icon: Theme.get.icon("panel/22", `network-wireless-${Math.min(100, Math.round(signalStrength / 20) * 20)}`)
    title: network.name
    subtitle: {
        if (connecting) return "Connecting..."
        if (network.connected) return "Connected"
        if (network.known) return "Saved"
        return isOpen ? "Open" : WifiSecurityType.toString(network.security)
    }
    active: network.connected
    busy: connecting
    locked: !network.known && !isOpen
    hasOptions: network.known
    expanded: mode !== ""
    onClicked: activate()
    onOptionsClicked: toggleOptions()

    // Options
    ColumnLayout {
        Layout.fillWidth: true
        visible: root.mode === "options"
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            visible: root.settings !== null

            Caption {
                Layout.fillWidth: true
                text: "Connect automatically"
            }
            ToggleSwitch {
                checked: root.autoconnect
                onToggled: newState => root.settings.write({ connection: { autoconnect: newState } })
            }
        }

        RowLayout {
            spacing: 6

            TextButton {
                text: root.network.connected || root.connecting ? "Disconnect" : "Connect"
                filled: !root.network.connected && !root.connecting
                onClicked: {
                    root.error = ""
                    if (root.network.connected || root.connecting) root.network.disconnect()
                    else root.network.connect()
                }
            }
            TextButton {
                visible: root.usesPassword
                text: "Password"
                onClicked: root.modeRequested("password")
            }
            TextButton {
                visible: root.network.known
                text: root.confirmForget ? "Really forget?" : "Forget"
                textColor: Theme.get.error
                onClicked: {
                    if (!root.confirmForget) {
                        root.confirmForget = true
                        return
                    }
                    root.modeRequested("")
                    root.network.forget()
                }
            }
        }
    }

    // Password
    ColumnLayout {
        Layout.fillWidth: true
        visible: root.mode === "password"
        spacing: 10

        PasswordField {
            id: password
            Layout.fillWidth: true
            enabled: !root.connecting
            onAccepted: root.submit()
            onCancelled: root.modeRequested("")
        }

        RowLayout {
            spacing: 6

            TextButton {
                text: "Connect"
                filled: true
                enabled: password.text.length >= 8 && !root.connecting
                onClicked: root.submit()
            }
            TextButton {
                text: "Cancel"
                onClicked: root.modeRequested("")
            }
        }
    }
}
