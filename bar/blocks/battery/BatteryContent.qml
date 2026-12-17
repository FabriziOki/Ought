pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../../components"
import "../../../"

Item {
    id: root

    required property Item wrapper

    property var battery: UPower.displayDevice
    // displayDevice has no health
    property var healthDevice: UPower.devices.values.find(d => d.isLaptopBattery && d.healthSupported) ?? null

    readonly property int pct: Math.round(battery.percentage * 100)
    readonly property int health: Math.round(healthDevice?.healthPercentage ?? 0)
    readonly property bool charging: battery.state === UPowerDeviceState.Charging
    readonly property bool discharging: battery.state === UPowerDeviceState.Discharging
    readonly property bool low: pct <= 15 && !charging
    readonly property real timeLeft: charging ? battery.timeToFull : battery.timeToEmpty

    function formatTime(s: real): string {
        // 0 until UPower has an estimate
        if (s <= 0) return "..."
        const h = Math.floor(s / 3600)
        const m = Math.floor(s % 3600 / 60)
        return h > 0 ? `${h}h ${m}m` : `${m}m`
    }

    implicitWidth: 340
    implicitHeight: layout.implicitHeight + Theme.get.popupPadding * 2

    ColumnLayout {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.get.popupPadding
        spacing: Theme.get.popupGap

        // Charge
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 72
            radius: Theme.get.cardRadius
            color: Theme.get.popupItemBgOnColor

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: `${root.pct}%`
                        color: root.low ? Theme.get.error : Theme.get.textColor
                        font.family: Theme.get.fontFamily
                        font.pixelSize: 24
                        font.weight: 700
                    }
                    Caption {
                        text: {
                            switch (root.battery.state) {
                            case UPowerDeviceState.Charging: return "Charging"
                            case UPowerDeviceState.Discharging: return "On battery"
                            case UPowerDeviceState.FullyCharged: return "Fully charged"
                            case UPowerDeviceState.PendingCharge: return "Plugged in, not charging"
                            case UPowerDeviceState.Empty: return "Empty"
                            default: return ""
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 8
                    radius: 4
                    color: Theme.get.progressBarBg

                    Rectangle {
                        width: Math.max(height, parent.width * Math.min(1, root.battery.percentage))
                        height: parent.height
                        radius: parent.radius
                        color: root.low ? Theme.get.error : Theme.get.accent
                    }
                }
            }
        }

        // Stats
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.get.popupGap

            StatTile {
                visible: root.charging || root.discharging
                value: root.formatTime(root.timeLeft)
                label: root.charging ? "Until full" : "Time left"
            }
            StatTile {
                visible: root.healthDevice !== null
                value: `${root.health}%`
                label: "Health"
                valueColor: root.health < 60 ? Theme.get.error : Theme.get.textColor
            }
            StatTile {
                value: `${root.charging ? "+" : root.discharging ? "-" : ""}${Math.abs(root.battery.changeRate).toFixed(1)} W`
                label: "Power"
            }
        }

        // Profiles
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 42
            radius: Theme.get.cardRadius
            color: Theme.get.popupItemBgOnColor

            RowLayout {
                anchors.fill: parent
                anchors.margins: 4
                spacing: 4

                ProfileTab {
                    visible: PowerProfiles.hasPerformanceProfile
                    profile: PowerProfile.Performance
                    label: "Power"
                    icon: "battery-profile-performance"
                }
                ProfileTab {
                    profile: PowerProfile.Balanced
                    label: "Balanced"
                    icon: "battery-profile-balanced"
                }
                ProfileTab {
                    profile: PowerProfile.PowerSaver
                    label: "Quiet"
                    icon: "battery-profile-powersave"
                }
            }
        }
    }
}
