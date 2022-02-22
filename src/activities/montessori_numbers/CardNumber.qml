/* GCompris - CardNumber.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.9

import "../../core"
import "montessori_numbers.js" as Activity

Rectangle {
    id: cardNum
    property int value: -1
    property bool droppable: false
    property int nbDigit: 1
    width: nbDigit * 2 * mainArea.tokenSize
    height: 3 * mainArea.tokenSize
    color: (dragArea.containsMouse && (items.selectedItem !== -1)) ? Activity.colorHover : Activity.colorOdd
    border.color: "black"
    border.width: mainArea.tokenSize / 10
    radius: 8

    GCText {
        id: cardtext
        anchors.centerIn: parent
        text: (value === -1) ? "" : value
        color: "black"
        fontSize: mediumSize
    }

    MouseArea {
        id: dragArea
        anchors.fill: (cardNum.droppable) ? parent : undefined
        hoverEnabled: true
        onClicked: {
            if (items.selectedItem !== -1) {
                cardNum.value = (items.nbDigits === 1) ? (items.selectedItem + 1) : items.selectedItem
                items.audioVoices.play("qrc:/gcompris/src/core/resource/sounds/scroll.wav")
                items.selectedItem = -1                     // stop swinging card
            }
        }
    }
}
