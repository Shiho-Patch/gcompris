/* GCompris - ActivityEditor.qml
 *
 * SPDX-FileCopyrightText: 2026 Timothée Giet <animtim@gmail.com>
 *
 * Authors:
 *   Timothée Giet <animtim@gmail.com>
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */

TensComplementSwapEditor {
    textActivityData: textActivityData_
    teacherInstructions: ("<b>") + qsTr("Rules to create a valid dataset:") + ("</b><br><ul><li>") +

    qsTr('All numbers must be positive integers') + ("</li></ul><ul><li>") +

    qsTr('If "Random operands" is not selected, "Operands" must contain between 4 and 6 entries. Each entry must be a number between 1 and 9, and have a pair entry which is its complement to ten. Only if there are 5 operands, one of them can not have its complement to ten.') + ("</li></ul>")
}

