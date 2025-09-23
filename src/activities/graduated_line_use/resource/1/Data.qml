/* GCompris - graduated_line - Data.qml
 *
 * SPDX-FileCopyrightText: 2023 Bruno Anselme <be.root@free.fr>
 * SPDX-License-Identifier: GPL-3.0-or-later
 * Authors:
 *   Bruno Anselme <be.root@free.fr>
 *
 * When fitLimits is true:
 *  - the number of steps must be a divisor of the upper limit
 *  - DisplayedRangeLength is not used (empty)
 * range[min, max] (pair) ruler's min and max values
 * steps[a, b, c, ...] (list) of possible step values
 * DisplayedRangeLength[min, max] (pair) number of DisplayedRangeLength (random within interval). Unused when fitLimits is true
 *
 * Number of graduations = number of DisplayedRangeLength + 1
 * Constraint : DisplayedRangeLength[max] * steps[max] <= range[max] (Minimal check made with js: console warning and values adjusted)
 */
import core 1.0

Data {
    objective: qsTr("Graduation to find between 1 and 5.")
    difficulty: 1
    data: [
        {   "title": objective,
            "rules": [{
                "dataType":"fixed",
                "nbOfQuestions": 1,
                "fitLimits": true,
                "rangeMin": 1,
                "rangeMax":5,
                "steps": [1],
                "targetNumber":3,
                "DisplayedRangeLengthMin": 0,
                "DisplayedRangeLengthMax": 0,
            }]
        },
        {   "title": objective,
            "rules": [{
                "dataType":"fixed",
                "nbOfQuestions": 1,
                "fitLimits": true,
                "rangeMin": 1,
                "rangeMax":10,
                "steps": [1],
                "targetNumber":6,
                "DisplayedRangeLengthMin": 0,
                "DisplayedRangeLengthMax": 0,
            }]
        },
        {   "title": objective,
            "rules": [{
                "dataType":"fixed",
                "nbOfQuestions": 1,
                "fitLimits": true,
                "rangeMin": 1,
                "rangeMax":10,
                "steps": [1],
                "targetNumber":9,
                "DisplayedRangeLengthMin": 0,
                "DisplayedRangeLengthMax": 0,
            }]
        },        {   "title": objective,
            "rules": [{
                "dataType":"fixed",
                "nbOfQuestions": 1,
                "fitLimits": true,
                "rangeMin": 1,
                "rangeMax":10,
                "steps": [1],
                "targetNumber":7,
                "DisplayedRangeLengthMin": 0,
                "DisplayedRangeLengthMax": 0,
            }]
        }
    ]
}
