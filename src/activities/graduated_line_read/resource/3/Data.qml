/* GCompris - graduated_line - Data.qml
 *
 * SPDX-FileCopyrightText: 2023 Bruno Anselme <be.root@free.fr>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import core 1.0

Data {
    objective: qsTr("Number to find between 1 and 10.")
    difficulty: 2
    data: [
        {
            "title": objective,
            "rules": [{
                "dataType":"random",
                "nbOfQuestions": 10,
                "fitLimits": true,
                "rangeMin": 1,
                "rangeMax": 10,
                "steps": [1],
                "displayedRangeLengthMin": 0,
                "displayedRangeLengthMax": 0
            }]
        },
        {
            "title": objective,
            "rules": [{
                "dataType":"random",
                "nbOfQuestions": 10,
                "fitLimits": false,
                "rangeMin": 1,
                "rangeMax": 10,
                "steps": [1],
                "displayedRangeLengthMin": 5,
                "displayedRangeLengthMax": 9
            }]
        }
    ]
}
