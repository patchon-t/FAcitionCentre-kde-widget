/*
 * Windows-style scroll bar for a Flickable: a thin line that shows while
 * scrolling or hovering the list, and widens under the mouse. Drag it, or
 * click above / below it to scroll a page.
 */
import QtQuick

Item {
    id: bar

    required property Flickable flickable
    property bool hovered: false

    readonly property bool active: area.containsMouse || area.pressed
    readonly property real range: Math.max(0, flickable.contentHeight - flickable.height)
    visible: flickable.visibleArea.heightRatio < 1
    anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
    width: 12
    opacity: (flickable.moving || hovered || active) ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: WinTheme.slow } }

    function scrollTo(y) { flickable.contentY = flickable.originY + Math.max(0, Math.min(range, y)) }

    Rectangle {
        id: thumb
        anchors { right: parent.right; rightMargin: 2 }
        width: bar.active ? 6 : 2
        radius: width / 2
        height: Math.max(24, bar.flickable.visibleArea.heightRatio * bar.height)
        y: bar.range > 0 ? Math.max(0, Math.min(1, (bar.flickable.contentY - bar.flickable.originY) / bar.range)) * (bar.height - height) : 0
        color: area.pressed ? WinTheme.textSecondary : WinTheme.textTertiary
        Behavior on width { NumberAnimation { duration: WinTheme.normal; easing.type: Easing.OutCubic } }
    }
    NumberAnimation {
        id: pageAnim
        target: bar.flickable
        property: "contentY"
        duration: WinTheme.slow
        easing.type: Easing.OutCubic
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        property real grabOffset: -1
        onPressed: (mouse) => {
            pageAnim.stop()
            if (mouse.y >= thumb.y && mouse.y <= thumb.y + thumb.height) {
                grabOffset = mouse.y - thumb.y
            } else {
                grabOffset = -1
                const y = bar.flickable.contentY - bar.flickable.originY + (mouse.y < thumb.y ? -1 : 1) * bar.flickable.height
                pageAnim.to = bar.flickable.originY + Math.max(0, Math.min(bar.range, y))
                pageAnim.start()
            }
        }
        onPositionChanged: (mouse) => {
            if (pressed && grabOffset >= 0) {
                bar.scrollTo((mouse.y - grabOffset) / (bar.height - thumb.height) * bar.range)
            }
        }
    }
}
