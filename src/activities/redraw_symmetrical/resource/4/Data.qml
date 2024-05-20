/* GCompris - Data.qml
 *
 * SPDX-FileCopyrightText: 2019 Shubham Mishra <shivam828787@gmail.com>
 * SPDX-FileCopyrightText: 2020 Deepak Kumar <deepakdk2431@gmail.com>
 *
 * Authors:
 *   Shubham Mishra <shivam828787@gmail.com>
 *   Deepak Kumar <deepakdk2431@gmail.com>
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import GCompris 1.0

Data {
    objective: qsTr("Funny grids.")
    difficulty: 5
    data: [
        {
            // Half prism
            "columns": 3,
            "image":
                [
                0,0,1,
                0,1,1,
                0,0,1,

            ]
        },
        {
            // Half square
            "columns": 3,
            "image":
                [
                1,1,1,
                1,0,0,
                1,1,1,

            ]
        },
        {
            // Star
            "columns": 4,
            "image":
                [
                0,0,0,1,
                0,1,1,1,
                0,0,1,1,
                0,1,0,0,
            ]
        },
        {
            // Arrow
            "columns": 8,
            "image":
                [
                0,0,0,6,0,0,0,0,
                0,0,0,6,6,0,0,0,
                0,0,6,3,3,6,6,0,
                6,6,3,3,3,3,3,6,
                6,6,3,3,3,3,3,6,
                0,0,6,3,3,6,6,0,
                0,0,0,6,6,0,0,0,
                0,0,0,6,0,0,0,0,
            ]
        },
        {
            // Rainbow
            "columns": 8,
            "image":
                [
                0,0,0,0,1,1,2,2,
                0,0,0,1,1,2,2,3,
                0,0,1,1,2,2,3,4,
                0,1,1,2,2,3,4,5,
                1,1,2,2,3,4,5,0,
                1,2,2,3,4,5,0,0,
                2,2,3,4,5,0,0,0,
                2,3,4,5,0,0,0,0,
            ]
        },
        { // Mushroom
          "columns": 8,
          "image":
              [
              0,0,1,1,1,1,0,0,
              0,1,6,6,1,1,1,0,
              0,1,6,6,1,1,1,0,
              0,1,1,1,1,6,1,0,
              0,1,1,6,1,1,1,0,
              0,0,0,2,2,0,0,0,
              0,0,0,2,2,0,0,0,
          ]
        },
    ]
}
