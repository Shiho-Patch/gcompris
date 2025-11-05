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
    objective: qsTr("Fill a row or a column with good answers.")
    difficulty: 1
    data: [
        {   "title": objective,
            "nbSubLevel": 5,
            "boardSize": 3
        }
    ]
}
