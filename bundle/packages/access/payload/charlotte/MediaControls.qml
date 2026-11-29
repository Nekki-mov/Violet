/*
    SPDX-FileCopyrightText: 2016 Kai Uwe Broulik <kde@privat.broulik.de>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts

import org.kde.plasma.components 3.0 as PlasmaComponents3
import org.kde.plasma.extras 2.0 as PlasmaExtras
import org.kde.kirigami 2 as Kirigami
import org.kde.plasma.private.mpris as Mpris

Item {
    id: charlotteMedia

    // CHARLOTTE_MEDIA_V1

    readonly property bool hasMedia: instantiator.count > 0

    visible: hasMedia
    implicitHeight: 76
    implicitWidth: Kirigami.Units.gridUnit * 16

    Rectangle {
        anchors.fill: parent
        radius: 14
        antialiasing: true

        border.width: 1
        border.color: "#40cba6f7"

        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: "#24cba6f7"
            }
            GradientStop {
                position: 1.0
                color: "#60181825"
            }
        }
    }

    Component.onCompleted: {
        console.info("CHARLOTTE: Media V1 loaded")
    }

    Repeater {
        id: instantiator
        model: Mpris.MultiplexerModel { }

        RowLayout {
            id: controlsRow

            anchors.fill: parent
            anchors.margins: 10
            spacing: 5
            enabled: model.canControl

            Rectangle {
                Layout.preferredWidth: 40
                Layout.preferredHeight: 40
                Layout.alignment: Qt.AlignVCenter

                radius: 8
                color: "#313244"
                border.width: 1
                border.color: "#30cba6f7"

                Image {
                    id: albumArt

                    anchors.fill: parent
                    anchors.margins: 3

                    visible: status === Image.Ready
                    asynchronous: true
                    fillMode: Image.PreserveAspectFit
                    source: model.artUrl
                    sourceSize.height: height * Screen.devicePixelRatio
                }

                Text {
                    anchors.centerIn: parent
                    visible: albumArt.status !== Image.Ready

                    text: "\u266b"
                    font.pixelSize: 24
                    color: "#cba6f7"
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                spacing: 3

                PlasmaComponents3.Label {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    font.family: "Inter"
                    font.weight: Font.Medium
                    font.pixelSize: 14
                    color: "#cdd6f4" 
                    maximumLineCount: 1
                    text: model.track.length > 0
                            ? model.track
                            : (model.playbackStatus > Mpris.PlaybackStatus.Stopped
                                ? i18nd("plasma_shell_org.kde.plasma.desktop", "No title")
                                : i18nd("plasma_shell_org.kde.plasma.desktop", "No media playing"))
                    textFormat: Text.PlainText
                    wrapMode: Text.NoWrap
                }

                PlasmaExtras.DescriptiveLabel {
                    Layout.fillWidth: true
                    wrapMode: Text.NoWrap
                    elide: Text.ElideRight
                    // if no artist is given, show player name instead
                    text: model.artist || model.identity
                    textFormat: Text.PlainText
                    font.family: "Inter"
                    font.pixelSize: 11
                    color: "#a6adc8" 
                    maximumLineCount: 1
                }
            }

            PlasmaComponents3.ToolButton {
                Layout.preferredHeight: 30
                Layout.preferredWidth: 30
                icon.width: 18
                icon.height: 18
                visible: model.canGoBack || model.canGoNext
                enabled: model.canGoPrevious
                focusPolicy: Qt.TabFocus
                icon.name: LayoutMirroring.enabled ? "media-skip-forward" : "media-skip-backward"
                onClicked: {
                    fadeoutTimer.running = false
                    model.container.Previous()
                }
                Accessible.name: i18nd("plasma_shell_org.kde.plasma.desktop", "Previous track")
            }

            PlasmaComponents3.ToolButton {
                Layout.preferredHeight: 36
                Layout.preferredWidth: 36
                icon.width: 24
                icon.height: 24
                focusPolicy: Qt.TabFocus
                icon.name: model.playbackStatus === Mpris.PlaybackStatus.Playing ? "media-playback-pause" : "media-playback-start"
                onClicked: {
                    fadeoutTimer.running = false
                    model.container.PlayPause()
                }
                Accessible.name: i18nd("plasma_shell_org.kde.plasma.desktop", "Play or Pause media")
            }

            PlasmaComponents3.ToolButton {
                Layout.preferredHeight: 30
                Layout.preferredWidth: 30
                icon.width: 18
                icon.height: 18
                visible: model.canGoBack || model.canGoNext
                enabled: model.canGoNext
                focusPolicy: Qt.TabFocus
                icon.name: LayoutMirroring.enabled ? "media-skip-backward" : "media-skip-forward"
                Accessible.name: i18nd("plasma_shell_org.kde.plasma.desktop", "Next track")
                onClicked: {
                    fadeoutTimer.running = false
                    model.container.Next()
                }
            }
        }
    }
}
