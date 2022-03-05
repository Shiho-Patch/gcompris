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
    objective: qsTr("Between 1 and 9.")
    difficulty: 1

    data: [
        {
            "digits": 1,
            "rangeMin": 1,
            "rangeMax": 9,
            "ordered": true,
            "subLevels": 9
        }
    ]
}
