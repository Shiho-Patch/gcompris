/* GCompris - ComparatorText.qml
 *
 * SPDX-FileCopyrightText: 2022 Aastha Chauhan <aastha.chauhan01@gmail.com>
 *
 * Authors:
 *   Aastha Chauhan <aastha.chauhan01@gmail.com>
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.12
import GCompris 1.0

import "../../core"
import "comparator.js" as Activity

GCText {
    font.bold: currentlySelected === true
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter
    fontSizeMode: Text.Fit

    readonly property bool currentlySelected: modelIndex === items.selectedLine

    MouseArea {
        anchors.fill: parent
        onClicked: {
            Activity.mouseAreaAction(modelIndex)
        }
    }
}
