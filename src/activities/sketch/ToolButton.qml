/* GCompris - ToolButton.qml
 *
 * SPDX-FileCopyrightText: 2024 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import GCompris 1.0

import "../../core"
import "qrc:/gcompris/src/core/core.js" as Core

Item {
    id: toolButton
    width: toolsArea.toolButtonsSize
    height: toolsArea.toolButtonsSize

    property bool isButtonSelected: false
    property alias iconSource: buttonIcon.source

    function buttonClicked() {
        return
    }

    Image {
        id: buttonIcon
        source: parent.iconSource
        height: toolsArea.toolButtonsSize - items.baseMargins
        width: height
        sourceSize.width: height
        sourceSize.height: height
        anchors.centerIn: parent
    }

    MouseArea {
        anchors.fill: parent
        onPressed: parent.scale = 0.9
        onReleased: parent.scale = 1
        enabled: !toolButton.isButtonSelected
        onClicked: {
            toolButton.buttonClicked()
        }
    }

    Rectangle {
        visible: toolButton.isButtonSelected
        anchors.fill: parent
        radius: items.baseMargins
        border.color: items.contentColor
        color: "transparent"
    }
}
