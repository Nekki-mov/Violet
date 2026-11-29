import QtQuick
import QtMultimedia

Item {
    id: voice
    property int nextClip: 0
    readonly property bool busy: first.playing || second.playing

    SoundEffect {
        id: first
        source: Qt.resolvedUrl("assets/voice/uguu-01.wav")
        volume: 0.7
        loops: 1
    }

    SoundEffect {
        id: second
        source: Qt.resolvedUrl("assets/voice/uguu-02.wav")
        volume: 0.7
        loops: 1
    }

    function playNext() {
        if (busy)
            return

        const clip = nextClip === 0 ? first : second
        if (clip.status !== SoundEffect.Ready) {
            console.warn("Ayu: Uguu audio not ready", clip.status)
            return
        }

        clip.play()
        nextClip = 1 - nextClip
        console.info("Ayu: Uguu " + (nextClip === 1 ? "01" : "02"))
    }
}
