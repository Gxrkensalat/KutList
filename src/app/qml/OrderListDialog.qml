// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 KutList contributors

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import io.github.persei8.kutlist

/// The sheets, bars and edge bands that the shown plan needs.
Kirigami.Dialog {
    id: root

    /// Emitted to ask for a file name for the CSV export.
    signal exportRequested()

    readonly property var lines: ProjectController.orderList
    readonly property var columns: [
        { key: "quantity", title: i18n("Qty"), right: true },
        { key: "name", title: i18n("Name"), right: false },
        { key: "material", title: i18n("Material"), right: false },
        { key: "size", title: i18n("Size"), right: true },
        { key: "thickness", title: i18n("Thickness"), right: true },
        { key: "price", title: i18nc("column: price per piece or metre", "Unit price"), right: true },
        { key: "cost", title: i18nc("column: price of all pieces", "Total"), right: true }
    ]

    title: i18nc("@title sheets, bars and edge bands to buy", "Order List")
    preferredWidth: Kirigami.Units.gridUnit * 60
    padding: Kirigami.Units.largeSpacing
    standardButtons: Kirigami.Dialog.Close
    customFooterActions: [
        Kirigami.Action {
            text: i18nc("@action:button", "Copy as Text")
            icon.name: "edit-copy"
            enabled: root.lines.length > 0
            onTriggered: ProjectController.copyOrderList()
        },
        Kirigami.Action {
            text: i18nc("@action:button", "Save as CSV…")
            icon.name: "text-csv"
            enabled: root.lines.length > 0
            onTriggered: root.exportRequested()
        }
    ]

    ColumnLayout {
        spacing: Kirigami.Units.largeSpacing

        QQC2.Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: i18n("Everything this plan needs. Material you already have is not subtracted.")
        }
        Kirigami.InlineMessage {
            Layout.fillWidth: true
            visible: ProjectController.solutionOutdated
            type: Kirigami.MessageType.Warning
            text: i18n("The input has changed since the last optimization.")
        }
        Kirigami.InlineMessage {
            readonly property int unplaced: (ProjectController.statistics.unplaced ?? 0) + (ProjectController.statistics.barUnplaced ?? 0)
            Layout.fillWidth: true
            visible: unplaced > 0
            type: Kirigami.MessageType.Warning
            text: i18np("1 part is not in the plan, so the list is not complete.", "%1 parts are not in the plan, so the list is not complete.", unplaced)
        }

        GridLayout {
            id: grid
            Layout.fillWidth: true
            columns: root.columns.length
            columnSpacing: Kirigami.Units.largeSpacing * 2
            rowSpacing: Kirigami.Units.smallSpacing

            Repeater {
                model: root.columns
                delegate: QQC2.Label {
                    required property var modelData
                    Layout.alignment: modelData.right ? Qt.AlignRight : Qt.AlignLeft
                    text: modelData.title
                    color: Kirigami.Theme.disabledTextColor
                }
            }
            Kirigami.Separator {
                Layout.columnSpan: grid.columns
                Layout.fillWidth: true
            }
            Repeater {
                model: root.lines.length * root.columns.length
                delegate: QQC2.Label {
                    required property int index
                    readonly property var column: root.columns[index % root.columns.length]
                    Layout.alignment: column.right ? Qt.AlignRight : Qt.AlignLeft
                    Layout.fillWidth: !column.right
                    text: root.lines[Math.floor(index / root.columns.length)]?.[column.key] ?? ""
                    font.bold: column.key === "quantity"
                    elide: Text.ElideRight
                }
            }
            Kirigami.Separator {
                Layout.columnSpan: grid.columns
                Layout.fillWidth: true
                visible: ProjectController.orderTotal.length > 0
            }
            QQC2.Label {
                Layout.columnSpan: grid.columns - 1
                Layout.alignment: Qt.AlignRight
                visible: ProjectController.orderTotal.length > 0
                text: i18nc("column: price of all pieces", "Total")
            }
            QQC2.Label {
                Layout.alignment: Qt.AlignRight
                visible: ProjectController.orderTotal.length > 0
                text: ProjectController.orderTotal
                font.bold: true
            }
        }
    }
}
