import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root

    property string cpu: "--"
    property string ram: "--"
    property string gpu: "unknown"
    property string power: "--"
    property string batteryStatus: "Unknown"

    property bool gpuSleeping: gpu === "D3cold"
    property string command:
        "/usr/bin/python3 " +
        Qt.resolvedUrl("../scripts/telemetry.py")
            .toString().replace("file://", "")

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    Plasma5Support.DataSource {
        id: backend
        engine: "executable"
        connectedSources: []
        interval: 0

        onNewData: function(source, data) {
            disconnectSource(source)

            try {
                var result = JSON.parse(data.stdout)
                root.cpu = result.cpu + "%"
                root.ram = result.ram + "%"
                root.gpu = result.gpu
                root.batteryStatus = result.battery_status
                root.power = result.watts === null
                    ? "--"
                    : result.watts.toFixed(1) + " W"
            } catch (e) {
                console.warn("Violet Telemetry:", e)
            }
        }
    }

    Timer {
        interval: root.batteryStatus === "Discharging" ? 10000 : 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: backend.connectSource(root.command)
    }

    fullRepresentation: RowLayout {
        spacing: 14

        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        Layout.fillWidth: false

        component Indicator: RowLayout {
            property string glyph
            property string value
            property color accent

            spacing: 4

            Text {
                text: glyph
                color: accent
                font.family: "ComicShannsMono Nerd Font Mono"
                font.pixelSize: 23
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: value
                color: "#CDD6F4"
                font.family: "Inter"
                font.pixelSize: 14
                Layout.alignment: Qt.AlignVCenter
            }
        }

        Indicator {
            glyph: "\uf2db"
            value: "CPU " + root.cpu
            accent: "#CBA6F7"
        }

        Indicator {
            glyph: "󰍛"
            value: "RAM " + root.ram
            accent: "#B4BEFE"
        }

        Indicator {
            glyph: root.gpuSleeping ? "\uf186" : "\uf0e7"
            value: "GPU"
            accent: root.gpuSleeping
                ? "#A6E3A1"
                : "#F5C2E7"
        }

        Indicator {
            glyph: "\uf0e7"
            value: root.batteryStatus === "Discharging"
                ? root.power
                : "AC"
            accent: "#F9E2AF"
        }
    }
}
