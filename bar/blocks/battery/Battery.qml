import QtQuick
import Quickshell.Services.UPower
import "../../components"
import "../../../"

BarBlock {
    id: root

    property UPowerDevice battery: UPower.displayDevice
    property string p: "-profile-" + PowerProfile.toString(PowerProfiles.profile).toLowerCase().replace("powersaver", "powersave")
    property string s: battery.state === UPowerDeviceState.Charging ? "-charging" : ""
    property int pct: Math.round(battery.percentage * 100)
    property string level: {
        // Icons go in steps of 10
        if (pct <= 5) return "000"
        const step = Math.min(100, Math.ceil(pct / 10) * 10)
        return String(step).padStart(3, "0")
    }
    visible: battery.isLaptopBattery

    content: Row {
        spacing: 5
        anchors.verticalCenter: parent.verticalCenter

        Image {
            width: Theme.get.scaled(29); height: width
            anchors.verticalCenter: parent.verticalCenter
            sourceSize: Qt.size(128, 128)
            fillMode: Image.PreserveAspectFit
            smooth: true
            source: Theme.get.icon("panel/24", `battery-${root.level}${root.s}${root.p}`)
        }

        BarText {
            symbolText: `${root.pct}%`
            anchors.verticalCenter: parent.verticalCenter
            color: "#ebdbb2"
        }
    }
}
