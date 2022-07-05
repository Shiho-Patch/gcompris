/* GCompris - Comparator.qml
 *
 * SPDX-FileCopyrightText: 2022 Aastha Chauhan <aastha.chauhan01@gmail.com>
 *
 * Authors:
 *   Aastha Chauhan <aastha.chauhan01@gmail.com>
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.12
import GCompris 1.0
import QtQml.Models 2.12
import QtQuick.Controls 2.12

import "../../core"
import "comparator.js" as Activity

ActivityBase {
    id: activity

    onStart: focus = true
    onStop: {}

    pageComponent: Image{
        id: background
        source: "qrc:/gcompris/src/activities/checkers/resource/background-wood.svg"
        anchors.centerIn: parent
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        sourceSize.height: height
        signal start
        signal stop

        Component.onCompleted: {
            activity.start.connect(start)
            activity.stop.connect(stop)
        }

        // Add here the QML items you need to access in javascript
        QtObject {
            id: items
            property Item main: activity.main
            property alias background: background
            property alias bar: bar
            property alias bonus: bonus
            readonly property var levels: activity.datasetLoader.data
            property alias dataListModel: dataListModel
            property int selected: -1
            property double spacing: 50
            property double size: 90
            property int step: 0
            property int numOfRowsSelected: 0

        }

        onStart: { Activity.start(items) }
        onStop: { Activity.stop() }

        Item {
            id: layoutArea
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                bottom: bar.top
                bottomMargin: bar.height * 0.2
            }
        }

        ListModel {
            id: dataListModel
        }
        Item {
            id: selectedAnswerArea
            height: layoutArea.height * 0.1
            width: layoutArea.width
            anchors.bottom: symbolSelectionRow.top
            anchors.bottomMargin: items.size
            anchors.topMargin: 20 * ApplicationInfo.ratio
                GCText {
                    id:leftHandSideHighlightDisplay
                    color: "#FFFFFF"
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    anchors.right: inputAreaHighlightDisplay.left
                    anchors.rightMargin: items.size
                    height: parent.height
                    text: (items.selected === -1) ? "" : dataListModel.get(items.selected).leftHandSide.toString()
                }

                Rectangle {
                        id: inputAreaHighlightDisplay
                        height: parent.height
                        width: parent.height
                        anchors.horizontalCenter: parent.horizontalCenter
                        radius: 10
                        color: "#E8E8E8"
                        visible: items.selected !== -1
                        GCText {
                            anchors.centerIn: parent
                            color: "#000000"
                            text: (items.step === 1 && items.selected !== -1) ? dataListModel.get(items.selected).symbol : ""
                            anchors.fill : parent
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                }

                GCText {
                    id:rightHandSideHighlightDisplay
                    color: "#FFFFFF"
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    anchors.left: inputAreaHighlightDisplay.right
                    anchors.leftMargin: items.size
                    height: parent.height
                    text: (items.selected === -1) ? "" : dataListModel.get(items.selected).rightHandSide.toString()
                }
        }
    }
}
