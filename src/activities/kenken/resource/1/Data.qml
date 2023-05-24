/* GCompris - Data.qml
 *
 * SPDX-FileCopyrightText: 2020 Shubham Mishra <shivam828787@gmail.com>
 *
 * Authors:
 *   Shubham Mishra <shivam828787@gmail.com>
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
            "symbols": symbols,
            "data": [
                {
                    "regions": [
                        ["0;4;5|6|*"],
                        ["8;12|1|-"],
                        ["1;2;6|16|*"],
                        ["9;10|1|-"],
                        ["13|1|"],
                        ["14;15|2|:"],
                        ["3;7;11|6|+"]
                    ],
                    "size": 4,
                    "someRandomInitialPosition": false
                }
                ]
        },
        {
            "symbols": symbols,
            "data": [
                [
                    ['A','.','.'],
                    ['D','.','.'],
                    ['C','A','.']
                ],
                [
                    ['C','.','D'],
                    ['.','.','B'],
                    ['.','D','C']
                ]
            ]
        }
    ]
}
