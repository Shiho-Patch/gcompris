/* GCompris - bingo_addition - Data.qml
 *
 * SPDX-FileCopyrightText: 2025 Bruno Anselme <be.root@free.fr>
 * SPDX-License-Identifier: GPL-3.0-or-later
 * Authors:
 *   Bruno Anselme <be.root@free.fr>
 *
 */
import core 1.0

Data {
    objective: qsTr("Addition with numbers between 0 and 9. Large board. 10 seconds.")
    difficulty: 5
    data: [
        {   "nbSubLevel": 10,
            "boardSize": 6,
            "rangeMin": 0,
            "rangeMax": 18,
            "duration": 6
        }
    ]
}
