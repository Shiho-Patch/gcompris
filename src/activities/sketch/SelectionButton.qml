/* GCompris - SelectionButton.qml
 *
 * SPDX-FileCopyrightText: 2024 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Item {
    id: selectionButton
    width: buttonSize
    height: buttonSize

    property real buttonSize
    property bool isButtonSelected: false
    property alias iconSource: buttonIcon.source

    property alias self: selectionButton

    signal buttonClicked()

    Image {
        id: buttonIcon
        source: parent.iconSource
        height: parent.height - items.baseMargins
        width: height
        sourceSize.width: height
        sourceSize.height: height
        anchors.centerIn: parent
    }

    MouseArea {
        anchors.fill: parent
        onPressed: buttonIcon.scale = 0.9
        onReleased: buttonIcon.scale = 1
        enabled: !selectionButton.isButtonSelected
        onClicked: {
            selectionButton.buttonClicked()
        }
    }

    Rectangle {
        visible: selectionButton.isButtonSelected
        anchors.fill: parent
        radius: items.baseMargins
        border.color: items.contentColor
        color: "transparent"
    }
}
