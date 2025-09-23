/* GCompris - graduated_line - Data.qml
 *
 * SPDX-FileCopyrightText: 2023 Bruno Anselme <be.root@free.fr>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import core 1.0

Data {
    objective: qsTr("Number to find between 0 and 50.")
    difficulty: 4
    data: [
        {
            "title": objective,
            "rules": [{
                "dataType": "random",
                "nbOfQuestions": 5,
                "fitLimits": true,
                "rangeMin": 0,
                "rangeMax": 50,
                "steps": [10],
                "displayedRangeLengthMin": 0,
                "displayedRangeLengthMax": 0
            }]
        },
        {
            "title": objective,
            "rules": [{
                "dataType": "random",
                "nbOfQuestions": 10,
                "fitLimits": true,
                "rangeMin": 0,
                "rangeMax": 50,
                "steps": [5],
                "displayedRangeLengthMin": 0,
                "displayedRangeLengthMax": 0
            }]
        },
        {
            "title": objective,
            "rules": [{
                "dataType": "random",
                "nbOfQuestions": 10,
                "fitLimits": true,
                "rangeMin": 0,
                "rangeMax": 50,
                "steps": [5, 10],
                "displayedRangeLengthMin": 0,
                "displayedRangeLengthMax": 0
            }]
        },
        {
            "title": objective,
            "rules": [{
                "dataType": "random",
                "nbOfQuestions": 10,
                "fitLimits": false,
                "rangeMin": 0,
                "rangeMax": 50,
                "steps": [2, 4],
                "displayedRangeLengthMin": 5,
                "displayedRangeLengthMax": 10
            }]
        },
        {
            "title": objective,
            "rules": [{
                "dataType": "random",
                "nbOfQuestions": 10,
                "fitLimits": false,
                "rangeMin": 0,
                "rangeMax": 50,
                "steps": [10],
                "displayedRangeLengthMin": 5,
                "displayedRangeLengthMax": 15
            }]
        }
    ]
}
