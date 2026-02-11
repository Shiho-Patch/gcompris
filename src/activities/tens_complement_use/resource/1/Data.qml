/* GCompris - Data.qml
 *
 * SPDX-FileCopyrightText: 2022 Samarth Raj <mailforsamarth@gmail.com>
 * SPDX-FileCopyrightText: 2022 Johnny Jazeix <jazeix@gmail.com>
 * SPDX-FileCopyrightText: 2026 Timothée Giet <animtim@gmail.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import core 1.0

/**
Global rule:
ALL NUMBERS MUST BE POSITIVE INTEGERS.

Rules for datasets with randomValues: true
    - "numberOfEquations" must be 1 or 2 (not more).
    - "numberOfProposedNumbers" must not be more than 6,
    and not less than 2 * "numberOfEquations".
    - "minResult" must not be less than 11.
    - "maxResult" must not be more than 99.

Rules for datasets with randomValues: false
    - "values" must contain an array of levels with fixed content.
    - Each level must contain:
        - A "proposedNumbers" array with proposed numbers, which must
        contain at least the needed numbers to complete the questions,
        and not more than 6 numbers.
        - A "questions" array containing 1 or 2 questions. Each question
        is an array of 2 numbers (the operands of the addition).
        The first number of each question must be between 1 and 9.

Example of dataset with randomValues: false
data: [
    {
        randomValues: false,
        values: [
            {
                proposedNumbers: [4, 3, 6, 7, 2, 3],
                questions: [
                    [7, 9],
                    [6, 7]
                ]
            },
            {
                proposedNumbers: [5, 2, 4, 6, 1, 8],
                questions: [
                    [4, 8],
                    [5, 6]
                ]
            }
        ]
    }
]
*/

Data {
    objective: qsTr("Result between 11 and 19.")
    difficulty: 4
    data: [
        {
            randomValues: true,
            numberOfSublevels: 5,
            numberOfEquations: 2,
            numberOfProposedNumbers: 6,
            minResult: 11,
            maxResult: 19
        },
        {
            randomValues: true,
            numberOfSublevels: 5,
            numberOfEquations: 2,
            numberOfProposedNumbers: 6,
            minResult: 11,
            maxResult: 19
        }
    ]
}
