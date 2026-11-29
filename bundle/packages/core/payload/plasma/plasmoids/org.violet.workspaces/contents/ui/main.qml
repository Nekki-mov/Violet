import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.taskmanager as TaskManager
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    TaskManager.VirtualDesktopInfo {
        id: desktops
    }

    Plasma5Support.DataSource {
        id: executor
        engine: "executable"
        connectedSources: []
        interval: 0

        onNewData: function(source, data) {
            disconnectSource(source)
        }
    }

    fullRepresentation: RowLayout {
        spacing: 9

        Layout.minimumWidth: implicitWidth + 16
        Layout.preferredWidth: implicitWidth + 16

        Item {
            Layout.preferredWidth: 4
        }

        Repeater {
            model: desktops.desktopIds

            delegate: Item {
                id: workspace

                required property var modelData
                required property int index

                property bool active:
                    modelData === desktops.currentDesktop

                Layout.preferredWidth: active ? 28 : 12
                Layout.fillHeight: true

                Behavior on implicitWidth {
                    NumberAnimation {
                        duration: 160
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: workspace.active ? 26 : 9
                    height: 9
                    radius: height / 2

                    color: workspace.active
                        ? "#CBA6F7"
                        : mouse.containsMouse
                            ? "#B4BEFE"
                            : "#67587F"

                    Behavior on width {
                        NumberAnimation {
                            duration: 180
                            easing.type: Easing.OutCubic
                        }
                    }

                    Behavior on color {
                        ColorAnimation {
                            duration: 150
                        }
                    }
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: executor.connectSource(
                        "/usr/bin/busctl --user call " +
                        "org.kde.KWin /KWin " +
                        "org.kde.KWin setCurrentDesktop i " +
                        (workspace.index + 1)
                    )
                }

                QQC2.ToolTip.visible: mouse.containsMouse
                QQC2.ToolTip.delay: 500
                QQC2.ToolTip.text:
                    desktops.desktopNames[index] || ""
            }
        }

        Item {
            Layout.preferredWidth: 4
        }

        Rectangle {
            Layout.preferredWidth: 1
            Layout.preferredHeight: 17
            Layout.alignment: Qt.AlignVCenter
            color: "#514362"
        }

        Item {
            Layout.preferredWidth: 4
        }
    }
}
