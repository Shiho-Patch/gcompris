/* GCompris - CardQuantities.qml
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

Rectangle {
    property int value: 0
    property alias txtColor: txt.color
    width: 3 * mainArea.tokenSize
    height: 3 * mainArea.tokenSize
    color: "white"
    border.color: "black"
    border.width: 2
    radius: 8

    GCText {
        id: txt
        anchors.centerIn: parent
        text: value
        fontSize: mediumSize
    }
}
