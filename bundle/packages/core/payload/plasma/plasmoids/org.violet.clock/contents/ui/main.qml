import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    property date now: new Date()

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    fullRepresentation: Item {
        implicitWidth: 700
        implicitHeight: 340

        Column {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 24
            spacing: 6

            Text {
                text: "S U M I R E"
                color: "#E4DCF7"
                font.family: "Inter"
                font.pixelSize: 28
                font.letterSpacing: 4
            }

            Text {
                text: Qt.formatTime(root.now, "HH:mm")
                color: "#F5F0FF"
                font.family: "Inter"
                font.weight: Font.ExtraLight
                font.pixelSize: 156
            }

            Text {
                text: Qt.formatDate(root.now, "dd . MM . yyyy")
                color: "#E4DCF7"
                font.family: "Inter"
                font.pixelSize: 28
                font.letterSpacing: 5
            }

            Rectangle {
                width: 420
                height: 1
                color: "#E4DCF7"
                opacity: 0.6
            }
        }
    }
}
