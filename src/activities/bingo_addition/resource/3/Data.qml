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
    objective: qsTr(`Addition with numbers between ${data[0]['rangeMin'] / 2} and ${data[0]['rangeMax'] / 2}. Standard board. ${data[0]['duration']} seconds.`)
    difficulty: 2
    data: [
        {   "nbSubLevel": 5,
            "boardSize": 5,
            "rangeMin": 0,
            "rangeMax": 18,
            "duration": 10
        }
    ]
}
