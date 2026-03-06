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
    objective: qsTr("Between 0 and 999 (shuffled).")
    difficulty: 4

    data: [
        {
            "digits": 3,
            "rangeMin": 0,
            "rangeMax": 999,
            "ordered": false,
            "subLevels": 20
        }
    ]
}
