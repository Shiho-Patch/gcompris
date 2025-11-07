/* GCompris - bingo_multiplication - Data.qml
 *
 * SPDX-FileCopyrightText: 2025 Bruno Anselme <be.root@free.fr>
 * SPDX-License-Identifier: GPL-3.0-or-later
 * Authors:
 *   Bruno Anselme <be.root@free.fr>
 *
 */
import core 1.0

Data {
    objective: qsTr("Multiplication with numbers between 1 and 9. Large board. 8 seconds.")
    difficulty: 5
    data: [
        {   "nbSubLevel": 10,
            "boardSize": 6,
            "rangeMin": 1,
            "rangeMax": 9,
            "duration": 8
        }
    ]
}
