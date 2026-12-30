/*
 * Smooth mouse-wheel scrolling for a Flickable: each notch glides the content
 * instead of jumping. Touchpads keep Qt's own pixel-precise scrolling.
 */
import QtQuick

WheelHandler {
    id: handler

    required property Flickable flickable
    property real notch: 96          // px per wheel notch
    property real goal: 0

    acceptedDevices: PointerDevice.Mouse
    onWheel: (event) => {
        const f = flickable
        const min = f.originY
        const max = Math.max(min, f.originY + f.contentHeight - f.height)
        const start = glide.running ? goal : f.contentY
        goal = Math.max(min, Math.min(max, start - event.angleDelta.y / 120 * notch))
        glide.stop()
        glide.to = goal
        glide.start()
    }

    property NumberAnimation glide: NumberAnimation {
        target: handler.flickable
        property: "contentY"
        duration: WinTheme.slow
        easing.type: Easing.OutCubic
    }
}
