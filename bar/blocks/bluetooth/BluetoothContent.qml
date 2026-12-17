pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import "../../components"
import "../../../"

Item {
    id: root

    required property Item wrapper

    property var adapter: Bluetooth.defaultAdapter
    readonly property bool btEnabled: adapter?.enabled ?? false
    readonly property bool searching: adapter?.discovering ?? false

    // Connected, saved, then new
    readonly property var devices: {
        const rank = d => (d.connected ? 2 : 0) + (d.paired ? 1 : 0)
        const unnamed = /^([0-9A-F]{2}[-:]){5}[0-9A-F]{2}$/i
        return [...(adapter?.devices?.values ?? [])]
            .filter(d => d.paired || (d.name && !unnamed.test(d.name)))
            .sort((a, b) => rank(b) - rank(a) || a.name.localeCompare(b.name))
    }
    readonly property bool working: devices.some(d => d.pairing || d.state === BluetoothDeviceState.Connecting)

    property var openDevice: null

    function search(on: bool) {
        if (!adapter) return
        adapter.discovering = on
        if (on) {
            adapter.pairable = true
            adapter.discoverableTimeout = 30
            searchTimeout.restart()
        }
        adapter.discoverable = on
    }

    // Searching slows down connections
    onWorkingChanged: if (working && searching) search(false)
    Component.onDestruction: if (searching) search(false)

    Timer {
        id: searchTimeout
        interval: 30000
        onTriggered: if (root.searching) root.search(false)
    }

    implicitWidth: 240
    implicitHeight: layout.implicitHeight + Theme.get.popupPadding * 2

    ColumnLayout {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.get.popupPadding
        spacing: Theme.get.popupGap

        // Header
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            spacing: 10

            Text {
                text: "Bluetooth"
                color: Theme.get.textColor
                font.family: Theme.get.fontFamily
                font.pixelSize: Theme.get.titleSize
                font.weight: 700
            }
            Caption {
                Layout.fillWidth: true
                text: {
                    if (!root.adapter) return "No adapter"
                    if (root.adapter.state === BluetoothAdapterState.Blocked) return "Blocked by rfkill"
                    if (root.adapter.state === BluetoothAdapterState.Enabling) return "Turning on..."
                    if (!root.btEnabled) return "Off"
                    return root.devices.length === 0 && !root.searching ? "No devices" : ""
                }
            }
            ToggleSwitch {
                enabled: root.adapter !== null
                checked: root.btEnabled
                onToggled: newState => root.adapter.enabled = newState
            }
        }

        // Devices
        Flickable {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(list.implicitHeight, 340)
            visible: root.btEnabled && root.devices.length > 0
            contentHeight: list.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            Column {
                id: list
                width: parent.width
                spacing: 6

                Repeater {
                    model: ScriptModel { values: root.devices }

                    BluetoothRow {
                        width: list.width
                        expanded: root.openDevice === modelData && modelData.paired
                        onOptionsClicked: root.openDevice = expanded ? null : modelData
                    }
                }
            }
        }

        // Search
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            visible: root.btEnabled
            spacing: 8

            LoadingCircle {
                visible: root.searching
                running: visible
            }
            Caption {
                Layout.fillWidth: true
                text: root.searching ? "Searching..." : ""
            }
            TextButton {
                text: root.searching ? "Stop" : "Add device"
                onClicked: root.search(!root.searching)
            }
        }
    }
}
