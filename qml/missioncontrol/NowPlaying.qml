import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import qs
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.services

/** Media widget in the style of the gauges. Same mouse actions as the stock one. */
MouseArea {
    id: root

    readonly property MprisPlayer player: MprisController.activePlayer
    readonly property bool hasTrack: (player?.trackTitle ?? "").length > 0

    implicitWidth: dial.width + 160
    implicitHeight: Appearance.sizes.barHeight
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton | Qt.BackButton | Qt.ForwardButton
    onPressed: event => {
        if (event.button === Qt.LeftButton)
            GlobalStates.mediaControlsOpen = !GlobalStates.mediaControlsOpen;
        else if (event.button === Qt.MiddleButton)
            MprisController.togglePlaying();
        else if (event.button === Qt.BackButton)
            MprisController.previous();
        else
            MprisController.next();
    }

    Connections {
        target: GlobalStates
        function onMediaControlsOpenChanged() {
            const window = root.QsWindow.window;
            if (GlobalStates.mediaControlsOpen && window?.screen?.name === Hyprland.focusedMonitor?.name)
                Telemetry.mediaX = root.mapToItem(null, 0, 0).x;
        }
    }

    Timer {
        running: root.player?.playbackState === MprisPlaybackState.Playing
        interval: 3000
        repeat: true
        onTriggered: root.player?.positionChanged()
    }

    TelemetryGauge {
        id: dial
        anchors.verticalCenter: parent.verticalCenter
        showDetail: false
        icon: root.player?.isPlaying ? "pause" : root.hasTrack ? "play_arrow" : "music_note"
        value: (root.player?.length ?? 0) > 0 ? root.player.position / root.player.length : 0
    }

    Column {
        visible: root.width >= dial.width + 60
        anchors {
            left: dial.right
            leftMargin: 6
            right: parent.right
            verticalCenter: parent.verticalCenter
        }

        StyledText {
            width: parent.width
            elide: Text.ElideRight
            text: root.hasTrack && root.player.trackArtist ? root.player.trackArtist : "MEDIA"
            color: Appearance.colors.colSubtext
            font.pixelSize: 10
            font.letterSpacing: 1
            font.weight: Font.Bold
            font.capitalization: Font.AllUppercase
        }
        StyledText {
            width: parent.width
            elide: Text.ElideRight
            text: root.hasTrack ? StringUtils.cleanMusicTitle(root.player.trackTitle) : "STANDBY"
            color: Appearance.m3colors.m3onBackground
            font.pixelSize: 13
        }
    }
}
