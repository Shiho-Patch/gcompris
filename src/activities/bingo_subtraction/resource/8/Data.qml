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
    objective: qsTr("Subtraction with numbers between 0 and 39. Large board. 8 seconds.")
    difficulty: 6
    data: [
        {   "nbSubLevel": 10,
            "boardSize": 6,
            "rangeMin": 0,
            "rangeMax": 39,
            "duration": 8
        }
    ]
}
