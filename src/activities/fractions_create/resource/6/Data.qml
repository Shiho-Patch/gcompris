/* GCompris - Data.qml
 *
 * SPDX-FileCopyrightText: 2022 Johnny Jazeix <jazeix@gmail.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import GCompris 1.0

Data {
    objective: qsTr("Find the fraction (decimal number with a rectangle).")
    difficulty: 5

    data: [
        [
        {
            "chartType": "rectangle",
            "numerator": 1,
            "denominator": 2,
            "instruction": qsTr("Select 0.5 of the rectangle.")
        },
        {
            "chartType": "rectangle",
            "numerator": 1,
            "denominator": 4,
            "instruction": qsTr("Select 0.25 of the rectangle.")
        },
        {
            "chartType": "rectangle",
            "numerator": 2,
            "denominator": 5,
            "instruction": qsTr("Select 0.4 of the rectangle.")
        },
        {
            "chartType": "rectangle",
            "numerator": 3,
            "denominator": 4,
            "instruction": qsTr("Select 0.75 of the rectangle.")
        },
        {
            "chartType": "rectangle",
            "numerator": 4,
            "denominator": 5,
            "instruction": qsTr("Select 0.8 of the rectangle.")
        }
        ],
        [
        {
            "chartType": "rectangle",
            "numerator": 5,
            "denominator": 4,
            "instruction": qsTr("Select 1.25 of a rectangle.")
        },
        {
            "chartType": "rectangle",
            "numerator": 7,
            "denominator": 5,
            "instruction": qsTr("Select 1.4 of a rectangle.")
        },
        {
            "chartType": "rectangle",
            "numerator": 3,
            "denominator": 2,
            "instruction": qsTr("Select 1.5 of a rectangle.")
        },
        {
            "chartType": "rectangle",
            "numerator": 9,
            "denominator": 6,
            "instruction": qsTr("Select 1.5 of a rectangle.")
        },
        {
            "chartType": "rectangle",
            "numerator": 14,
            "denominator": 8,
            "instruction": qsTr("Select 1.75 of a rectangle.")
        }
        ]
    ]
}
