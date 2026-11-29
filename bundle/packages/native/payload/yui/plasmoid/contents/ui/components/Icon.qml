/*
    SPDX-FileCopyrightText: 2018-2019 Kai Uwe Broulik <kde@privat.broulik.de>
    SPDX-FileCopyrightText: 2024 Marco Martin <mart@kde.org>

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

Kirigami.Icon {
    id: iconItem
    Layout.alignment: Qt.AlignTop

    property ModelInterface modelInterface
    readonly property bool dragging: jobIconLoader.item?.dragging ?? false

    implicitWidth: yuiReplacement ? 34 : Kirigami.Units.iconSizes.large
    implicitHeight: implicitWidth

    readonly property var yuiIcons: ({
        "dialog-information": "info.svg",
        "dialog-error": "error.svg",
        "dialog-warning": "warning.svg",
        "dialog-question": "question.svg"
    })

    readonly property string yuiReplacement:
        !modelInterface.inHistory &&
        !modelInterface.jobDetails &&
        typeof modelInterface.icon === "string"
            ? (yuiIcons[modelInterface.icon] || "")
            : ""

    source: yuiReplacement.length > 0
        ? Qt.resolvedUrl("yui-assets/" + yuiReplacement)
        : modelInterface.icon
    // don't show two identical icons
    visible: valid || (jobIconLoader.item?.shown ?? false)

    smooth: true

    Loader {
        id: jobIconLoader
        anchors.fill: parent
        active: modelInterface.jobDetails?.effectiveDestUrl ?? false
        sourceComponent: JobIconItem {
            modelInterface: iconItem.modelInterface
        }
    }
}

