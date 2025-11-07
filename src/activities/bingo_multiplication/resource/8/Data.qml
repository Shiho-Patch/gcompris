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
    objective: qsTr("Multiplication with numbers between 1 and 19. Large board. 6 seconds.")
    difficulty: 6
    data: [
        {   "nbSubLevel": 10,
            "boardSize": 6,
            "rangeMin": 0,
            "rangeMax": 19,
            "duration": 6
        }
    ]
}
