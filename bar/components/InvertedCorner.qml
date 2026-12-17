import QtQuick
import QtQuick.Shapes
import "../../"

// Same curve as Hyprland corners
Shape {
    id: root

    property bool rightSide: false
    property real r: Theme.get.barCornerRadius
    property real power: Theme.get.barCornerPower
    property color fillColor: Theme.get.popupBgColor

    width: r
    height: r
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeWidth: -1
        fillColor: root.fillColor

        PathPolyline {
            path: {
                const r = root.r
                const e = 2 / root.power
                const steps = 48
                const mx = x => root.rightSide ? r - x : x

                const pts = [Qt.point(mx(0), 0)]
                for (let i = 0; i <= steps; i++) {
                    const t = (i / steps) * Math.PI / 2
                    const x = r - r * Math.pow(Math.max(0, Math.cos(t)), e)
                    const y = r - r * Math.pow(Math.max(0, Math.sin(t)), e)
                    pts.push(Qt.point(mx(x), y))
                }
                pts.push(Qt.point(mx(0), 0))
                return pts
            }
        }
    }
}
