import QtQuick
import Quickshell.Services.UPower
import "../../components"

BarBlock {
    id: root

    property string iconPath: "/home/oki/.local/share/icons/Gruvbox-Plus-Dark/panel/24/"
    // displayDevice is UPower's aggregate battery: always present, never a line-power adapter
    property UPowerDevice battery: UPower.displayDevice
    property string p: "-profile-" + PowerProfile.toString(PowerProfiles.profile).toLowerCase().replace("powersaver", "powersave")
    property string s: battery.state === UPowerDeviceState.Charging ? "-charging" : ""
    property int pct: Math.round(battery.percentage * 100)
    property string level: {
        // icons exist in steps of 10: 000, 010 … 100
        if (pct <= 5) return "000"
        const step = Math.min(100, Math.ceil(pct / 10) * 10)
        return String(step).padStart(3, "0")
    }
    visible: battery.isLaptopBattery

    content: Row {
        spacing: 5
        anchors.verticalCenter: parent.verticalCenter

        Image {
            width: 29; height: 29
            anchors.verticalCenter: parent.verticalCenter
            sourceSize: Qt.size(128, 128)
            fillMode: Image.PreserveAspectFit
            smooth: true
            source: `file://${root.iconPath}battery-${root.level}${root.s}${root.p}.svg`
        }

        BarText {
            symbolText: `${root.pct}%`
            anchors.verticalCenter: parent.verticalCenter
            color: "#ebdbb2"
        }
    }
}
