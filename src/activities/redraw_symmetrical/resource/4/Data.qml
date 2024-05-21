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
            // Arrow
            "columns": 8,
            "image":
                [
                0,0,0,4,0,0,0,0,
                0,0,0,4,4,0,0,0,
                0,0,4,3,3,4,4,0,
                4,4,3,3,3,3,3,4,
                4,4,3,3,3,3,3,4,
                0,0,4,3,3,4,4,0,
                0,0,0,4,4,0,0,0,
                0,0,0,4,0,0,0,0,
            ]
        },
        {
            // Rainbow
            "columns": 8,
            "image":
                [
                0,0,0,0,1,1,2,2,
                0,0,0,1,1,2,2,5,
                0,0,1,1,2,2,5,3,
                0,1,1,2,2,5,3,4,
                1,1,2,2,5,3,4,0,
                1,2,2,5,3,4,0,0,
                2,2,5,3,4,0,0,0,
                2,5,3,4,0,0,0,0,
            ]
        },
    ]
}
