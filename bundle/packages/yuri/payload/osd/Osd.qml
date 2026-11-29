/*
    SPDX-FileCopyrightText: 2014 Martin Klapetek <mklapetek@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts
import Violet.Yuri.Acrylic 1.0 as Acrylic
import org.kde.plasma.core as PlasmaCore

PlasmaCore.Dialog {
    location: PlasmaCore.Types.Floating
    type: PlasmaCore.Dialog.OnScreenDisplay
    outputOnly: true

    backgroundHints: PlasmaCore.Dialog.NoBackground
    color: "transparent"


    property alias timeout: osd.timeout
    property alias osdValue: osd.osdValue
    property alias osdMaxValue: osd.osdMaxValue
    property alias osdAdditionalText: osd.osdAdditionalText
    property alias icon: osd.icon
    property alias showingProgress: osd.showingProgress

    mainItem: Item {
        id: acrylicFrame

        implicitWidth: osd.Layout.preferredWidth
        implicitHeight: osd.Layout.preferredHeight

        width: implicitWidth
        height: implicitHeight

        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight

        Layout.minimumWidth: implicitWidth
        Layout.minimumHeight: implicitHeight

        Layout.maximumWidth: implicitWidth
        Layout.maximumHeight: implicitHeight

        Rectangle {
            anchors.fill: parent
            radius: 10

            color: Qt.rgba(
                25 / 255,
                21 / 255,
                34 / 255,
                blurController.blurAvailable ? 0.76 : 1.0
            )

            border.width: 1
            border.color: Qt.rgba(
                183 / 255,
                136 / 255,
                245 / 255,
                0.18
            )
        }

        Acrylic.BlurRegion {
            id: blurController
            anchors.fill: parent

            onBlurAvailableChanged: {
                console.info(
                    "Violet: Yuri blur available:",
                    blurAvailable
                )
            }
        }

        OsdItem {
            id: osd
            anchors.centerIn: parent
        }
    }
}
