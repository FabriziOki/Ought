pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import "../../components"
import "../../../"

Item {
    id: root

    required property Item wrapper

    // Ethernet
    property var wiredDevice: Networking.devices.values.find(d => d.type === DeviceType.Wired) ?? null
    readonly property string wiredInterface: wiredDevice?.name ?? ""
    readonly property string wiredStatus: {
        if (wiredDevice?.connected) return "connected"
        if (wiredDevice?.state === ConnectionState.Connecting) return "connecting"
        return "disconnected"
    }

    // Wi-Fi
    property var wifiDevice: {
        const devices = Networking.devices.values
        return devices.find(d => d.type === DeviceType.Wifi) ?? null
    }

    property var currentWifiNetwork: {
        const nets = wifiDevice?.networks?.values ?? []
        return nets.find(n => n.connected) ?? null
    }

    readonly property string connectionStatus: {
        if (!wifiDevice) return "unavailable"
        const s = wifiDevice.state
        if (s === ConnectionState.Connected)    return "connected"
        if (s === ConnectionState.Connecting)   return "connecting"
        if (s === ConnectionState.Disconnected) return "disconnected"
        return "unavailable"
    }

    readonly property string ssid:           currentWifiNetwork?.name ?? ""
    readonly property int    signalStrength: Math.round((currentWifiNetwork?.signalStrength ?? 0) * 100)

    property bool isWifiConnected: wifiDevice?.state === ConnectionState.Connected
    property bool wifiEnabled: Networking.wifiEnabled

    property var availableNetworks: {
        const nets = wifiDevice?.networks?.values ?? []
        return nets
            .filter(n => !n.connected)
            .sort((a, b) => b.signalStrength - a.signalStrength)
    }

    // Scan
    property bool scanning: false

    function triggerScan() {
        if (!wifiDevice) return
        root.scanning = true
        wifiDevice.scannerEnabled = true
        scanTimeout.restart()
    }

    Timer {
        id: scanTimeout
        interval: 4000
        onTriggered: root.scanning = false
    }

    onAvailableNetworksChanged: {
        if (availableNetworks.length > 0) {
            root.scanning = false
            scanTimeout.stop()
        }
    }

    onVisibleChanged: if (visible) root.triggerScan()

    implicitWidth:  320
    implicitHeight: 400

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 0

        // Ethernet
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.get.popupItemHeight * 1.125
            color: Theme.get.popupItemBgOnColor
            radius: 15

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10

                Image {
                    source: root.wiredStatus === "connected"
                        ? Theme.get.icon("status/48", "nm-device-wired")
                        : Theme.get.icon("status/48", "network-offline")
                    sourceSize: Qt.size(42, 42)
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    opacity: root.wiredStatus === "connected" ? 1 : 0.5
                    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    Layout.alignment: Qt.AlignVCenter
                }

                ColumnLayout {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: -10

                    // Status
                    RowLayout {
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 10

                        Text {
                            text: "Ethernet"
                            color: root.wiredStatus === "connected" ? "#bdae93" : "#80bdae93"
                            Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutBounce } }
                            font.family: Theme.get.fontFamily
                            font.pixelSize: 22
                            font.weight: root.wiredStatus === "connected" ? 600 : 200
                            Behavior on font.weight { NumberAnimation { duration: 200; easing.type: Easing.InOutBounce } }
                        }

                        RowLayout {
                            spacing: 8
                            opacity: root.wiredStatus === "disconnected" ? 0 : 1
                            Layout.preferredWidth: root.wiredStatus === "disconnected" ? 0 : implicitWidth
                            clip: true

                            Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                            Behavior on Layout.preferredWidth { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

                            Text {
                                text: ""
                                color: root.wiredStatus === "connected" ? "#79740e" : "#80bdae93"
                                Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutBounce } }
                                font.family: Theme.get.fontFamily
                                font.pixelSize: 10
                                font.weight: root.wiredStatus === "connected" ? 600 : 200
                                Behavior on font.weight { NumberAnimation { duration: 200; easing.type: Easing.InOutBounce } }
                            }

                            Text {
                                text: {
                                    if (root.wiredStatus === "connected") return "Connected"
                                    if (root.wiredStatus === "connecting") return "Connecting.."
                                    return "Unavailable"
                                }
                                color: root.wiredStatus === "connected" ? "#79740e" : "#80bdae93"
                                Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutBounce } }
                                font.family: Theme.get.fontFamily
                                font.pixelSize: 18
                                font.weight: 200
                            }
                        }
                    }

                    // Interface
                    RowLayout {
                        opacity: root.wiredStatus === "disconnected" ? 0 : 1

                        Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                        Behavior on Layout.preferredHeight { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

                        LoadingCircle {
                            implicitWidth: 24; implicitHeight: 24   
                            Layout.alignment: Qt.AlignVCenter
                            Layout.rightMargin: 10
                            visible: root.wiredStatus === "connecting"
                            running: visible
                        }

                        Text {
                            text: "󱎔"
                            color: root.wiredStatus === "connected" ? "#928374" : "#80bdae93"
                            Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutBounce } }
                            font.family: Theme.get.fontFamily
                            font.pixelSize: 24
                        }

                        Text {
                            text: root.wiredInterface
                            color: root.wiredStatus === "connected" ? "#928374" : "#80bdae93"
                            Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutBounce } }
                            font.family: Theme.get.fontFamily
                            font.pixelSize: 18
                        }
                    }
                }
            }
        }

        Item { Layout.margins: 2.5 }

        // Wi-Fi toggle
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.get.popupItemHeight
            color: Theme.get.popupItemBgOnColor
            topLeftRadius: 15; topRightRadius: 15
            bottomLeftRadius: 5; bottomRightRadius: 5

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10

                Image {
                    source: root.connectionStatus === "connected"
                        ? Theme.get.icon("status/48", "notification-network-wireless")
                        : Theme.get.icon("status/48", "notification-network-wireless-disconnected")
                    sourceSize: Qt.size(36, 36)
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    opacity: root.connectionStatus === "connected" ? 1 : 0.5
                    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                }

                Item { Layout.rightMargin: 5 }

                Text {
                    text: "Wi-Fi"
                    color: root.connectionStatus === "connected" ? "#bdae93" : "#80bdae93"
                    font.family: Theme.get.fontFamily
                    font.pixelSize: 22
                    font.weight: root.connectionStatus === "connected" ? 600 : 200
                }

                Item { Layout.fillWidth: true }

                LoadingCircle {
                    implicitWidth: 24; implicitHeight: 24   
                    Layout.alignment: Qt.AlignVCenter
                    Layout.rightMargin: 10
                    visible: root.connectionStatus === "connecting"
                    running: visible
                }

                ToggleSwitch {
                    id: wifiToggle
                    checked: root.wifiEnabled
                    onToggled: newState => Networking.wifiEnabled = newState
                }
            }
        }

        Item { Layout.margins: 2.5 }

        // Current network
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.get.popupItemHeight
            Layout.topMargin: -1.25
            color: Theme.get.popupItemBgOnColor
            bottomLeftRadius: 15; bottomRightRadius: 15
            topLeftRadius: 5; topRightRadius: 5

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10

                Image {
                    source: {
                        if (root.connectionStatus === "connected") {
                            if (root.signalStrength >= 81) return Theme.get.icon("panel/22", "network-wireless-100")
                            if (root.signalStrength >= 61) return Theme.get.icon("panel/22", "network-wireless-80")
                            if (root.signalStrength >= 41) return Theme.get.icon("panel/22", "network-wireless-60")
                            if (root.signalStrength >= 21) return Theme.get.icon("panel/22", "network-wireless-40")
                            if (root.signalStrength >= 5)  return Theme.get.icon("panel/22", "network-wireless-20")
                            return Theme.get.icon("panel/22", "network-wireless-0")
                        }
                        if (root.connectionStatus === "unavailable")
                            return Theme.get.icon("panel/22", "network-wireless-offline")
                        return Theme.get.icon("panel/22", "network-wireless-acquiring")
                    }
                    sourceSize: Qt.size(36, 36)
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }

                Item { Layout.rightMargin: 5 }

                Column {
                    spacing: -2.5                    

                    Text {
                        text: {
                            if (root.connectionStatus === "connected" && root.ssid !== "") return root.ssid
                            if (root.connectionStatus === "connecting") return "Connecting"
                            return "Unavailable"
                        }
                        color: root.connectionStatus === "connected" ? "#bdae93" : "#80bdae93"
                        font.family: Theme.get.fontFamily
                        font.pixelSize: 20
                        font.weight: root.connectionStatus === "connected" ? 400 : 200
                    }

                    Text {
                        text: root.connectionStatus === "connected" ? WifiSecurityType.toString(root.currentWifiNetwork?.security) : ""
                        color: "#80a89984"
                        font.family: Theme.get.fontFamily
                        font.pixelSize: 12
                        font.weight: 200
                    }
                }
                Item { Layout.fillWidth: true }

                Image {
                    source: Theme.get.icon("emblems/48", "emblem-locked")
                    sourceSize: Qt.size(28, 28)
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    opacity: root.connectionStatus === "connected" && (root.currentWifiNetwork?.security ?? WifiSecurityType.Open) !== WifiSecurityType.Open ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }

                Image {
                    source: Theme.get.icon("emblems/48", "blueman-trusted-emblem")
                    sourceSize: Qt.size(28, 28)
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    opacity: root.connectionStatus === "connected" ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }
            }
        }

        Item { Layout.margins: 2.5 }

        // List header
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 10; Layout.rightMargin: 10
            Layout.topMargin: -5; Layout.bottomMargin: 5

            Text {
                text: "Available Networks"
                color: "#a0a89984"
                font.family: Theme.get.fontFamily
                font.pixelSize: 14
                font.weight: 200
            }

            Item { Layout.fillWidth: true }

            MouseArea {
                implicitHeight: 24; implicitWidth: 24
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                onClicked: root.triggerScan()
                Image {
                    source: Theme.get.icon("emblems/48", "emblem-dropbox-syncing")
                    sourceSize: Qt.size(24, 24)
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    opacity: parent.containsMouse ? 1 : 0.5
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }
            }
        }

        // Network list
        Item {
            id: networkListArea
            Layout.fillWidth: true
            Layout.fillHeight: true

            // Wi-Fi off
            Text {
                anchors.centerIn: parent
                text: "Wi-Fi is turned off"
                color: "#80a89984"
                font.family: Theme.get.fontFamily
                font.pixelSize: 16
                visible: !root.wifiEnabled
            }

            // Scanning
            RowLayout {
                anchors.centerIn: parent
                spacing: 10
                visible: root.scanning && root.wifiEnabled

                LoadingCircle { implicitHeight: 24; implicitWidth: 24; running: parent.visible }

                Text {
                    text: "Scanning..."
                    color: "#80a89984"
                    font.family: Theme.get.fontFamily
                    font.pixelSize: 22
                }
            }

            ListView {
                anchors.fill: parent
                clip: true
                spacing: 2.5
                model: root.availableNetworks
                visible: !root.scanning
                      && root.wifiEnabled
                      && root.availableNetworks.length > 0

                delegate: Rectangle {
                    id: netItem
                    required property var modelData
                    required property int index

                    readonly property int  sig:       Math.round((modelData.signalStrength ?? 0) * 100)
                    readonly property bool isSecured: (modelData.security ?? WifiSecurityType.Open) !== WifiSecurityType.Open

                    width: ListView.view.width
                    height: Theme.get.popupItemHeight
                    color: Theme.get.popupItemBgOnColor
                    topLeftRadius:     index === 0                        ? 15 : 5
                    topRightRadius:    index === 0                        ? 15 : 5
                    bottomLeftRadius:  index === ListView.view.count - 1 ? 15 : 5
                    bottomRightRadius: index === ListView.view.count - 1 ? 15 : 5

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: netItem.modelData.connect()
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10; anchors.rightMargin: 10

                        Image {
                            source: {
                                const s = netItem.sig
                                if (s >= 81) return Theme.get.icon("panel/22", "network-wireless-100")
                                if (s >= 61) return Theme.get.icon("panel/22", "network-wireless-80")
                                if (s >= 41) return Theme.get.icon("panel/22", "network-wireless-60")
                                if (s >= 21) return Theme.get.icon("panel/22", "network-wireless-40")
                                if (s >= 5)  return Theme.get.icon("panel/22", "network-wireless-20")
                                return Theme.get.icon("panel/22", "network-wireless-0")
                            }
                            sourceSize: Qt.size(32, 32)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }

                        Item { Layout.rightMargin: 5 }

                        ColumnLayout {
                            spacing: 0
                            Layout.alignment: Qt.AlignVCenter

                            Text {
                                text: netItem.modelData.name
                                color: "#bdae93"
                                font.family: Theme.get.fontFamily
                                font.pixelSize: 16
                            }
                            Text {
                                text: netItem.isSecured ? WifiSecurityType.toString(netItem.modelData.security) : "Open"
                                color: "#80a89984"
                                font.family: Theme.get.fontFamily
                                font.pixelSize: 12
                                font.weight: 200
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Image {
                            source: netItem.isSecured
                                ? Theme.get.icon("emblems/48", "emblem-locked")
                                : Theme.get.icon("emblems/48", "emblem-unlocked")
                            sourceSize: Qt.size(28, 28)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }
                    }
                }
            }
        }
    }
}
