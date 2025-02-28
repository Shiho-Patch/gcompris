/* GCompris - Data.qml
 *
 * SPDX-FileCopyrightText: 2019 Shubham Mishra <shivam828787@gmail.com>
 *
 * Authors:
 *   Shubham Mishra <shivam828787@gmail.com>
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import GCompris 1.0

Data {
    objective: qsTr("Funny (large) grids.")
    difficulty: 3
    data: [
          { // Heart (small)
            "columns": 6,
            "image":
                [
                0,1,0,0,1,0,
                1,2,1,1,2,1,
                1,2,2,2,2,1,
                0,1,2,2,1,0,
                0,0,1,1,0,0
            ]
        },
        { // Arrow
          "columns": 8,
          "image":
              [
              0,0,0,4,4,0,0,0,
              0,0,4,5,5,4,0,0,
              0,4,5,5,5,5,4,0,
              4,4,4,5,5,4,4,4,
              0,0,4,5,5,4,0,0,
              0,0,4,5,5,4,0,0,
              0,0,4,4,4,4,0,0,
          ]
        },
        { // Rainbow
          "columns": 8,
          "image":
              [
              1,1,2,2,5,3,4,0,
              1,1,2,2,5,3,4,0,
              1,1,2,2,5,3,4,0,
              0,1,1,2,2,5,3,4,
              0,1,1,2,2,5,3,4,
              0,0,1,1,2,2,5,3,
              0,0,0,1,1,2,2,5,
          ]
        },
        { // Shield
          "columns": 8,
          "image":
              [
              0,5,5,5,5,5,5,0,
              0,5,2,4,4,4,5,0,
              0,5,2,4,4,4,5,0,
              0,5,2,4,4,4,5,0,
              0,5,2,4,4,4,5,0,
              0,0,5,2,4,5,0,0,
              0,0,0,5,5,0,0,0,
          ]
        },
    ]
}
