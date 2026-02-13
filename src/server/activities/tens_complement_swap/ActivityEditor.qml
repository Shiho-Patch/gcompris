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

    qsTr('If "Random operands" is not selected, "Operands" must contain 2 or 3 entries. Each entry must be a number between 1 and 9. The resulting addition will contain the given entries and their complement to 10.') + ("</li></ul><ul><li>") +

    qsTr('"Extra operand" can contain 1 optional number between 1 and 9 which will be added to the addition. Note that it is not used if "Operands" contains 3 entries, since the resulting addition can not contain more than 6 numbers.') + ("</li></ul>")
}

