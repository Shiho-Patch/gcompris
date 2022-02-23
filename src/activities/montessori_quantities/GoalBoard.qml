/* GCompris - GoalBoard.qml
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
    id: goalBoard
    property alias card1: card1
    property alias card2: card2
    property alias card3: card3
    anchors.horizontalCenter: parent.horizontalCenter
    height: 4 * mainArea.tokenSize
    width: mainArea.width / 2
    radius: 10
    color: Activity.boardColor

    // Display goal with 3 cards
    Row {
        spacing: 10
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        CardQuantities { id: card1; txtColor: "red"; visible: items.nbDigits > 2 }              // hundreds
        CardQuantities { id: card2; txtColor: "blue"; visible: items.nbDigits > 1 }             // tens
        CardQuantities { id: card3; txtColor: "green" }                                         // units
    }
}
