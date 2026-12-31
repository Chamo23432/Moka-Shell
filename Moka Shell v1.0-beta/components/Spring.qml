import QtQuick

NumberAnimation {
    property real overshoot: 2.4
    duration: 620
    easing.type: Easing.OutBack
    easing.overshoot: overshoot
}
