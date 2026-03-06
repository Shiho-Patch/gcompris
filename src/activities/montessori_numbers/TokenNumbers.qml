/* GCompris - TokenNumbers.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.9
import "montessori_numbers.js" as Activity

Rectangle {
    id: token
    property int idx: 1
    property bool draggable: true
    width: mainArea.tokenSize
    height: mainArea.tokenSize
    radius: mainArea.tokenSize / 6
    color: ((mainArea.mainBase - idx) % 2) ? Activity.colorEven : Activity.colorOdd
    border.color: Activity.colorBorder
    border.width: 2

    // Drag token
    MouseArea {
        id: dragArea
        anchors.fill: parent
        drag.target: (token.draggable) ? parent : undefined
        drag.axis: Drag.XAndYAxis
        drag.smoothed: false
        onReleased: parent.Drag.drop()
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
            PropertyChanges { target: token; x: x; y: y; z: 100 }
        }
    ]
}
