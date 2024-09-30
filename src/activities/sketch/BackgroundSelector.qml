/* GCompris - BackgroundSelector.qml
 *
 * SPDX-FileCopyrightText: 2016 Toncu Stefan <stefan.toncu29@gmail.com>
 * SPDX-FileCopyrightText: 2018 Amit Sagtani <asagtani06@gmail.com>
 * SPDX-FileCopyrightText: 2024 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls.Basic
import "sketch.js" as Activity
import "../../core"

Rectangle {
    id: backgroundSelector
    color: "#ABCDEF"
    anchors.fill: parent
    visible: false
    z: 2000

    function close() {
        visible = false
    }

    GridView {
        id: gridView
        anchors.top: parent.top
        anchors.right: exitButton.left
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.margins: 2 * items.baseMargins
        cellWidth: items.isHorizontalLayout ? Math.floor(width * 0.2) : width * 0.33
        cellHeight: cellWidth
        model: Activity.backgroundImageSet

        delegate: Item {
            width: gridView.cellWidth
            height: gridView.cellHeight
            Image {
                id: imageFromGrid
                source: modelData
                anchors.centerIn: parent
                width: parent.width * 0.9
                height: width
                sourceSize.width: width
                sourceSize.height: width
                fillMode: Image.PreserveAspectFit
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if(index != 0) {
                        items.backgroundToLoad = imageFromGrid.source
                    } else {
                        items.backgroundToLoad = ""
                    }
                    backgroundSelector.close()
                }
            }
        }
    }

    GCButtonCancel {
        id: exitButton
        onClose: {
            backgroundSelector.close()
        }
    }
}
