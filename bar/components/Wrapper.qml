pragma ComponentBehavior: Bound

import QtQuick
import "../../"

Item {
    id: root

    // Set by Bar.qml
    property string currentName: ""
    property real currentCenter: 0
    property bool hasCurrent: false
    property bool pinned: false
    // Opened by click, stays until a click outside
    property bool held: false
    property real barWidth: 0

    // Final size, before animating
    property real targetWidth: 0
    readonly property real contentWidth: content.item?.implicitWidth ?? 0
    readonly property real targetHeight: hasCurrent ? (content.item?.implicitHeight ?? 0) : 0

    // Keep the last width while closing
    onContentWidthChanged: if (contentWidth > 0) targetWidth = contentWidth
    onHasCurrentChanged: {
        if (hasCurrent) return
        pinned = false
        held = false
    }

    // Animation
    readonly property int easingType: Easing.OutExpo
    readonly property int animationDuration: 375
    readonly property bool open: height > 1

    x: {
        const ideal = currentCenter - targetWidth / 2
        const maxX = barWidth - targetWidth
        // Snap to edges
        const snap = Theme.get.barCornerRadius * 2
        if (ideal <= snap) return 0
        if (ideal >= maxX - snap) return maxX
        return ideal
    }
    implicitWidth: targetWidth
    implicitHeight: targetHeight
    visible: implicitHeight > 0

    // Slide between popouts, but not when opening
    Behavior on x {
        enabled: root.open
        NumberAnimation { duration: root.animationDuration; easing.type: root.easingType }
    }
    Behavior on implicitWidth {
        enabled: root.open
        NumberAnimation { duration: root.animationDuration; easing.type: root.easingType }
    }
    Behavior on implicitHeight {
        NumberAnimation { duration: root.animationDuration; easing.type: root.easingType }
    }

    Item {
        anchors.fill: parent
        clip: true

        Loader {
            id: content
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            // Stay until closed
            active: root.hasCurrent || root.implicitHeight > 0
            sourceComponent: Content { wrapper: root }
        }
    }
}
