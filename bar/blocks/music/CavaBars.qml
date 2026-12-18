import QtQuick
import Quickshell.Io
import "../../../"

// Audio bars from cava's raw output
Item {
    id: root

    property bool running: true
    property int bars: 16
    property int fps: 60
    property real spacing: 2
    property color color: Theme.get.accent
    property var levels: []
    // Set when cava is not installed
    property bool missing: false

    readonly property string config: [
        "[general]", `framerate = ${fps}`, `bars = ${bars}`, "autosens = 1",
        "[input]", "method = pulse", "source = auto",
        "[output]", "method = raw", "raw_target = /dev/stdout", "data_format = ascii",
        "ascii_max_range = 100", "bar_delimiter = 59", "frame_delimiter = 10", "channels = mono",
        "[smoothing]", "noise_reduction = 77"
    ].join("\n")

    Process {
        running: root.running && root.visible && !root.missing
        // Config through a pipe, no file needed
        command: ["bash", "-c", "exec cava -p <(printf '%s\\n' \"$1\")", "bash", root.config]
        stdout: SplitParser {
            onRead: line => root.levels = line.split(";").slice(0, root.bars).map(Number)
        }
        onExited: code => {
            // 127: not installed
            if (code === 127) root.missing = true
            root.levels = []
        }
    }

    Row {
        id: row
        anchors.fill: parent
        spacing: root.spacing

        Repeater {
            model: root.bars

            Rectangle {
                required property int index
                readonly property real level: (root.levels[index] ?? 0) / 100
                width: (row.width - row.spacing * (root.bars - 1)) / root.bars
                height: Math.max(width, row.height * level)
                anchors.verticalCenter: parent.verticalCenter
                radius: width / 2
                color: root.color
            }
        }
    }
}
