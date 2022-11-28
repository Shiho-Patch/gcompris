/* GCompris - Data.qml
 *
 * SPDX-FileCopyrightText: 2022 Samarth Raj <mailforsamarth@gmail.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import GCompris 1.0

Data {
    objective: qsTr("Split the 10's complement of the given number")
    difficulty: 1
    data: [
        {
            "values": [
                {
                    numberValue: [8, 11, 3, 12, 4 , 15],
                    questions: [ 
                    {
                        questionValue: [7, 18, 25],
                        splitValue: [7, "?", "?", 25],
                        answerValue: [3, 15]
                    },
                    {
                        questionValue: [6, 12, 18],
                        splitValue: [6, "?", "?", 18],
                        answerValue: [4, 8]
                    }
                    ]
                },
                {
                    numberValue: [1, 17 ,13 ,8 ,7 ,11],
                    questions: [ 
                    {
                        questionValue: [9, 14, 23],
                        splitValue: [9, "?", "?", 23],
                        answerValue: [1, 13]
                    },
                    {
                        questionValue: [3, 18, 21],
                        splitValue: [3, "?", "?", 21],
                        answerValue: [7, 11]
                    }
                    ]
                }
            ]
        }
    ]
}

