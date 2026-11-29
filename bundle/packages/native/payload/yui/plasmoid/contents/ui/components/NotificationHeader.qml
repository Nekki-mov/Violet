/*
    SPDX-FileCopyrightText: 2018-2019 Kai Uwe Broulik <kde@privat.broulik.de>
    SPDX-FileCopyrightText: 2024 Marco Martin <mart@kde.org>

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

RowLayout {
    id: notificationHeading

    // Violet — Girls Dead Monster identity
    Kirigami.Icon {
        source: Qt.resolvedUrl("yui-assets/yui.svg")
        Layout.preferredWidth: 18
        Layout.preferredHeight: 18
        visible: !notificationHeading.modelInterface.inHistory
    }

    Component.onCompleted: console.info("Violet: Yui notification header loaded")

    property ModelInterface modelInterface: ModelInterface {}
    property alias closeButtonTooltip: headingButtons.closeButtonTooltip

    spacing: 8

    Kirigami.Icon {
        id: applicationIconItem
        Layout.preferredWidth: Kirigami.Units.iconSizes.small
        Layout.preferredHeight: Kirigami.Units.iconSizes.small
        source: modelInterface.applicationIconSource
        visible: valid
    }

    Kirigami.Heading {
        id: applicationNameLabel
        Layout.fillWidth: true
        level: 5
        opacity: 1.0
        color: "#ff69ac"
        font.bold: true
        textFormat: Text.PlainText
        elide: Text.ElideMiddle
        maximumLineCount: 2
        text: modelInterface.applicationName + (modelInterface.originName ? " · " + modelInterface.originName : "")
    }
    HeadingButtons {
        id: headingButtons
        modelInterface: notificationHeading.modelInterface
    }
}
