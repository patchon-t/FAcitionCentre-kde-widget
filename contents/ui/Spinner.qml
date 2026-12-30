/* WinUI progress ring: an arc that grows and shrinks while it rotates. */
import QtQuick
import QtQuick.Shapes

Item {
    id: spinner
    property bool running: true
    property real sweep: 20
    implicitWidth: WinTheme.iconSize
    implicitHeight: WinTheme.iconSize
    visible: running

    Shape {
        id: ring
        width: 16
        height: 16
        anchors.centerIn: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: WinTheme.accent
            strokeWidth: 2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: 8; centerY: 8; radiusX: 6.5; radiusY: 6.5; startAngle: -90; sweepAngle: spinner.sweep }
        }
        RotationAnimation on rotation { from: 0; to: 360; duration: 900; loops: Animation.Infinite; running: spinner.visible }
    }
    SequentialAnimation on sweep {
        running: spinner.visible
        loops: Animation.Infinite
        NumberAnimation { from: 20; to: 220; duration: 900; easing.type: Easing.InOutSine }
        NumberAnimation { from: 220; to: 20; duration: 900; easing.type: Easing.InOutSine }
    }
}
