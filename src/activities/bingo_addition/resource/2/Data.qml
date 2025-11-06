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
    objective: qsTr("Addition with numbers between 1 and 9. Standard board. 16 seconds.")
    difficulty: 1
    data: [
        {   "nbSubLevel": 5,
            "boardSize": 5,
            "rangeMin": 2,
            "rangeMax": 18,
            "duration": 16
        }
    ]
}
