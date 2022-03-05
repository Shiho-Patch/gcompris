/* GCompris - Data.qml
 *
 * SPDX-FileCopyrightText: 2022 Bruno Anselme <be.root@free.fr>
 *
 * Authors:
 *   Bruno Anselme <be.root@free.fr>
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import GCompris 1.0

Data {
    objective: qsTr("Between 0 and 19 (shuffled).")
    difficulty: 2

    data: [
        {
            "digits": 2,
            "rangeMin": 0,
            "rangeMax": 19,
            "ordered": false,
            "subLevels": 20
        }
    ]
}
