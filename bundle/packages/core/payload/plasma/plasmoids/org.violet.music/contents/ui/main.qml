import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import QtQml.Models
import org.kde.plasma.private.mpris as Mpris

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    property var player: null

    property bool available: player !== null &&
        (player.playbackStatus === Mpris.PlaybackStatus.Playing ||
         player.playbackStatus === Mpris.PlaybackStatus.Paused)

    property string status: !player ? "" :
        player.playbackStatus === Mpris.PlaybackStatus.Playing
        ? "Playing" : "Paused"

    property string song: player ? player.track : ""
    property string artist: player ? player.artist : ""
    property string album: player ? player.album : ""
    property string artwork: player ? player.artUrl : ""
    property real duration: player ? player.length / 1000000 : 0
    property real position: player ? player.position / 1000000 : 0

    Mpris.Mpris2Model {
        id: mpris
    }

    Instantiator {
        id: players
        model: mpris

        delegate: QtObject {
            required property var container

            property bool matches: container !== null &&
                (String(container.identity).toLowerCase() === "feishin" ||
                 String(container.objectName).toLowerCase() === "feishin" ||
                 String(container.desktopEntry).toLowerCase() === "feishin")

            onMatchesChanged: Qt.callLater(root.selectPlayer)
            onContainerChanged: Qt.callLater(root.selectPlayer)
        }

        onObjectAdded: Qt.callLater(root.selectPlayer)
        onObjectRemoved: Qt.callLater(root.selectPlayer)
    }

    function selectPlayer() {
        var selected = null

        for (var i = 0; i < players.count; i++) {
            var entry = players.objectAt(i)

            if (entry && entry.matches) {
                selected = entry.container
                break
            }
        }

        root.player = selected
    }

    Component.onCompleted: Qt.callLater(root.selectPlayer)

    onPlayerChanged: {
        if (player)
            player.updatePosition()
    }

    Connections {
        target: root.player

        function onTrackChanged() {
            if (root.player)
                root.player.updatePosition()
        }

        function onPlaybackStatusChanged() {
            if (root.player)
                root.player.updatePosition()
        }
    }

    Timer {
        interval: 2000
        running: root.available && root.status === "Playing"
        repeat: true

        onTriggered: {
            if (root.player)
                root.player.updatePosition()
        }
    }

    function control(action) {
        if (!player)
            return

        switch (action) {
        case "previous":
            player.Previous()
            break
        case "play-pause":
            player.PlayPause()
            break
        case "next":
            player.Next()
            break
        }
    }

    function timeText(seconds) {
        var m = Math.floor(seconds / 60)
        var s = Math.floor(seconds % 60)
        return m + ":" + ("0" + s).slice(-2)
    }

    fullRepresentation: Item {
        implicitWidth: 480
        implicitHeight: 180

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 24
            anchors.rightMargin: 20
            spacing: 16

            visible: root.available

            Rectangle {
                Layout.preferredWidth: 120
                Layout.preferredHeight: 120
                Layout.alignment: Qt.AlignVCenter

                color: "#352747"

                Image {
                    anchors.fill: parent
                    source: root.artwork
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                Text {
                    text: root.status === "Playing"
                        ? "N O W  P L A Y I N G"
                        : "P A U S E D"

                    font.family: "Inter"
                    font.pixelSize: 12
                    font.letterSpacing: 2
                    color: "#E4DCF7"
                }

                Text {
                    Layout.fillWidth: true
                    text: root.song
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    font.family: "Inter"
                    font.pixelSize: 24
                    color: "#F5F0FF"
                }

                Text {
                    Layout.fillWidth: true
                    text: root.artist
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    font.family: "Inter"
                    font.pixelSize: 15
                    color: "#E4DCF7"
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 3
                    radius: 1.5
                    color: "#514C72"

                    Rectangle {
                        height: parent.height
                        radius: 1.5
                        color: "#F5F0FF"

                        width: root.duration > 0
                            ? parent.width * Math.max(
                                0, Math.min(
                                    1, root.position / root.duration
                                ))
                            : 0
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Text {
                        text: root.timeText(root.position)
                        color: "#E4DCF7"
                        font.pixelSize: 12
                    }

                    Item { Layout.fillWidth: true }

                    Repeater {
                        model: [
                            ["\uf048", "previous"],
                            [
                                root.status === "Playing"
                                    ? "\uf04c"
                                    : "\uf04b",
                                "play-pause"
                            ],
                            ["\uf051", "next"]
                        ]

                        delegate: Text {
                            required property var modelData

                            text: modelData[0]
                            font.family:
                                "ComicShannsMono Nerd Font Mono"
                            font.pixelSize: 24

                            color: mouse.containsMouse
                                ? "#CBA6F7"
                                : "#F5F0FF"

                            MouseArea {
                                id: mouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape:
                                    Qt.PointingHandCursor

                                onClicked:
                                    root.control(modelData[1])
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: root.timeText(root.duration)
                        color: "#E4DCF7"
                        font.pixelSize: 12
                    }
                }
            }
        }
    }
}
