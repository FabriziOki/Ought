import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import "blocks" as Blocks
import "blocks/osd"
import "blocks/music"        as Music
import "blocks/network"      as Network
import "blocks/bluetooth"    as Bluetooth
import "blocks/battery"      as Battery
import "blocks/sound"        as Sound
import "blocks/notification" as Notification
import "blocks/middle"       as Middle
import "components"
import "../"

Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar

            property var modelData
            screen: modelData

            // Full height so popouts fit
            implicitHeight: screen.height
            color: "transparent"

            WlrLayershell.exclusiveZone: 35
            WlrLayershell.keyboardFocus: popouts.pinned || popouts.held ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

            // Pinned or held popouts close on a click outside
            HyprlandFocusGrab {
                windows: [bar]
                active: popouts.pinned || popouts.held
                onCleared: popouts.hasCurrent = false
            }

            // Clickable areas
            mask: Region {
                // Bar
                Region {
                    x: 0; y: 0
                    width: bar.width; height: 35
                    intersection: Intersection.Combine
                }
                // Popout
                Region {
                    x: popouts.x; y: popouts.y
                    width: popouts.implicitWidth; height: popouts.implicitHeight
                    intersection: Intersection.Combine
                }
            }

            visible: true

            margins {
                top: 0
                left: 0
                right: 0
            }

            IpcHandler {
                target: "bar"
                function toggleVis(): void { bar.visible = !bar.visible }
            }

            anchors {
                top: Theme.get.onTop
                bottom: !Theme.get.onTop
                left: true
                right: true
            }

            BarShape {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                popup: popouts
            }

            Item {
                id: allBlocks
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 35

                // Left
                RowLayout {
                    id: leftBlocks
                    spacing: 0
                    anchors.left: parent.left
                    anchors.leftMargin: 4
                    anchors.verticalCenter: parent.verticalCenter

                    Blocks.Workspaces {}
                }

                // Center
                RowLayout {
                    id: centerBlocks
                    spacing: 0
                    anchors.centerIn: parent

                    Middle.Middle {}
                    // Blocks.SystemTray {}
                }

                // Right
                RowLayout {
                    id: rightBlocks
                    spacing: 0
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter

                    Music.Music     { id: musicBlock }
                    Sound.Sound { id: soundBlock }
                    Bluetooth.Bluetooth { id: btBlock }
                    Network.Network { id: networkBlock }
                    Item { Layout.leftMargin: 8 }
                    Battery.Battery { id: batteryBlock }
                    Notification.Notification { id: notificationBlock; rightPadding: 10 }
                }
            }

            Connections {
                target: Osd

                function onShowingChanged() {
                    if (Osd.showing) bar.showOsd()
                    else if (popouts.currentName === "osd") popouts.hasCurrent = false
                }
            }

            Connections {
                target: NotificationManager

                function onActiveChanged() {
                    if (NotificationManager.active) bar.showToast()
                    else if (popouts.currentName === "toast") popouts.hasCurrent = false
                }
                // Next toast in the queue
                function onCurrentChanged() {
                    if (NotificationManager.active) bar.showToast()
                }
            }

            Wrapper {
                id: popouts
                barWidth: bar.width
                onPinnedChanged: if (!pinned) closeDelay.start()
                // Back to a toast that is still showing
                onHasCurrentChanged: if (!hasCurrent && NotificationManager.active) bar.showToast()

                y: 35
                HoverHandler {
                    id: popoutHover
                    onHoveredChanged: {
                        if (hovered) {
                            closeDelay.stop()
                        } else {
                            closeDelay.start()
                        }
                    }
                }
            }

            MouseArea {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 35
                hoverEnabled: true
                acceptedButtons: Qt.NoButton
                propagateComposedEvents: true

                onPositionChanged: event => {
                    BarHover.block = bar.blockAt(event.x, event.y)
                    checkPopout(event.x)
                }

                onExited: {
                    BarHover.block = null
                    // Time to reach the popout
                    closeDelay.start()
                }
            }

            Timer {
                id: closeDelay
                interval: 100
                onTriggered: {
                    if (!popoutHover.hovered && !popouts.pinned && !popouts.held)
                        popouts.hasCurrent = false
                }
            }

            function showToast(): void {
                if (popouts.pinned || popouts.held) return
                // Toast waits for the OSD
                if (popouts.hasCurrent && popouts.currentName === "osd") return
                popouts.currentName = "toast"
                popouts.currentCenter = bar.width / 2
                popouts.hasCurrent = true
            }

            // Not over a popout opened by hover or click
            function showOsd(): void {
                if (popouts.pinned || popouts.held) return
                if (popouts.hasCurrent && !["toast", "osd"].includes(popouts.currentName)) return
                popouts.currentName = "osd"
                popouts.currentCenter = bar.width / 2
                popouts.hasCurrent = true
            }

            // hover: also opens on hover, otherwise only on click
            readonly property var popoutBlocks: [
                { item: musicBlock, name: "music", hover: true },
                { item: soundBlock, name: "sound", hover: true },
                { item: btBlock, name: "bluetooth", hover: false },
                { item: networkBlock, name: "network", hover: false },
                { item: batteryBlock, name: "battery", hover: true },
                { item: notificationBlock, name: "notification", hover: false }
            ]

            Component.onCompleted: {
                for (const b of popoutBlocks) b.item.leftClicked.connect(() => clickPopout(b))
            }

            function blockAt(x: real, y: real): Item {
                let item = allBlocks.childAt(x, y)
                let found = null
                while (item) {
                    if (item instanceof BarBlock) found = item
                    const p = item.mapFromItem(allBlocks, x, y)
                    item = item.childAt(p.x, p.y)
                }
                return found
            }

            function openPopout(b): void {
                popouts.currentName = b.name
                popouts.currentCenter = b.item.mapToItem(allBlocks, 0, 0).x + b.item.width / 2
                popouts.hasCurrent = true
            }

            // Toggles, and keeps it open until a click outside
            function clickPopout(b): void {
                closeDelay.stop()
                if (popouts.hasCurrent && popouts.currentName === b.name && popouts.held) {
                    popouts.hasCurrent = false
                    return
                }
                popouts.pinned = false
                openPopout(b)
                popouts.held = true
            }

            function checkPopout(x: real): void {
                if (popouts.pinned || popouts.held) return
                closeDelay.stop()

                const b = popoutBlocks.find(b => {
                    const left = b.item.mapToItem(allBlocks, 0, 0).x
                    return b.hover && x >= left && x <= left + b.item.width
                })
                if (b) openPopout(b)
                else closeDelay.start()
            }
        }
    }
}
