/* GCompris - Card.qml
 *
 * SPDX-FileCopyrightText: 2022 Samarth Raj <mailforsamarth@gmail.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.12
import "../../core"

Rectangle {
    id: numberCard
    visible: visibility
    height: selected ? cardSize : cardSize * 0.9
    width: selected ? cardSize : cardSize * 0.9
    color: isSignSymbol ? "transparent" : (clickable ? "#FFFB9A" : "orange")
    border.color: isSignSymbol ? "transparent" : "black"
    border.width: 3
    radius: 15

    property bool selected: false

    signal clicked

    GCText {
        id: numberText
        width: parent.width
        height: parent.height
        anchors.centerIn: parent
        color: "black"
        text: value
        fontSizeMode: Text.Fit
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
    }

    MouseArea {
        anchors.fill: parent
        enabled: clickable
        onClicked: {
            numberCard.clicked();
        }
    }
}
