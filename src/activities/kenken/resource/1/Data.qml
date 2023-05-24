/* GCompris - Data.qml
 *
 * SPDX-FileCopyrightText: 2023 Johnny Jazeix <jazeix@gmail.com>
 *
 * Authors:
 *   Johnny Jazeix <jazeix@gmail.com>
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import GCompris 1.0

Data {
    objective: qsTr("Small grids using symbols.")
    difficulty: 3

  property var symbols: [
        {"imgName": "1.svg", "text": '1'},
        {"imgName": "2.svg", "text": '2'},
        {"imgName": "3.svg", "text": '3'},
        {"imgName": "4.svg", "text": '4'}
    ]

    data: [
        {
            "random": false,
            "symbols": symbols,
            "data": [
                {
                    "cages": [
                        {
                            indexes: [0, 4, 5],
                            result: 6,
                            operator: "*"
                        },
                        {
                            indexes: [8, 12],
                            result: 1,
                            operator: "-"
                        },
                        {
                            indexes: [1, 2, 6],
                            result: 16,
                            operator: "*"
                        },
                        {
                            indexes: [9, 10],
                            result: 1,
                            operator: "-"
                        },
                        {
                            indexes: [13],
                            result: 1,
                            operator: ""
                        },
                        {
                            indexes: [14, 15],
                            result: 2,
                            operator: ":"
                        },
                        {
                            indexes: [3, 7, 11],
                            result: 6,
                            operator: "+"
                        }
                    ],
                    "size": 4
                },
                {
                    "cages": [
                        {
                            indexes: [0, 3],
                            result: 2,
                            operator: ":"
                        },
                        {
                            indexes: [1, 2],
                            result: 2,
                            operator: "-"
                        },
                        {
                            indexes: [6, 7],
                            result: 6,
                            operator: "*"
                        },
                        {
                            indexes: [4, 5],
                            result: 5,
                            operator: "+"
                        },
                        {
                            indexes: [8],
                            result: 1,
                            operator: ""
                        }
                    ],
                    "size": 3
                }
            ]
        }
    ]
}
