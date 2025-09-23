/* GCompris - graduated_line - Data.qml
 *
 * SPDX-FileCopyrightText: 2023 Bruno Anselme <be.root@free.fr>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import core 1.0

Data {
    objective: qsTr("Number to find between 0 and 1 000 000.")
    difficulty: 5
    data: [
        {
            "title": objective,
            "rules": [{
                "dataType":"random",
                "nbOfQuestions": 10,
                "fitLimits": true,
                "rangeMin": 0,
                "rangeMax": 1000000,
                "steps": [50000, 100000],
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
                "rangeMin": 0,
                "rangeMax": 1000000,
                "steps": [10000, 100000],
                "displayedRangeLengthMin": 5,
                "displayedRangeLengthMax": 10
            }]
        },
        {
            "title": objective,
            "rules": [{
                "dataType":"random",
                "nbOfQuestions": 15,
                "fitLimits": false,
                "rangeMin": 0,
                "rangeMax": 1000000,
                "steps": [10000, 100000],
                "displayedRangeLengthMin": 4,
                "displayedRangeLengthMax": 12
            }]
        }
    ]
}
