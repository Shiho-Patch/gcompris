/* GCompris - TokenTabQuantities.qml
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
    id: tokenTab
    property bool draggable: true
    property bool shakeable: false
    property alias shaking: anim.running
    property alias addOneBar: addOneBar
    property alias holdbackBar: holdbackBar
    property alias removeOneBar: removeOneBar
    property int value: 1
    property alias tabRow: tabRow
    property alias animState:  barAnim.state
    property alias showTab: showTab
    property int animDuration: 500
    width:  mainArea.tokenSize * mainArea.mainBase
    height: mainArea.tokenSize * mainArea.mainBase
    anchors.margins: 0
    color: "transparent"
    radius: 3

    function stopBarAnim() {
        barAnim.state = ""
        barAnim.visible = false
        if (tokenTab.value < mainArea.mainBase)
            tokenTab.value++
        if (tokenTab.value === mainArea.mainBase) {
            tokenTab.value = 0
            if (items.nbDigits > 2) {   // if more than two digits, trigger holdback
                items.dropBoard.tokCub.holdbackTab.start()
            }
        }
    }

    Row {
        id: tabRow
        spacing: 0
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        Repeater {
            id: repeatBar
            model: tokenTab.value
            TokenBarQuantities {
                value: mainArea.mainBase
                color: "transparent"
                draggable: !tokenTab.draggable
            }
        }
    }

    // Invisible tokenbar. Used for animation
    TokenBarQuantities {
        id: barAnim
        value: mainArea.mainBase
        x: tokenTab.width + items.dropBoard.tokBar.barColumn.x
        visible: false
        draggable: false
        anchors.fill: undefined
    }

    SequentialAnimation {
        id: addOneBar
        alwaysRunToEnd: true
        ScriptAction {  // Set bar position before animation starts. Works fine with a script
            script: {
                barAnim.x = tokenTab.mapFromItem(items.tokenBoard.barPannel, (items.tokenBoard.barPannel.width - mainArea.tokenSize)/2, 0).x
                barAnim.y = tokenTab.mapFromItem(items.tokenBoard.barPannel, 0, items.tokenBoard.barPannel.theBar.y).y
                barAnim.scale = items.tokenBoard.boardScale
                barAnim.rotation = items.tokenBoard.barPannel.theBar.barColumn.rotation
                barAnim.opacity = 0.5
                barAnim.visible = true
            }
        }
        // Set bar position before animation starts. This way, y property is wrong ?
//        PropertyAction { target: barAnim; property: "x"; value: tokenTab.mapFromItem(items.tokenBoard.barPannel, (items.tokenBoard.barPannel.width - mainArea.tokenSize)/2, 0).x }
//        PropertyAction { target: barAnim; property: "y"; value: tokenTab.mapFromItem(items.tokenBoard.barPannel, 0, items.tokenBoard.barPannel.theBar.y).y }
//        PropertyAction { target: barAnim; property: "scale"; value: items.tokenBoard.boardScale }
//        PropertyAction { target: barAnim; property: "rotation"; value: items.tokenBoard.barPannel.theBar.barColumn.rotation }
//        PropertyAction { target: barAnim; property: "opacity"; value: 0.5 }
//        PropertyAction { target: barAnim; property: "visible"; value: true }
        ParallelAnimation {
            NumberAnimation { target: barAnim; property: "x"; to: tokenTab.value * mainArea.tokenSize; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: barAnim; property: "y"; to: 0; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: barAnim; property: "scale"; to: 1; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: barAnim; property: "rotation"; to: 0; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: barAnim; property: "opacity"; to: 1; easing.type: Easing.OutCubic; duration: animDuration }
        }
        ScriptAction { script: { stopBarAnim() } }
    }

    SequentialAnimation {
        id: holdbackBar
        alwaysRunToEnd: true
        ScriptAction {              // Set bar position before animation starts
            script: {
                barAnim.x = tokenTab.mapFromItem(items.dropBoard.tokBar, items.dropBoard.tokBar.barColumn.x, 0).x
                barAnim.y = 0
                barAnim.visible = true
            }
        }
        ParallelAnimation {
            NumberAnimation { target: barAnim; property: "x"; to: tokenTab.value * mainArea.tokenSize; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: barAnim; property: "y"; to: 0; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: barAnim; property: "scale"; to: 1; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: barAnim; property: "rotation"; to: 0; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: barAnim; property: "opacity"; to: 1; easing.type: Easing.OutCubic; duration: animDuration }
        }
        ScriptAction { script: { stopBarAnim() } }
    }

    SequentialAnimation {
        id: removeOneBar
        alwaysRunToEnd: true
        NumberAnimation { target: repeatBar.itemAt(repeatBar.count-1); property: "opacity"; to: 0; easing.type: Easing.OutCubic; duration: animDuration }
        ScriptAction {
            script: {
                if (tokenTab.value > 0)
                    tokenTab.value--
            }
        }
    }

    NumberAnimation {
        id: showTab
        target: tokenTab
        property: "opacity"
        from: 0.0
        to: 1.0
        duration: 500
    }

    // Drag or clic in tokentab
    MouseArea {
        id: dragArea
        anchors.fill: (tokenTab.draggable) ? parent : undefined
        drag.target: (tokenTab.draggable) ? parent : undefined
        drag.axis: Drag.XAndYAxis
        drag.smoothed: false
        onReleased: parent.Drag.drop()
    }

    Drag.active: dragArea.drag.active
    Drag.keys: [ "dropcub" ]
    Drag.hotSpot {
        x: tokenTab.width / 2
        y: tokenTab.height / 2
    }

    states: [
        State {
            name: 'dragged'
            when: tokenTab.Drag.active
            PropertyChanges { target: tokenTab; x: x; y: y }
        }
    ]

    SwingAnimation {
        id: anim
        target: tabRow
        amplitude: 3
    }
}
