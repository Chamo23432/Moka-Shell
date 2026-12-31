import QtQuick
import QtQuick.Shapes
import qs.config

Item {
    id: root
    property real size: 24
    width: size
    height: size
    rotation: 40

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: Theme.espresso
            strokeColor: "transparent"
            PathAngleArc {
                centerX: root.size / 2; centerY: root.size / 2
                radiusX: root.size * 0.34; radiusY: root.size * 0.47
                startAngle: 0; sweepAngle: 360
            }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.cream
            strokeWidth: root.size * 0.09
            capStyle: ShapePath.RoundCap
            startX: root.size * 0.5; startY: root.size * 0.14
            PathCubic {
                x: root.size * 0.5; y: root.size * 0.86
                control1X: root.size * 0.74; control1Y: root.size * 0.42
                control2X: root.size * 0.26; control2Y: root.size * 0.58
            }
        }
    }
}
