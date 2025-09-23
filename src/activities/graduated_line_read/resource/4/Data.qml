/* GCompris - graduated_line - Data.qml
 *
 * SPDX-FileCopyrightText: 2023 Bruno Anselme <be.root@free.fr>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import core 1.0
Data {
    objective: qsTr("Number to find between 0 and 20.")
    difficulty: 3
    data: [
        {
            "title": qsTr("Find the requested number"),
            "rules": [{
                "dataType":"random",
                "nbOfQuestions": 1,
                "fitLimits": true,
                "rangeMin": 0,
                "rangeMax": 20,
                "steps": [1],
                "displayedRangeLengthMin": 0,
                "displayedRangeLengthMax": 0
            }]
        },
        {
            "title": qsTr("Find the requested number"),
            "rules": [{
                "dataType":"random",
                "nbOfQuestions": 1,
                "fitLimits": false,
                "rangeMin": 0,
                "rangeMax": 20,
                "steps": [1],
                "displayedRangeLengthMin": 5,
                "displayedRangeLengthMax": 15
            }]
        },

        // fixed format
        {
            "title": qsTr("Find  the requested number"),
            "rules": [{
                "dataType": "fixed",
                "nbOfQuestions": 1,
                "fitLimits": true,
                "rangeMin": 0,
                "rangeMax": 20,
                "steps": [2],
                "targetNumber": 13,
                "displayedRangeLengthMin": 0,
                "displayedRangeLengthMax": 0
            }]
        },
        {
            "title": qsTr("Find the requested number "),
            "rules": [{
                "dataType": "fixed",
                "nbOfQuestions": 1,
                "fitLimits": true,
                "rangeMin": 50,
                "rangeMax": 100,
                "steps": [5],
                "targetNumber": 40,
                "displayedRangeLengthMin": 0,
                "displayedRangeLengthMax": 0
            }]
        }
    ]
}
