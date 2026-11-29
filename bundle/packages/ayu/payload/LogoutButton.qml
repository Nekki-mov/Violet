/*
    SPDX-FileCopyrightText: 2016 Marco Martin <mart@kde.org>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.breeze.components
import "timer.js" as AutoTriggerTimer

ActionButton {
    id: root

    property string ayuCaption: ""
    property color ayuAccent: "#cba6f7"

    readonly property string ayuIcon: {
        switch (icon.name) {
        case "system-suspend":
            return "sleep"
        case "system-suspend-hibernate":
            return "hibernate"
        case "system-reboot":
            return "restart"
        case "system-shutdown":
            return "shutdown"
        case "system-log-out":
            return "logout"
        case "dialog-cancel":
            return "cancel"
        default:
            return ""
        }
    }

    Layout.alignment: Qt.AlignTop
    Layout.preferredWidth: 168
    Layout.preferredHeight: 118

    icon.width: 32
    icon.height: 32

    padding: 12
    horizontalPadding: 10
    bottomPadding: 12

    leftInset: 0
    rightInset: 0
    topInset: 0
    bottomInset: 0

    font.underline: false
    opacity: 1

    hoverEnabled: true

    background: Rectangle {
        radius: 16

        color: root.down
            ? "#554667"
            : root.hovered || root.activeFocus
                ? "#453d5a"
                : "#343149"

        border.width: root.activeFocus ? 2 : 1

        border.color: root.activeFocus || root.hovered
            ? root.ayuAccent : "#514963"

        Behavior on color {
            ColorAnimation {
                duration: Math.min(
                    150, Kirigami.Units.longDuration)
            }
        }
    }

    contentItem: ColumnLayout {
        spacing: 5

        Image {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 32
            Layout.preferredHeight: 32

            visible: root.ayuIcon !== ""
            source: visible
                ? Qt.resolvedUrl("assets/icons/" + root.ayuIcon + ".svg")
                : ""

            sourceSize.width: 64
            sourceSize.height: 64
            fillMode: Image.PreserveAspectFit
            smooth: true
        }

        Kirigami.Icon {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 32
            Layout.preferredHeight: 32

            visible: root.ayuIcon === ""
            source: root.icon.name
        }

        Text {
            Layout.fillWidth: true

            text: root.Kirigami.MnemonicData.richTextLabel
            textFormat: Text.StyledText

            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap

            color: "#e9e4f7"
            font.pixelSize: 15
            font.bold: true
        }

        Text {
            Layout.fillWidth: true

            text: root.ayuCaption
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap

            color: root.ayuAccent
            font.pixelSize: 12
        }
    }

    Keys.onPressed: {
        AutoTriggerTimer.cancelAutoTrigger()
    }
}
