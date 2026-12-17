import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import "blocks" as Blocks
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
            WlrLayershell.keyboardFocus: popouts.pinned ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

            // Keyboard for pinned popouts, click outside closes
            HyprlandFocusGrab {
                windows: [bar]
                active: popouts.pinned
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

            Rectangle {
                id: highlight
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 35
                gradient: Theme.get.barGradient
                bottomLeftRadius: 0
                topRightRadius: 0
                topLeftRadius: 0
                bottomRightRadius: 0
                border.width: Theme.get.barBorderWidth
                border.color: Theme.get.barBorderColor
            }

            // Corners follow edge popouts
            InvertedCorner {
                anchors.left: parent.left
                y: 35 + (popouts.isAtLeftEdge ? popouts.height : 0)
            }
            InvertedCorner {
                rightSide: true
                anchors.right: parent.right
                y: 35 + (popouts.isAtRightEdge ? popouts.height : 0)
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

                    // Blocks.Test {id: test}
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
                target: NotificationManager

                function onActiveChanged() {
                    if (popouts.pinned) return
                    if (NotificationManager.active) {
                        popouts.currentName   = "toast"
                        // popouts.currentCenter =  notificationBlock.mapToItem(allBlocks, 0, 0).x + notificationBlock.width / 2
                        popouts.currentCenter =  bar.width / 2
                        popouts.hasCurrent    = true
                    } else {
                        if (popouts.currentName === "toast") {
                            popouts.hasCurrent = false
                        }
                    }
                }
            }

            Wrapper {
                id: popouts
                barWidth: bar.width
                onPinnedChanged: if (!pinned) closeDelay.start()

                x: {
                    const ideal = currentCenter - implicitWidth / 2
                    const maxX  = bar.width - implicitWidth 
                    // Snap to edges
                    const snap = Theme.get.barCornerRadius + 12
                    if (ideal <= snap) return 0;
                    if (ideal >= maxX - snap) return maxX;
                    
                    return ideal;
                }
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

                onPositionChanged: event => checkPopout(event.x)

                onExited: {
                    // Time to reach the popout
                    closeDelay.start()
                }
            }

            Timer {
                id: closeDelay
                interval: 100
                onTriggered: {
                    if (!popoutHover.hovered && !popouts.pinned) {
                        popouts.hasCurrent = false
                    }
                }
            }

            function checkPopout(x: real): void {
                function inBlock(item: Item): bool {
                    const left = item.mapToItem(allBlocks, 0, 0).x
                    return x >= left && x <= left + item.width
                }

                function centerOf(item: Item): real {
                    return item.mapToItem(allBlocks, 0, 0).x + item.width / 2
                }

                if (popouts.pinned) return
                closeDelay.stop()

                if (inBlock(soundBlock)) {
                    popouts.currentName   = "sound"
                    popouts.currentCenter = centerOf(soundBlock)
                    popouts.hasCurrent    = true
                } else if (inBlock(musicBlock)) {
                    popouts.currentName   = "music"
                    popouts.currentCenter = centerOf(musicBlock)
                    popouts.hasCurrent    = true
                } else if (inBlock(btBlock)) {
                    popouts.currentName   = "bluetooth"
                    popouts.currentCenter = centerOf(btBlock)
                    popouts.hasCurrent    = true
                } else if (inBlock(networkBlock)) {
                    popouts.currentName   = "network"
                    popouts.currentCenter = centerOf(networkBlock)
                    popouts.hasCurrent    = true
                } else if (inBlock(batteryBlock)) {
                    popouts.currentName   = "battery"
                    popouts.currentCenter = centerOf(batteryBlock)
                    popouts.hasCurrent    = true
                } else if (inBlock(notificationBlock)) {
                    popouts.currentName   = "notification"
                    popouts.currentCenter = centerOf(notificationBlock)
                    popouts.hasCurrent    = true
                } else {
                    closeDelay.start()
                }
            }
        }
    }
}
