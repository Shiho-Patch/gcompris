/* GCompris - graduated_line - Data.qml
 *
 * SPDX-FileCopyrightText: 2023 Bruno Anselme <be.root@free.fr>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import core 1.0

Data {
    objective: qsTr("Graduation to find between 0 and 20.")
    difficulty: 3
    data: [
        {   "title": objective,
            "rules": [{
                "dataType":"random",
                "nbOfQuestions": 8,
                "fitLimits": true,
                "rangeMin":0,
                "rangeMax":20,
                "steps": [1],
                "displayedRangeLengthMin":0,
                "displayedRangeLengthMax":0
            }]
        },
        {   "title": objective,
            "rules": [{
                "dataType":"random",
                "nbOfQuestions": 8,
                "fitLimits": true,
                "rangeMin":0,
                "rangeMax":20,
                "steps": [2],
                "displayedRangeLengthMin":0,
                "displayedRangeLengthMax":0
            }]
        },
        {   "title": objective,
            "rules": [{
                "dataType":"random",
                "nbOfQuestions": 10,
                "fitLimits": false,
                "rangeMin":0,
                "rangeMax":20,
                "steps": [1, 2, 4],
                "displayedRangeLengthMin":5,
                "displayedRangeLengthMax":10
            }]
        }
    ]
}
