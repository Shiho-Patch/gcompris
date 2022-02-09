/* GCompris - Token.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   This program is free software; you can redistribute it and/or modify
 *   it under the terms of the GNU General Public License as published by
 *   the Free Software Foundation; either version 3 of the License, or
 *   (at your option) any later version.
 *
 *   This program is distributed in the hope that it will be useful,
 *   but WITHOUT ANY WARRANTY; without even the implied warranty of
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *   GNU General Public License for more details.
 *
 *   You should have received a copy of the GNU General Public License
 *   along with this program; if not, see <https://www.gnu.org/licenses/>.
 */
import QtQuick 2.9
import GCompris 1.0

import "../../core"
import "quantities.js" as Activity

Rectangle {
    id: token
    property int    idx: 1
    property bool   draggable: true
    width: mainArea.tokenSize
    height: mainArea.tokenSize
    radius: mainArea.tokenSize / 6
    color: ((mainArea.mainbase - idx) % 2) ? Activity.coloreven : Activity.colorodd
    border.color: Activity.colorborder
    border.width: 2

    // Drag token
    MouseArea {
        id: dragArea
        anchors.fill: parent
        drag.target: (token.draggable) ? parent : undefined
        drag.axis: Drag.XAndYAxis
        drag.smoothed: false
        onReleased: parent.Drag.drop()
        onClicked: {
            items.dropBoard.tbar.addToBar()
            Activity.checkresult()
        }
    }

    Drag.active: dragArea.drag.active
    Drag.keys: [ "dropbar" ]
    Drag.hotSpot {
        x: token.width / 2
        y: token.height / 2
    }

    states: [
        State {
            name: 'dragged'
            when: token.Drag.active
            PropertyChanges { target: token; x: x; y: y }
        }
    ]
}
