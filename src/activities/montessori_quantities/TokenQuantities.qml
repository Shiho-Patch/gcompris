/* GCompris - TokenQuantities.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.9
import GCompris 1.0

import "../../core"
import "montessori_quantities.js" as Activity

Rectangle {
    id: token
    property int idx: 1
    property bool draggable: true
    property bool shakeable: false
    property alias shaking: anim.running
    property alias showTok: showTok
    width: mainArea.tokenSize
    height: mainArea.tokenSize
    radius: mainArea.tokenSize / 6
    color: (id % 2) ? Activity.colorOdd : Activity.colorEven
    border.color: Activity.colorBorder
    border.width: 2

//    GCText {    // display token index for debug
//        anchors.fill: parent
//        anchors.centerIn: parent.Center
//        text: idx
//        fontSize: tinySize / 2
//        horizontalAlignment: Text.AlignHCenter
//    }

    NumberAnimation {
        id: showTok
        target: token
        property: "opacity"
        from: 0.0
        to: 1.0
        duration: 500
    }

    // Drag or clic in token
    MouseArea {
        id: dragArea
        anchors.fill: parent
        drag.target: (token.draggable) ? parent : undefined
        drag.axis: Drag.XAndYAxis
        drag.smoothed: false
        onReleased: parent.Drag.drop()
    }

    Drag.active: dragArea.drag.active
    Drag.keys: [ "dropBar" ]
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

    SwingAnimation {
        id: anim
        target: token
        amplitude: 15
    }
}
