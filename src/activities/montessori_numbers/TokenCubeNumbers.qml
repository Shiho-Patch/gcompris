/* GCompris - TokenCubeNumbers.qml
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
    id: tokencube
    property int    value: mainArea.mainBase
    property bool   droppable: true
    width:  1.45 * (mainArea.tokenSize * mainArea.mainBase)
    height: 1.45 * (mainArea.tokenSize * mainArea.mainBase)
    color: "#88888888"
    radius: 3

    Row {               // A Tokencube is an overlapping row of Tokentabs
        id: cubrow
        spacing: (mainArea.tokenSize / 2) - (mainArea.tokenSize * mainArea.mainBase)    // Negative spacing to overlap
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        Repeater {
            id: cube
            model: tokencube.value
            TokenTabNumbers {
                value: mainArea.mainBase
                droppable: false
                y: -(mainArea.tokenSize / 2) * index
                color: "transparent"
            }
        }
    }

    // Drop into tokencub
    DropArea {
        id: dropcub
        anchors.fill: (droppable) ? parent : undefined      // Active if droppable
        keys: [ "dropcub" ]
    }
}
