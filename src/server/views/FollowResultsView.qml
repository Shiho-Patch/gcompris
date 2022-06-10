/* GCompris - CreateClientView.qml
 *
 * SPDX-FileCopyrightText: 2021 Emmanuel Charruau <echarruau@gmail.com>
 *
 * Authors:
 *   Emmanuel Charruau <echarruau@gmail.com>
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.12

import "../components"
import "../../core"
import QtQuick.Controls 2.12
import "."


Item {
    Rectangle {
        anchors.fill: parent
        color: Style.colourBackground
        Text {
            anchors.centerIn: parent
            text: "Follow Results view"
        }
    }

    /*CommandBar {
        commandList: masterController.ui_commandController.ui_createClientViewContextCommands
    }*/
}
