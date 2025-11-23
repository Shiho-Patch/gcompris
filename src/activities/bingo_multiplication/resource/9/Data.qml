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
    objective: qsTr(`Multiplication with numbers between ${data[0]['rangeMin']} and ${data[0]['rangeMax']}. Large board. ${data[0]['duration']} seconds.`)
    difficulty: 6
    data: [
        {   "nbSubLevel": 10,
            "boardSize": 6,
            "rangeMin": 0,
            "rangeMax": 15,
            "duration": 10
        }
    ]
}
