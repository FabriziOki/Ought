import QtQuick
import QtQuick.Shapes
import "../../"

Shape {
    id: root
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer

    property real r: 12
    
    property color popupColor: Theme.get.popupBgColor
    // Screen edges
    property bool isAtLeftEdge: false
    property bool isAtRightEdge: false
    // 0 breaks the path
    readonly property real lR: isAtLeftEdge ? 0.001 : r
    readonly property real rR: isAtRightEdge ? 0.001 : r

    ShapePath {
        strokeWidth: -1
        fillColor: root.popupColor

        startX: -root.r
        startY: 0

        // Left scoop
        PathArc {
            x: 0; y: root.r
            radiusX: root.r; radiusY: root.r
            direction: PathArc.Clockwise
        }

        PathLine { x: 0; y: root.height - root.lR }

        // Bottom left
        PathArc {
            x: root.lR; y: root.height
            radiusX: root.lR; radiusY: root.lR
            direction: PathArc.Counterclockwise
        }

        PathLine { x: root.width - root.rR; y: root.height }

        // Bottom right
        PathArc {
            x: root.width; y: root.height - root.rR
            radiusX: root.rR; radiusY: root.rR
            direction: PathArc.Counterclockwise
        }

        PathLine { x: root.width; y: root.isAtRightEdge ? 0 : root.r }

        // Right scoop
        PathArc {
            x: root.isAtRightEdge ? root.width : root.width + root.r
            y: 0
            radiusX: root.rR; radiusY: root.rR
            direction: PathArc.Clockwise
        }        
    }
}
