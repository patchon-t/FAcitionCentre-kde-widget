/*
 * One of the bundled Fluent-style line icons (contents/icons/qs-<glyph>.svg;
 * the prefix keeps the icon theme from substituting its own "hotspot" etc.),
 * recoloured to `color`. With `popOnChange`, it pops when the glyph changes.
 */
import QtQuick
import org.kde.kirigami as Kirigami

Kirigami.Icon {
    id: icon

    property string glyph
    property bool popOnChange: false

    function pop() { popAnim.restart() }
    onGlyphChanged: if (popOnChange) pop()

    implicitWidth: WinTheme.iconSize
    implicitHeight: WinTheme.iconSize
    source: glyph !== "" ? Qt.resolvedUrl("../icons/qs-" + glyph + ".svg") : ""
    isMask: true
    color: WinTheme.text
    smooth: true

    // A transform, so users of the icon stay free to animate `scale`.
    transform: Scale {
        id: popScale
        origin.x: icon.width / 2
        origin.y: icon.height / 2
        yScale: xScale
    }
    NumberAnimation {
        id: popAnim
        target: popScale
        property: "xScale"
        from: 0.7
        to: 1
        duration: WinTheme.slow
        easing.type: Easing.OutBack
    }
}
