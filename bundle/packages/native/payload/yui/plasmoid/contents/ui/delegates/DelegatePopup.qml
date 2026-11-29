/*
    SPDX-FileCopyrightText: 2018-2019 Kai Uwe Broulik <kde@privat.broulik.de>
    SPDX-FileCopyrightText: 2024 Marco Martin <mart@kde.org>

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import QtQuick.Layouts

import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrolsaddons as KQuickControlsAddons

import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.private.notifications as Notifications

import "../components" as Components


BaseDelegate {
    id: delegateRoot

    Layout.preferredWidth: footerLoader.item?.implicitWidth ?? -1

    body: bodyLabel
    icon: icon
    footer: footerLoader.item
    columns: 3

    Accessible.role: Accessible.Notification

    readonly property int __firstColumn: modelInterface.urgency === NotificationManager.Notifications.CriticalUrgency ? 1 : 0

    PlasmaExtras.PlasmoidHeading {
        id: heading
        background.opacity: 0
        Layout.row: 0
        Layout.column: 0
        topInset: 0
        Layout.fillWidth: true
        Layout.columnSpan: delegateRoot.__firstColumn + 2
        topPadding: 10
        bottomPadding: 4
        // We want the close button borders to touch popup borders
        leftPadding: 8
        rightPadding: 8

        // HACK PlasmoidHeading is a QQC2 Control which accepts left mouse button by default,
        // which breaks the popup default action mouse handler, cf. QTBUG-89785
        Component.onCompleted: Notifications.InputDisabler.makeTransparentForInput(this)

        contentItem: Components.NotificationHeader {
            modelInterface: delegateRoot.modelInterface
        }
    }

    // Horizontal timeout indicator
    Item {
        Layout.fillWidth: true
        Layout.row: 5
        Layout.column: 0
        Layout.columnSpan: delegateRoot.__firstColumn + 2
        // Hug the top, left, and right
        Layout.topMargin: 12
        Layout.bottomMargin: 6
        Layout.leftMargin: 8
        Layout.rightMargin: 8
        implicitHeight: 3
        implicitWidth: -1
        visible: !criticalNotificationIndicator.visible

        Rectangle {
            readonly property real completionFraction: delegateRoot.modelInterface.timeout > 0
                    ? Math.max(0, Math.min(1,
                        delegateRoot.modelInterface.remainingTime /
                        delegateRoot.modelInterface.timeout))
                    : 0

            height: parent.height
            width: Math.round(parent.width * completionFraction)
            anchors.left: parent.left

            color: "#ff69ac"
            radius: height / 2
        }
    }

    Rectangle {
        id: criticalNotificationIndicator
        Layout.row: 2
        Layout.column: 0
        Layout.fillHeight: true
        Layout.leftMargin: 0
        Layout.rightMargin: 0
        Layout.topMargin: 4
        Layout.bottomMargin: 4
        Layout.rowSpan: 3

        implicitWidth: 3
        radius: 1.5
        height: parent.height
        color: "#ff596d"
        visible: modelInterface.urgency === NotificationManager.Notifications.CriticalUrgency
    }

    Components.Summary {
        id: summary
        Layout.leftMargin: icon.visible ? 2 : 8
        Layout.rightMargin: 8
        // Base layout intentionally has no row spacing, so add top padding here when needed
        Layout.topMargin: 10
        Layout.fillWidth: true
        Layout.row: 2
        Layout.column: delegateRoot.__firstColumn + (icon.visible ? 1 : 0)
        Layout.columnSpan: icon.visible ? 1 : 2
        modelInterface: delegateRoot.modelInterface

        KQuickControlsAddons.MouseEventListener {
            anchors.fill: parent
            visible: modelInterface.hasDefaultAction && !delegateRoot.hasBodyText
            onClicked: modelInterface.defaultActionInvoked();
        }
    }

    Components.Icon {
        id: icon
        Layout.leftMargin: 8
        Layout.rightMargin: 4
        // Base layout intentionally has no row spacing, so add top padding here
        Layout.topMargin: 10
        Layout.row: 2
        Layout.column: delegateRoot.__firstColumn
        Layout.rowSpan: 2
        modelInterface: delegateRoot.modelInterface
    }

    KQuickControlsAddons.MouseEventListener {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.row: summary.visible ? 3 : 2
        Layout.leftMargin: icon.visible ? 2 : 8
        Layout.rightMargin: 8
        Layout.bottomMargin: 6
        Layout.column: delegateRoot.__firstColumn + (icon.visible ? 1 : 0)
        Layout.columnSpan: icon.visible ? 1 : 2
        Layout.maximumHeight: Kirigami.Units.gridUnit * modelInterface.maximumLineCount
        // The body doesn't need to influence the implicit width in any way, this avoids a binding loop
        implicitWidth: -1
        implicitHeight: scroll.implicitHeight
        visible: delegateRoot.hasBodyText
        onClicked: {
            if (modelInterface.hasDefaultAction) {
                modelInterface.defaultActionInvoked();
            }
        }
        PlasmaComponents3.ScrollView {
            id: scroll
            anchors.fill: parent
            contentWidth: bodyLabel.width

            // This avoids a binding loop
            PlasmaComponents3.ScrollBar.vertical.visible: modelInterface.maximumLineCount > 0 && bodyLabel.implicitHeight > parent.Layout.maximumHeight
            PlasmaComponents3.ScrollBar.horizontal.visible: false

            Components.Body {
                id: bodyLabel
                width: scroll.contentItem.width
                modelInterface: delegateRoot.modelInterface
                Accessible.ignored: true // ignore HTML body in favor of Accessible.description on delegateRoot
            }
        }
    }

    Components.FooterLoader {
        id: footerLoader
        Layout.leftMargin: 8
        Layout.rightMargin: 8
        Layout.bottomMargin: 4
        Layout.fillWidth: true
        Layout.row: 4
        Layout.column: delegateRoot.__firstColumn
        Layout.columnSpan: 2
        modelInterface: delegateRoot.modelInterface
        iconContainerItem: icon
    }
}

