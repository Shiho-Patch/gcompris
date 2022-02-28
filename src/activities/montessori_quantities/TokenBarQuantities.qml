/* GCompris - TokenBarQuantities.qml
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
    id: tokenBar
    property bool draggable: true
    property bool shakeable: false
    property alias shaking: anim.running
    property alias addOneToken: addOneToken
    property alias removeOneToken: removeOneToken
    property int value: 1
    property alias barColumn: barColumn
    property alias animState:  tokAnim.state
    property alias showBar: showBar
    property int animDuration: 500
    property bool upsideDown: false
    width:  mainArea.tokenSize
    height: mainArea.tokenSize * mainArea.mainBase
    anchors.margins: 0
    color: "transparent"
    radius: 3

    function stopTokAnim() {
        tokAnim.state = ""
        tokAnim.visible = false
        if (tokenBar.value < mainArea.mainBase)
            tokenBar.value++
        if (items.nbDigits > 1) {   // if more than one digit, trigger holback
            if (tokenBar.value === mainArea.mainBase) {
                tokenBar.value = 0
                items.dropBoard.tokTab.holdbackBar.start()
            }
        }
    }

    Column {
        id: barColumn
        spacing: 0
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        rotation: (upsideDown) ? 180 : 0
        Repeater {
            id: repeatTok
            model: tokenBar.value
            TokenQuantities {
                idx: index
                color: ((index % 2 === 0) !== upsideDown) ? Activity.colorOdd : Activity.colorEven  // this evaluation is an XOR
                draggable: !tokenBar.draggable
            }
        }
    }

    // Invisible token. Used for animation
    TokenQuantities {
        id: tokAnim
        x: 2 * mainArea.tokenSize
        y: tokenBar.height + 5 + items.tokenBoard.tokPannel.theTok.y
        color: items.tokenBoard.tokPannel.theTok.color
        visible: false
        opacity: 0.0
        draggable: false
        anchors.fill: undefined
    }

    SequentialAnimation {
        id: addOneToken
        alwaysRunToEnd: true
        // Set bar position before animation starts.
        PropertyAction { target: tokAnim; property: "x"; value: 2 * mainArea.tokenSize }
        PropertyAction { target: tokAnim; property: "y"; value: tokenBar.height + 5 + items.tokenBoard.tokPannel.theTok.y }
        PropertyAction { target: tokAnim; property: "opacity"; value: 0.5 }
        PropertyAction { target: tokAnim; property: "visible"; value: true }
        ParallelAnimation {
            NumberAnimation { target: tokAnim; property: "x"; to: 2 * mainArea.tokenSize; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: tokAnim; property: "y"; to: tokenBar.height - ((tokenBar.value + 1) * mainArea.tokenSize); easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: tokAnim; property: "opacity"; to: 1; easing.type: Easing.OutCubic; duration: animDuration }
        }
        ScriptAction { script: { stopTokAnim() } }
    }

    SequentialAnimation {
        id: removeOneToken
        alwaysRunToEnd: true
        NumberAnimation { target: repeatTok.itemAt(repeatTok.count-1); property: "opacity"; to: 0; easing.type: Easing.OutCubic; duration: animDuration }
        ScriptAction {
            script: {
                if (tokenBar.value > 0)
                    tokenBar.value--
            }
        }
    }

    NumberAnimation {
        id: showBar
        target: tokenBar
        property: "opacity"
        from: 0.0
        to: 1.0
        duration: 1500
    }

    // Drag or click in tokenbar
    MouseArea {
        id: dragArea
        anchors.fill: (tokenBar.draggable) ? parent : undefined
        drag.target: (tokenBar.draggable) ? parent : undefined
        drag.axis: Drag.XAndYAxis
        drag.smoothed: false
        onReleased: parent.Drag.drop()
    }

    Drag.active: dragArea.drag.active
    Drag.keys: [ "droptab" ]
    Drag.hotSpot {
        x: tokenBar.width / 2
        y: tokenBar.height / 2
    }

    states: [
        State {
            name: 'dragged'
            when: tokenBar.Drag.active
            PropertyChanges { target: tokenBar; x: x; y: y }
        }
    ]

    SwingAnimation {
        id: anim
        target: barColumn
        amplitude: 5
    }
}
