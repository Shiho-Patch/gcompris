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
    objective: qsTr(`Subtraction with results between ${data[0]['rangeMin']} and ${data[0]['rangeMax']}. Standard board. ${data[0]['duration']} seconds.`)
    difficulty: 4
    data: [
        {   "nbSubLevel": 10,
            "boardSize": 5,
            "rangeMin": 0,
            "rangeMax": 19,
            "duration": 10
        }
    ]
}
