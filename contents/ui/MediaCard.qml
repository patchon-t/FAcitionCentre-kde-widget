/*
 * Windows 11 media card above the quick settings: app, title, artist,
 * album art, previous / play-pause / next.
 */
import QtQuick
import org.kde.kirigami as Kirigami

WinCard {
    id: card

    // MprisSource (or null when the MPRIS plugin is unavailable)
    property var media: null
    readonly property bool active: media !== null && media.hasPlayer

    implicitWidth: WinTheme.flyoutWidth
    implicitHeight: 176

    Row {
        id: appRow
        x: WinTheme.padding
        y: 18
        spacing: 8
        Kirigami.Icon {
            anchors.verticalCenter: parent.verticalCenter
            width: 16
            height: 16
            source: card.media ? card.media.iconName : ""
            fallback: "media-playback-start"
        }
        WinText {
            anchors.verticalCenter: parent.verticalCenter
            text: card.media ? card.media.identity : ""
        }
    }

    readonly property string title: media ? media.title : ""
    onTitleChanged: trackAnim.restart()

    Column {
        id: track
        transform: Translate { id: trackShift }
        ParallelAnimation {   // new track: text glides in
            id: trackAnim
            NumberAnimation { target: track; property: "opacity"; from: 0; to: 1; duration: WinTheme.slow }
            NumberAnimation { target: trackShift; property: "x"; from: 16; to: 0; duration: WinTheme.open; easing.type: Easing.BezierSpline; easing.bezierCurve: WinTheme.decelerate }
        }
        anchors { left: parent.left; leftMargin: WinTheme.padding; right: art.left; rightMargin: 16 }
        y: 56
        spacing: 2
        WinText {
            width: parent.width
            text: card.title
            font.weight: Font.DemiBold
        }
        WinText {
            width: parent.width
            text: card.media ? card.media.artist : ""
            color: WinTheme.textSecondary
        }
    }

    Rectangle {
        id: art
        anchors { right: parent.right; rightMargin: WinTheme.padding }
        y: 48
        width: 58
        height: 58
        radius: WinTheme.controlRadius
        color: WinTheme.control
        visible: artImage.status === Image.Ready || oldArt.visible

        // The previous cover stays underneath while the new one fades in.
        readonly property string url: card.media ? card.media.artUrl : ""
        property string lastUrl: ""
        onUrlChanged: {
            oldArt.source = lastUrl
            lastUrl = url
            artImage.shown = false
            if (artImage.status === Image.Ready) artImage.shown = true
        }
        Image {
            id: oldArt
            anchors.fill: parent
            anchors.margins: 1
            visible: status === Image.Ready && artImage.opacity < 1 && art.url !== ""
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: 116
            sourceSize.height: 116
        }
        Image {
            id: artImage
            property bool shown: false
            onStatusChanged: if (status === Image.Ready) shown = true
            opacity: shown ? 1 : 0
            Behavior on opacity { enabled: artImage.shown; NumberAnimation { duration: WinTheme.slow } }
            anchors.fill: parent
            anchors.margins: 1
            source: art.url
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize.width: 116
            sourceSize.height: 116
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 118
        spacing: 26
        WinIconButton {
            width: 40
            height: 40
            glyph: "previous"
            tooltip: "Previous"
            pressOffset: -3
            enabled: card.media ? card.media.canPrevious : false
            onClicked: card.media.previous()
        }
        WinIconButton {
            width: 40
            height: 40
            glyph: card.media && card.media.playing ? "pause" : "play"
            popOnChange: true
            tooltip: card.media && card.media.playing ? "Pause" : "Play"
            enabled: card.media ? card.media.canPlayPause : false
            onClicked: card.media.playPause()
        }
        WinIconButton {
            width: 40
            height: 40
            glyph: "next"
            tooltip: "Next"
            pressOffset: 3
            enabled: card.media ? card.media.canNext : false
            onClicked: card.media.next()
        }
    }
}
