/*
 * Windows 11 indeterminate progress bar: a short and a long accent segment
 * chasing each other (shown under sub-page headers while scanning).
 */
import QtQuick

Item {
    id: bar

    property bool running: false

    implicitHeight: 3
    clip: true
    opacity: running ? 1 : 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: WinTheme.normal } }

    component Segment: Rectangle {
        height: bar.height
        radius: height / 2
        color: WinTheme.accent
        x: -width
    }
    Segment { id: first; width: bar.width * 0.4 }
    Segment { id: second; width: bar.width * 0.6 }

    SequentialAnimation {
        running: bar.visible
        loops: Animation.Infinite
        ScriptAction { script: { first.x = -first.width; second.x = -second.width } }
        ParallelAnimation {
            NumberAnimation { target: first; property: "x"; from: -first.width; to: bar.width; duration: 1200; easing.type: Easing.InOutSine }
            SequentialAnimation {
                PauseAnimation { duration: 750 }
                NumberAnimation { target: second; property: "x"; from: -second.width; to: bar.width; duration: 1200; easing.type: Easing.InOutSine }
            }
        }
    }
}
