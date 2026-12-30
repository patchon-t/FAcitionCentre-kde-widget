/*
 * Subtle (transparent until hovered) icon button, as in the Windows 11
 * flyout footer and slider rows.
 */
import QtQuick

Rectangle {
    id: button

    property string glyph
    property string tooltip
    property color iconColor: WinTheme.text
    property int iconSize: WinTheme.iconSize
    property bool hasFocusRing: true
    // false = plain icon: no hover fill, no click (tooltip still shows)
    property bool interactive: true

    property real pressOffset: 0       // px the icon moves sideways while pressed (back arrow)
    property real pressRotation: 0     // degrees it turns while pressed (gear)
    property bool spinning: false      // keeps turning (refresh while scanning)
    property real spinAngle: 0
    property real iconRotation: 0      // fixed rotation (sun follows the brightness)
    property bool popOnChange: false   // pop when the glyph changes

    signal clicked()

    implicitWidth: 36
    implicitHeight: 36
    radius: WinTheme.controlRadius
    color: !enabled || !interactive ? "transparent" : area.pressed ? WinTheme.subtlePressed : area.containsMouse ? WinTheme.subtleHover : "transparent"
    Behavior on color { ColorAnimation { duration: WinTheme.fast } }
    border.width: activeFocus && hasFocusRing ? 2 : 0
    border.color: WinTheme.text

    activeFocusOnTab: interactive
    Accessible.role: Accessible.Button
    Accessible.name: tooltip
    Accessible.onPressAction: button.clicked()
    Keys.onSpacePressed: button.clicked()
    Keys.onReturnPressed: button.clicked()

    FluentIcon {
        id: icon
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: area.pressed && button.interactive ? button.pressOffset : 0
        Behavior on anchors.horizontalCenterOffset { NumberAnimation { duration: WinTheme.normal; easing.type: Easing.BezierSpline; easing.bezierCurve: WinTheme.decelerate } }
        popOnChange: button.popOnChange
        rotation: button.iconRotation + turn + button.spinAngle
        property real turn: area.pressed && button.interactive ? button.pressRotation : 0
        Behavior on turn { NumberAnimation { duration: WinTheme.slow; easing.type: Easing.BezierSpline; easing.bezierCurve: WinTheme.decelerate } }
        width: button.iconSize
        height: button.iconSize
        glyph: button.glyph
        color: button.enabled ? button.iconColor : WinTheme.textDisabled
        opacity: area.pressed && button.interactive ? 0.8 : 1
        scale: area.pressed && button.interactive ? 0.9 : 1
        Behavior on scale { NumberAnimation { duration: WinTheme.fast } }
    }
    RotationAnimation {
        id: spin
        target: button
        property: "spinAngle"
        from: 0
        to: 360
        duration: 900
        loops: Animation.Infinite
        running: button.spinning && button.visible
        onStopped: button.spinAngle = 0
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: if (button.interactive) button.clicked()
    }
    WinToolTip {
        text: button.tooltip
        shown: area.containsMouse
    }
}
