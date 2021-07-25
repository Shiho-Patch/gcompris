    /* GCompris - Board.qml
 *
 * SPDX-FileCopyrightText: 2021 Harsh Kumar <hadron43@yahoo.com>
 *
 * Authors:
 *   Harsh Kumar <hadron43@yahoo.com>
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick 2.9
import GCompris 1.0

import "../../core"

Rectangle {
    id: board
    color: '#F6E1E1'
    radius: pitWidth / 2
    height: rowPlayer1.height + rowPlayer2.height + 3 * margin
    opacity: 0.85

    property double margin: 15 * ApplicationInfo.ratio
    property double pitWidth: (width - 7 * margin) / 6

    signal init
    onInit: {
        pitListModel1.clear()
        pitListModel2.clear()
        for(var i = 0; i < 6; ++i) {
            pitListModel1.append({ count: 4 })
            pitListModel2.append({ count: 4 })
        }
    }

    ListModel {
        id: pitListModel1
    }

    ListModel {
        id: pitListModel2
    }

    Row {
        id: rowPlayer1
        anchors{
            top: parent.top
            topMargin: margin
            left: parent.left
            leftMargin: margin
        }
        spacing: margin
        Repeater {
            id: pitRepeater1
            model: pitListModel1
            delegate: Pit {
                seeds: count
                width: pitWidth
            }
        }
    }

    Row {
        id: rowPlayer2
        anchors{
            bottom: parent.bottom
            bottomMargin: margin
            left: parent.left
            leftMargin: margin
        }
        spacing: margin
        Repeater {
            id: pitRepeater2
            model: pitListModel2
            delegate: Pit {
                seeds: count
                width: pitWidth
            }
        }
    }
}
