 /* GCompris - Data.qml
 *
 * SPDX-FileCopyrightText: 2022 Aastha Chauhan <aastha.chauhan01@gmail.com>
 *
 * Authors:
 *   Aastha Chauhan <aastha.chauhan01@gmail.com>
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */

import core 1.0

Data {
    objective: qsTr("Numbers from 1 to 19.")
    difficulty: 2

    data: [
        {
            random: true,
            numberOfSublevels: 1,
            minValue: 1,
            maxValue: 1,
            numberOfEquations: 1
        }
    ]
}
