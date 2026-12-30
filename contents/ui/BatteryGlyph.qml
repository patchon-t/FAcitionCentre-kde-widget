/*
 * Windows 11 battery glyph, drawn natively so it can be as wide as the
 * Fluent one: rounded outline, cap on the right, fill proportional to the
 * charge. Green with a plug over the top edge while plugged in, yellow with
 * energy saver, red when critically low.
 * Size it with `bodyHeight`; the plug sticks out above without moving the body.
 */
import QtQuick

Item {
    id: glyph

    property int percent: 0
    property bool charging: false       // plugged in: green + plug
    property bool saver: false          // energy saver: yellow
    property color color: WinTheme.text
    property real bodyHeight: 10

    // Judge by our own colour: the panel can be dark while the flyout is light.
    readonly property bool onDark: WinTheme.luminance(color) > 0.5
    readonly property color fillColor: charging ? (onDark ? "#6ccb5f" : "#0f7b0f")
                                     : percent <= 10 ? (onDark ? "#ff99a4" : "#c42b1c")
                                     : saver ? (onDark ? "#fce100" : "#eaa300")
                                     : color

    readonly property real bodyWidth: Math.round(bodyHeight * 1.8)
    readonly property real capWidth: Math.max(2, Math.round(bodyHeight * 0.18))
    readonly property real overhang: Math.ceil(bodyHeight * 0.45)

    implicitWidth: bodyWidth + capWidth
    implicitHeight: bodyHeight

    // Animated inputs of the painting.
    property real shownPercent: percent
    property real plug: charging ? 1 : 0          // 0 = pulled out, 1 = plugged in
    property color shownFill: fillColor
    Behavior on shownPercent { NumberAnimation { duration: WinTheme.slow; easing.type: Easing.OutCubic } }
    Behavior on plug { NumberAnimation { duration: WinTheme.slow * 1.6; easing.type: Easing.OutBack } }
    Behavior on shownFill { ColorAnimation { duration: WinTheme.slow } }

    onShownPercentChanged: canvas.requestPaint()
    onPlugChanged: canvas.requestPaint()
    onShownFillChanged: canvas.requestPaint()
    onColorChanged: canvas.requestPaint()
    onBodyHeightChanged: canvas.requestPaint()

    Canvas {
        id: canvas
        y: -glyph.overhang
        width: glyph.bodyWidth + glyph.capWidth
        height: glyph.bodyHeight + glyph.overhang

        function plugPath(g, u, cx, y, grow) {
            // Two prongs, a head tapering into the cord, and the cord.
            g.beginPath()
            g.rect(cx - 1.6 * u - grow, y - grow, 1.1 * u + 2 * grow, 2 * u + 2 * grow)
            g.rect(cx + 0.5 * u - grow, y - grow, 1.1 * u + 2 * grow, 2 * u + 2 * grow)
            g.fill()
            g.beginPath()
            g.moveTo(cx - 2.1 * u - grow, y + 1.8 * u - grow)
            g.lineTo(cx + 2.1 * u + grow, y + 1.8 * u - grow)
            g.lineTo(cx + 2.1 * u + grow, y + 3.8 * u + grow * 0.5)
            g.lineTo(cx + 0.6 * u + grow, y + 5.4 * u + grow * 0.5)
            g.lineTo(cx + 0.6 * u + grow, y + 8 * u + grow)
            g.lineTo(cx - 0.6 * u - grow, y + 8 * u + grow)
            g.lineTo(cx - 0.6 * u - grow, y + 5.4 * u + grow * 0.5)
            g.lineTo(cx - 2.1 * u - grow, y + 3.8 * u + grow * 0.5)
            g.closePath()
            g.fill()
        }

        onPaint: {
            const g = getContext("2d")
            g.reset()
            const h = glyph.bodyHeight, w = glyph.bodyWidth, top = glyph.overhang
            const u = h / 10
            const line = Math.max(1, Math.round(u))
            const r = h * 0.3

            g.strokeStyle = glyph.color
            g.lineWidth = line
            g.beginPath()
            g.roundedRect(line / 2, top + line / 2, w - line, h - line, r, r)
            g.stroke()

            g.fillStyle = glyph.color
            const capH = Math.round(h * 0.4)
            g.beginPath()
            g.roundedRect(w, top + (h - capH) / 2, glyph.capWidth, capH, u * 0.6, u * 0.6)
            g.fill()

            const inset = line + Math.max(1, Math.round(u))
            const full = w - 2 * inset
            const level = Math.max(0, Math.min(100, glyph.shownPercent)) / 100
            if (level > 0) {
                g.fillStyle = glyph.shownFill
                g.beginPath()
                g.roundedRect(inset, top + inset, Math.max(1.5 * u, full * level), h - 2 * inset, u, u)
                g.fill()
            }

            if (glyph.plug > 0.01) {
                const cx = w / 2
                const y = top - 3.4 * u - (1 - glyph.plug) * 3 * u
                g.globalAlpha = Math.min(1, glyph.plug)
                g.globalCompositeOperation = "destination-out"     // clear gap around the plug
                g.fillStyle = "#000000"
                plugPath(g, u, cx, y, u)
                g.globalCompositeOperation = "source-over"
                g.fillStyle = glyph.color
                plugPath(g, u, cx, y, 0)
            }
        }
    }
}
