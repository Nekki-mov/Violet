/*
    SPDX-FileCopyrightText: 2014 Martin Klapetek <mklapetek@kde.org>
    SPDX-FileCopyrightText: 2019 Kai Uwe Broulik <kde@broulik.de>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Window
import QtQuick.Layouts

import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: root

    // Yuri entrance animation
    readonly property bool yuriWindowVisible:
        !!root.Window.window && root.Window.window.visible

    transform: Translate {
        id: yuriOffset
        y: 0
    }

    onYuriWindowVisibleChanged: {
        if (!yuriEntrance || !yuriOffset)
            return

        yuriEntrance.stop()

        root.opacity = 1
        yuriOffset.y = 0

        if (yuriWindowVisible &&
            Kirigami.Units.longDuration > 1) {
            root.opacity = 0.35
            yuriOffset.y = 6
            yuriEntrance.start()
        }
    }

    ParallelAnimation {
        id: yuriEntrance

        NumberAnimation {
            target: root
            property: "opacity"
            to: 1
            duration: Math.min(
                120, Kirigami.Units.longDuration)
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: yuriOffset
            property: "y"
            to: 0
            duration: Math.min(
                120, Kirigami.Units.longDuration)
            easing.type: Easing.OutCubic
        }
    }


    // Native KDE OSD interface
    property int timeout: 1800
    property var osdValue
    property int osdMaxValue: 100
    property string osdAdditionalText: ""
    property string icon
    property bool showingProgress: false

    readonly property bool brightness:
        icon.startsWith("video-display-brightness")

    readonly property bool keyboardBrightness:
        icon.startsWith("input-keyboard-brightness")

    readonly property bool microphone:
        icon.startsWith("microphone-sensitivity")

    readonly property bool volume:
        icon.startsWith("audio-volume")

    readonly property real progressValue:
        showingProgress ? Number(osdValue) : 0

    readonly property real progressRatio:
        Math.max(0, Math.min(1,
            progressValue / Math.max(1, osdMaxValue)))

    readonly property string stateCategory: {
        if (volume)
            return "AUDIO OUTPUT"
        if (microphone)
            return "MICROPHONE"
        if (brightness)
            return "DISPLAY BRIGHTNESS"
        if (keyboardBrightness)
            return "KEYBOARD LIGHTING"
        if (icon.startsWith("battery-profile-") ||
            icon === "speedometer")
            return "POWER PROFILE"
        if (icon.startsWith("network-wireless"))
            return "WIRELESS CONTROL"
        if (icon.startsWith("preferences-system-bluetooth"))
            return "BLUETOOTH CONTROL"
        if (icon.startsWith("input-touchpad"))
            return "TOUCHPAD CONTROL"
        if (icon.startsWith("network-mobile"))
            return "MOBILE NETWORK"
        if (icon.startsWith("system-suspend"))
            return "POWER MANAGEMENT"
        if (icon === "keyboard-layout")
            return "KEYBOARD LAYOUT"
        return "SYSTEM STATE"
    }

    readonly property color accent: {
        if (icon === "audio-volume-muted")
            return "#9399b2"
        if (icon === "microphone-sensitivity-muted")
            return "#ff596d"
        if (icon === "battery-profile-powersave")
            return "#94e2d5"
        if (icon === "battery-profile-performance")
            return "#b788f5"
        if (icon.endsWith("-off") ||
            icon.endsWith("-inactive"))
            return "#f9e2af"

        if (volume && progressValue > 125)
            return "#ff596d"
        if (volume && progressValue > 100)
            return "#fab387"
        if (brightness)
            return "#f9e2af"
        if (keyboardBrightness)
            return "#94e2d5"
        if (microphone)
            return "#89dceb"
        return "#b788f5"
    }

    readonly property string levelName: {
        if (osdAdditionalText.length > 0)
            return osdAdditionalText
        if (brightness)
            return "DISPLAY BRIGHTNESS"
        if (keyboardBrightness)
            return "KEYBOARD LIGHTING"
        if (microphone)
            return "MICROPHONE"
        if (volume && progressValue > 100)
            return "AMPLIFICATION WARNING"
        if (volume)
            return "AUDIO OUTPUT"
        return "SYSTEM LEVEL"
    }

    function formatPercent(number) {
        return i18ndc(
            "plasma_lookandfeel_org.kde.lookandfeel",
            "Percentage value", "%1%", number)
    }

    spacing: 14

    Layout.preferredWidth: Math.min(390,
        Math.max(160, Screen.desktopAvailableWidth - 80))

    Layout.preferredHeight: implicitHeight
    Layout.minimumWidth: Layout.preferredWidth
    Layout.maximumWidth: Layout.preferredWidth
    Layout.minimumHeight: Layout.preferredHeight
    Layout.maximumHeight: Layout.preferredHeight

    width: Layout.preferredWidth
    height: Layout.preferredHeight

    Component.onCompleted:
        console.info("Violet: Yuri OSD loaded")

    // Yuri identity
    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 8
        Layout.leftMargin: 10
        Layout.rightMargin: 10

        Image {
            source: Qt.resolvedUrl("assets/yuri.svg")
            Layout.preferredWidth: 24
            Layout.preferredHeight: 24
            Layout.alignment: Qt.AlignVCenter
            sourceSize.width: 64
            sourceSize.height: 64
            fillMode: Image.PreserveAspectFit
            smooth: true
        }

        Text {
            text: "Y U R I"
            color: "#b788f5"
            font.pixelSize: 16
            font.bold: true
        }

        Item {
            Layout.fillWidth: true
        }

        Text {
            text: "VIOLET // SYSTEM CONTROL"
            color: "#9399b2"
            font.pixelSize: 10
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 12
        Layout.rightMargin: 12
        Layout.bottomMargin: 12

        spacing: 14

        Kirigami.Icon {
            id: iconItem

            source: root.icon

            Layout.preferredWidth: 36
            Layout.preferredHeight: 36
            Layout.alignment: Qt.AlignVCenter

            visible: valid
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0

            spacing: 8

            Text {
                Layout.fillWidth: true
                visible: !root.showingProgress

                text: root.stateCategory
                color: "#9399b2"
                font.pixelSize: 10
                font.bold: true
            }

            Text {
                Layout.fillWidth: true

                text: root.showingProgress
                    ? root.levelName
                    : String(root.osdValue ?? "")

                color: root.showingProgress
                    ? "#cdd6f4" : root.accent
                font.pixelSize: root.showingProgress ? 13 : 19
                font.bold: !root.showingProgress

                textFormat: Text.PlainText
                wrapMode: Text.Wrap
            }

            Rectangle {
                id: track

                Layout.fillWidth: true
                Layout.preferredHeight: 5

                visible: root.showingProgress

                radius: 1
                color: "#42364e"

                Rectangle {
                    width: track.width * root.progressRatio

                    Behavior on width {
                        enabled: root.showingProgress
                            && root.visible
                            && !!root.Window.window
                            && root.Window.window.visible
                            && Kirigami.Units.longDuration > 1

                        NumberAnimation {
                            duration: Math.min(
                                90, Kirigami.Units.longDuration)
                            easing.type: Easing.OutCubic
                        }
                    }
                    height: track.height
                    radius: 1
                    color: root.accent
                }
            }
        }

        Text {
            Layout.preferredWidth: 90
            Layout.alignment: Qt.AlignVCenter

            visible: root.showingProgress

            text: root.formatPercent(
                Math.round(root.progressValue))

            horizontalAlignment: Text.AlignRight
            color: root.accent
            font.pixelSize: 30
            font.bold: true
        }
    }
}
