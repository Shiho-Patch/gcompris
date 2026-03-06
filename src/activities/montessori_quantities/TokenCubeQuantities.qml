/* GCompris - TokenCubeQuantities.qml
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
    id: tokenCub
    property int value: mainArea.mainBase
    property alias animState:  tabAnim.state
    property alias addOneTab: addOneTab
    property alias holdbackTab: holdbackTab
    property alias removeOneTab: removeOneTab
    property int animDuration: 500
    width:  1.45 * (mainArea.tokenSize * mainArea.mainBase)
    height: 1.45 * (mainArea.tokenSize * mainArea.mainBase)
    color: Activity.boardColor
    radius: 3

    function stopTabAnim() {
        tokenCub.value++
        tabAnim.visible = false
        tabAnim.state = ""
        if (tokenCub.value === mainArea.mainBase) {
            tokenCub.value = 0
            // Set behavior here when overflow
        }
    }

    Row {
        id: cubRow
        spacing: (mainArea.tokenSize / 2) - (mainArea.tokenSize * mainArea.mainBase)    // Negative spacing to overlap
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        Repeater {
            id: repeatTab
            model: tokenCub.value
            TokenTabQuantities {
                value: mainArea.mainBase
                y: -(mainArea.tokenSize / 2) * index
                color: "transparent"
            }
        }
    }

    // Invisible tokenTab. Used for animation when tokenTab is full
    TokenTabQuantities {
        id: tabAnim
        value: mainArea.mainBase
        x: tokenCub.width + items.dropBoard.tokTab.tabRow.x + 10
        y: tokenCub.height - items.dropBoard.tokTab.height
        visible: false
        draggable: false
        anchors.fill: undefined

    }

    SequentialAnimation {
        id: addOneTab
        alwaysRunToEnd: true
        ScriptAction {  // Set tab position before animation starts. Works fine with a script
            script: {
                tabAnim.x = tokenCub.mapFromItem(items.tokenBoard.tabPannel, (items.tokenBoard.tabPannel.width - (mainArea.mainBase * mainArea.tokenSize))/2, 0).x
                tabAnim.y = tokenCub.mapFromItem(items.tokenBoard.tabPannel, 0, items.tokenBoard.tabPannel.theTab.y).y
                tabAnim.scale = items.tokenBoard.boardScale
                tabAnim.rotation = items.tokenBoard.tabPannel.theTab.tabRow.rotation
                tabAnim.opacity = 0.5
                tabAnim.visible = true
            }
        }
        // Set tab position before animation starts. This way, y property is wrong ?
//        PropertyAction { target: tabAnim; property: "x"; value: tokenCub.mapFromItem(items.tokenBoard.tabPannel, (items.tokenBoard.tabPannel.width - (mainArea.mainBase * mainArea.tokenSize))/2, 0).x }
//        PropertyAction { target: tabAnim; property: "y"; value: tokenCub.mapFromItem(items.tokenBoard.tabPannel, 0, items.tokenBoard.tabPannel.theTab.y).y }
//        PropertyAction { target: tabAnim; property: "scale"; value: items.tokenBoard.boardScale }
//        PropertyAction { target: tabAnim; property: "rotation"; value: items.tokenBoard.tabPannel.theTab.tabRow.rotation }
//        PropertyAction { target: tabAnim; property: "opacity"; value: 0.5 }
//        PropertyAction { target: tabAnim; property: "visible"; value: true }
        ParallelAnimation {
            NumberAnimation { target: tabAnim; property: "x"; to: repeatTab.count * mainArea.tokenSize / 2; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: tabAnim; property: "y"; to: (tokenCub.height - items.dropBoard.tokTab.height) - (repeatTab.count * mainArea.tokenSize / 2); easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: tabAnim; property: "scale"; to: 1; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: tabAnim; property: "rotation"; to: 0; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: tabAnim; property: "opacity"; to: 1; easing.type: Easing.OutCubic; duration: animDuration }
        }
        ScriptAction { script: { stopTabAnim() } }
    }

    SequentialAnimation {
        id: holdbackTab
        alwaysRunToEnd: true
        ScriptAction {              // Set bar position before animation starts
            script: {
                tabAnim.x = tokenCub.mapFromItem(items.dropBoard.tokTab, 0, 0).x
                tabAnim.y = tokenCub.mapFromItem(items.dropBoard.tokTab, 0, 0).y
                tabAnim.visible = true
            }
        }
        ParallelAnimation {
            NumberAnimation { target: tabAnim; property: "x"; to: repeatTab.count * mainArea.tokenSize / 2; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: tabAnim; property: "y"; to: (tokenCub.height - items.dropBoard.tokTab.height) - (repeatTab.count * mainArea.tokenSize / 2); easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: tabAnim; property: "scale"; to: 1; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: tabAnim; property: "rotation"; to: 0; easing.type: Easing.OutCubic; duration: animDuration }
            NumberAnimation { target: tabAnim; property: "opacity"; to: 1; easing.type: Easing.OutCubic; duration: animDuration }
        }
        ScriptAction { script: { stopTabAnim() } }
    }

    SequentialAnimation {
        id: removeOneTab
        alwaysRunToEnd: true
        NumberAnimation { target: repeatTab.itemAt(repeatTab.count-1); property: "opacity"; to: 0; easing.type: Easing.OutCubic; duration: animDuration }
        ScriptAction {
            script: {
                if (tokenCub.value > 0)
                    tokenCub.value--
            }
        }
    }
}
