/* GCompris - Data.qml
 *
 * SPDX-FileCopyrightText: 2022 Samarth Raj <mailforsamarth@gmail.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import core 1.0

/*
data usage:

data: [
    {
        "values": [
            // Example of level with random numbers, with 2 questions. 4 random numbers in each question (2 pairs each equal to 10). randomizeOrder is forced to true when using "randomValues: true".
            {
            "randomValues": true,
            "numberOfElements": 4
            },
            {
            "randomValues": true,
            "numberOfElements": 4
            }
        ],
    },
    {
        "values": [
            // Example of level with fixed numbers, we write them all. Make sure they pair well. If randomizeOrder is not specified, default is true.
            {
            "randomizeOrder": false,
            "numberValues": [1, 3, 9, 7]
            },
            {
            "randomizeOrder": true,
            "numberValues": [7, 6, 4, 3]
            }
        ]
    }
]
*/
Data {
    objective: qsTr("2 pairs to make from 4 numbers.")
    difficulty: 4
    data: [
        {
            "values": [
                {
                    "randomValues": true,
                    "numberOfElements": 4
                },
                {
                    "randomValues": true,
                    "numberOfElements": 4
                },
                {
                    "randomValues": true,
                    "numberOfElements": 4
                }
            ]
        },
        {
            "values": [
                {
                    "randomValues": true,
                    "numberOfElements": 4
                },
                {
                    "randomValues": true,
                    "numberOfElements": 4
                },
                {
                    "randomValues": true,
                    "numberOfElements": 4
                },
                {
                    "randomValues": true,
                    "numberOfElements": 4
                }
            ]
        },
        {
            "values": [
                {
                    "randomValues": true,
                    "numberOfElements": 4
                },
                {
                    "randomValues": true,
                    "numberOfElements": 4
                },
                {
                    "randomValues": true,
                    "numberOfElements": 4
                },
                {
                    "randomValues": true,
                    "numberOfElements": 4
                }
            ]
        },
        {
            "values": [
                {
                    "randomValues": true,
                    "numberOfElements": 4
                },
                {
                    "randomValues": true,
                    "numberOfElements": 4
                },
                {
                    "randomValues": true,
                    "numberOfElements": 4
                },
                {
                    "randomValues": true,
                    "numberOfElements": 4
                }
            ]
        }
    ]
}
