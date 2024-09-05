/* GCompris - SettingsBrushTool.qml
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
    id: settingsBrushTool

    // placeHolder content for tests...
    property color color1
    property color color2

    Rectangle {
        id: brushModeListArea
        width: parent.width * 0.3
        height: parent.height
        anchors.top: parent.top
        anchors.left: parent.left
        color: parent.color1
    }

    Rectangle {
        id: brushModeSettingsArea
        width: parent.width - brushModeListArea.width - items.baseMargins
        height: parent.height
        anchors.top: parent.top
        anchors.right: parent.right
        color: parent.color2
    }
}
