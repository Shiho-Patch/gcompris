/* GCompris - bingo_subtraction - Data.qml
 *
 * SPDX-FileCopyrightText: 2025 Bruno Anselme <be.root@free.fr>
 * SPDX-License-Identifier: GPL-3.0-or-later
 * Authors:
 *   Bruno Anselme <be.root@free.fr>
 *
 */
import core 1.0

Data {
    objective: qsTr("Subtraction with numbers between 1 and 9. Small board. 20 seconds.")
    difficulty: 1
    data: [
        {   "nbSubLevel": 5,
            "boardSize": 4,
            "rangeMin": 1,
            "rangeMax": 9,
            "duration": 20
        }
    ]
}
