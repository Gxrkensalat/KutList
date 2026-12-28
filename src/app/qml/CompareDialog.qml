// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 KutList contributors

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import io.github.persei8.kutlist

/// Runs the optimizer for every goal and shows the figures side by side.
Kirigami.Dialog {
    id: root

    required property var goalNames

    readonly property var results: ProjectController.comparison
    readonly property bool running: ProjectController.comparing
    // Only the figures that this project has: sheets, bars or both.
    readonly property bool hasBars: results.some(r => r.hasBars)
    readonly property bool hasSheets: !hasBars || results.some(r => r.hasSheets)
    readonly property var columns: allColumns.filter(c => c.kind === "bar" ? hasBars : (c.kind === "sheet" ? hasSheets : true))
    readonly property var allColumns: [
        { kind: "all", key: "cost", best: "bestCost", title: i18nc("@label statistics", "Cost") },
        { kind: "sheet", key: "sheets", best: "bestSheets", title: i18nc("@label statistics", "Sheets") },
        { kind: "sheet", key: "waste", best: "bestWaste", title: i18nc("@title:column sheet area not used by parts", "Waste") },
        { kind: "sheet", key: "cuts", best: "bestCuts", title: i18nc("@label statistics", "Cuts") },
        { kind: "sheet", key: "cutLength", best: "bestCutLength", title: i18nc("@label statistics", "Cut length") },
        { kind: "sheet", key: "fenceSettings", best: "bestFenceSettings", title: i18nc("@label statistics, number of different fence positions", "Fence settings") },
        { kind: "bar", key: "bars", best: "bestBars", title: i18nc("@label statistics, bars used for linear cutting", "Bars") },
        { kind: "bar", key: "barWaste", best: "bestBarWaste", title: i18nc("@title:column bar length not used by pieces", "Bar waste") }
    ]

    /// Opens the dialog and compares, unless the results are still valid.
    function start() {
        open()
        if (results.length < goalNames.length || ProjectController.comparisonOutdated) {
            ProjectController.compareGoals()
        }
    }

    title: i18nc("@title:window", "Compare Goals")
    preferredWidth: Kirigami.Units.gridUnit * 56
    padding: Kirigami.Units.largeSpacing
    standardButtons: Kirigami.Dialog.Close
    customFooterActions: [
        Kirigami.Action {
            text: i18nc("@action:button", "Cancel")
            icon.name: "process-stop"
            visible: root.running
            onTriggered: ProjectController.cancel()
        },
        Kirigami.Action {
            text: i18nc("@action:button", "Compare Again")
            icon.name: "view-refresh"
            visible: !root.running
            enabled: !ProjectController.busy
            onTriggered: ProjectController.compareGoals()
        }
    ]

    ColumnLayout {
        spacing: Kirigami.Units.largeSpacing

        QQC2.Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: root.running ? i18n("Calculating a plan for each goal, one after the other…")
                               : i18n("The best value of each column is bold. Your plan only changes when you choose one of these.")
        }
        QQC2.ProgressBar {
            Layout.fillWidth: true
            visible: root.running
            value: ProjectController.progress
        }
        Kirigami.InlineMessage {
            Layout.fillWidth: true
            visible: ProjectController.comparisonOutdated && !root.running
            type: Kirigami.MessageType.Information
            text: i18n("The input has changed since this comparison.")
        }
        Kirigami.InlineMessage {
            Layout.fillWidth: true
            visible: ProjectController.comparisonWithoutPrice.length > 0
            type: Kirigami.MessageType.Warning
            text: i18n("These sheets or bars have no price and count as free: %1", ProjectController.comparisonWithoutPrice.join(", "))
        }

        GridLayout {
            id: grid
            Layout.fillWidth: true
            columns: root.columns.length + 2
            columnSpacing: Kirigami.Units.largeSpacing * 2
            rowSpacing: Kirigami.Units.smallSpacing

            QQC2.Label {
                Layout.row: 0
                Layout.column: 0
                Layout.fillWidth: true
                text: i18nc("@title:menu", "Goal")
                color: Kirigami.Theme.disabledTextColor
            }
            Repeater {
                model: root.columns
                delegate: QQC2.Label {
                    required property var modelData
                    required property int index
                    Layout.row: 0
                    Layout.column: index + 1
                    Layout.alignment: Qt.AlignRight
                    text: modelData.title
                    color: Kirigami.Theme.disabledTextColor
                }
            }
            Kirigami.Separator {
                Layout.row: 1
                Layout.column: 0
                Layout.columnSpan: grid.columns
                Layout.fillWidth: true
            }

            Repeater {
                model: root.goalNames
                delegate: ColumnLayout {
                    id: goalCell
                    required property string modelData
                    required property int index
                    readonly property int unplaced: root.results[index]?.unplaced ?? 0
                    Layout.row: index + 2
                    Layout.column: 0
                    Layout.fillWidth: true
                    spacing: 0
                    QQC2.Label {
                        Layout.fillWidth: true
                        text: goalCell.modelData
                        elide: Text.ElideRight
                    }
                    QQC2.Label {
                        Layout.fillWidth: true
                        visible: goalCell.unplaced > 0
                        text: i18np("1 part not placed", "%1 parts not placed", goalCell.unplaced)
                        color: Kirigami.Theme.negativeTextColor
                        font: Kirigami.Theme.smallFont
                    }
                }
            }
            Repeater {
                model: root.goalNames.length * root.columns.length
                delegate: QQC2.Label {
                    required property int index
                    readonly property var column: root.columns[index % root.columns.length]
                    readonly property int goal: Math.floor(index / root.columns.length)
                    readonly property var result: root.results[goal]
                    Layout.row: goal + 2
                    Layout.column: index % root.columns.length + 1
                    Layout.alignment: Qt.AlignRight
                    text: result ? (result[column.key] || "–") : (root.running ? "…" : "–")
                    font.bold: result?.[column.best] ?? false
                }
            }
            Repeater {
                model: root.goalNames.length
                delegate: QQC2.Button {
                    required property int index
                    readonly property bool shown: ProjectController.comparisonShown === index
                    Layout.row: index + 2
                    Layout.column: root.columns.length + 1
                    Layout.fillWidth: true
                    text: shown ? i18nc("@action:button this plan is shown in the main window", "In Use") : i18nc("@action:button show this plan in the main window", "Use This Plan")
                    enabled: !shown && root.results[index] !== undefined && !ProjectController.busy && !ProjectController.comparisonOutdated
                    onClicked: ProjectController.useComparison(index)
                }
            }
        }
    }
}
