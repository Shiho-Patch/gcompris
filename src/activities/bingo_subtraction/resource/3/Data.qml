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
    objective: qsTr("Subtraction with numbers between 0 and 19. Standard board. 10 seconds.")
    difficulty: 2
    data: [
        {   "nbSubLevel": 5,
            "boardSize": 5,
            "rangeMin": 0,
            "rangeMax": 19,
            "duration": 10
        }
    ]
}
