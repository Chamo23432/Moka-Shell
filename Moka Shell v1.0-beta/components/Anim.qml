import QtQuick
import qs.config

NumberAnimation {
    duration: Theme.slow
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Theme.curve
}
