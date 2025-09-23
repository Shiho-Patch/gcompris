/* GCompris - GraduatedLinesEditor.qml
 *
 * SPDX-FileCopyrightText: 2025 Ashutosh Singh <ashutoshas2610@gmail.com>
 *
 * Authors:
 *   Ashutosh Singh <ashutoshas2610@gmail.com>
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

import "../../singletons"
import "../../components"

import ".."

DatasetEditorBase {
    id: editor
    required property string textActivityData               // Json array stringified as stored in database (dataset_/dataset_content)
    property ListModel mainModel: ({})                      // The main ListModel, declared as a property for dynamic creation
    readonly property var prototypeStack: [ mainPrototype, subPrototype ]   // A stack of two prototypes
    property alias scrollMainLevel: scrollMainLevel         // To be accessible from mainToolBar
    property alias scrollSubLevel: scrollSubLevel           // To be accessible from subToolBar

    ListModel {
        id: mainPrototype
        property bool multiple: true
        ListElement { name: "title";      label: qsTr("Instructions");     type: "longString";    def: "" }
        ListElement { name: "rules";    label: qsTr("rules");   type: "model";      def: "{}" }
    }
    ListModel {
        id: subPrototype
        property bool multiple: false
        ListElement { name: "nbOfQuestions";    label: qsTr("Number of Questions"); type: "boundedDecimal";        def: "1"; decimalRange:'[0,10]';stepSize:"1";decimals:"0" }
        ListElement {name:"dataType"; label:qsTr("Question Type ") ;  type:"choice" ; def: '["fixed","random"]' }
        ListElement { name: "fitLimits";        label: qsTr("Fit Limits");          type: "boolean";    def: "true" }
        ListElement { name: "steps";            label: qsTr("Steps");               type: "string_array";     def: "[1]"  ;maxItems:5}
        ListElement { name: "rangeMax"; label:qsTr("Max right value"); type: "boundedDecimal"; def: "1"; decimalRange:'[0,9999999]';stepSize:"1"; decimals:"0"}
        ListElement { name: "rangeMin"; label:qsTr("Min left value"); type: "boundedDecimal"; def: "1"; decimalRange:'[0,9999999]';stepSize:"1"; decimals:"0"}
        ListElement { name:"targetNumber";  label:qsTr("Target number ") ; type:"boundedDecimal"; def: "1"; decimalRange:'[0,9999999]';stepSize:"1"; decimals:"0"}
        ListElement { name: "displayedRangeLengthMax"; label:qsTr("Display Range Length Max"); type: "boundedDecimal"; def: "1"; decimalRange:'[0,50]';stepSize:"1"; decimals:"0"}
        ListElement { name: "displayedRangeLengthMin"; label:qsTr("Display Range Length Min"); type: "boundedDecimal"; def: "1"; decimalRange:'[0,50]';stepSize:"1"; decimals:"0"}
    }
    QtObject {
          id: validator

          function validateRange(fieldName, newValue, modelIndex) {
              var currentRow = subRepeater.model.get(modelIndex)
              var rangeMin = parseFloat(currentRow.rangeMin)
              var rangeMax = parseFloat(currentRow.rangeMax)
              var targetNumber=parseFloat(currentRow.targetNumber)

              if (fieldName === "rangeMin" && newValue >= rangeMax && rangeMax >= 0) {
                  console.info("range Min cannot be greater than or equal to Range Max")
                  return false
              }
              if (fieldName === "rangeMax" && newValue <= rangeMin && rangeMin >= 0) {
                  console.info("range Max cannot be less than or equal to Range Min")
                  return false
              }
            //  validateTargetNumber()
              return true
          }

          function validateTargetNumber(targetNumber, modelIndex) {
              var currentRow = subRepeater.model.get(modelIndex)
              var rangeMin = parseFloat(currentRow.rangeMin)
              var rangeMax = parseFloat(currentRow.rangeMax)
              var step = parseFloat(currentRow.steps[0])

              // bassic range check
              if (targetNumber < rangeMin || targetNumber > rangeMax) {
                  console.info("============Target number must be within range===========")
                  return false
              }

              // check if target is reachable ie  (targetNumber - rangeMin) % step === 0   ex min0  and max is 10 but step 2 , target =3
              if ((targetNumber - rangeMin) % step === 0) {
                  return true
              }

              console.info("tarrget number is not reachable with given step")
              return false
          }
      }
        readonly property var dataTypeChoices: [
            { "datasetValue": "fixed", "displayedValue": qsTr("Fixed") },
            { "datasetValue": "random", "displayedValue": qsTr("Random") }
        ]

    RowLayout {
        anchors.fill: parent

        Rectangle {
            id: mainLevel
            Layout.preferredWidth: 250
            Layout.fillHeight: true
            color: "snow"
            border.width: 1

            EditToolBar {
                id: mainToolBar
                aView: mainView
                aPrototype: mainPrototype
                aModel: mainModel
                aScrollView: editor.scrollMainLevel

                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
            }

            ScrollView {
                id: scrollMainLevel
                anchors.top: mainToolBar.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 2
                ScrollBar.vertical.policy: ScrollBar.AlwaysOn
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                contentHeight: mainView.implicitHeight
                clip: true

                ColumnLayout {
                    id: mainView
                    property int current: -1
                    width: parent.width
                    spacing: 2

                    Repeater {
                        id: mainRepeater
                        model: editor.mainModel
                        Item {
                            id: mainLineItem
                            Layout.fillWidth: true
                            height: childrenRect.height

                            Rectangle {
                                anchors.fill: parent
                                color: (mainView.current === index) ? Style.selectedPalette.highlight : (index % 2) ? Style.selectedPalette.base : Style.selectedPalette.alternateBase
                                border.width: mainMouseArea.containsMouse ? 1 : 0
                            }

                            MouseArea {
                                id: mainMouseArea
                                anchors.fill: parent
                                hoverEnabled: true
                                propagateComposedEvents: true
                                onClicked:  mainView.current = index
                            }

                            ColumnLayout {
                                id: fieldsLayout
                                // Properties required by FieldEdit. Must be in the parent
                                property ListModel currentPrototype: mainPrototype
                                property ListModel currentModel: mainModel
                                property int modelIndex: index
                                width: parent.width
                                spacing: 2
                                FieldEdit { name: "title" }
                                FieldEdit { name: "rules" }
                            }
                        }
                    }

                    onCurrentChanged: {
                       subRepeater.model = mainModel.get(mainView.current).rules
                       subView.current = -1
                    }
                }
            }
        }

        Rectangle {
            id: subLevel
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "snow"
            border.width: 1

            EditToolBar {
                id: subToolBar
                aView: subView
                aPrototype: subPrototype
                aModel: (typeof subRepeater.model !== "undefined") ? subRepeater.model : null
                aScrollView: editor.scrollSubLevel

                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
            }

            ScrollView {
                id: scrollSubLevel
                anchors.top: subToolBar.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 2
                ScrollBar.vertical.policy: ScrollBar.AlwaysOn
                ScrollBar.horizontal.policy: ScrollBar.AsNeeded
                contentHeight: subView.implicitHeight
                clip: true

                ColumnLayout {
                    id: subView
                    property int current: -1
                    width: parent.width
                    spacing: 2

                    Repeater {
                        id: subRepeater
                        delegate: Item {
                            id: subLineItem
                            width: scrollSubLevel.width
                            height: childrenRect.height

                            Rectangle {
                                anchors.fill: parent
                                color: (subView.current === index) ? Style.selectedPalette.highlight : (index % 2) ? Style.selectedPalette.base : Style.selectedPalette.alternateBase
                                border.width: subMouseArea.containsMouse ? 1 : 0
                            }

                            MouseArea {
                                id: subMouseArea
                                anchors.fill: parent
                                hoverEnabled: true
                                propagateComposedEvents: true
                                onClicked: subView.current = index
                            }

                            ColumnLayout {
                                id: subFieldsLayout
                                // Properties required by FieldEdit. Must be in the parent
                                property ListModel currentPrototype: subPrototype
                                property ListModel currentModel: subRepeater.model
                                property int modelIndex: index
                                spacing: 2
                                FieldEdit { name: "nbOfQuestions" }
                                FieldEdit { name: "dataType" }

                                FieldEdit {
                                name: "fitLimits"
                                visible: dataType==="random"
                                }
                                FieldEdit { name: "steps" }
                                FieldEdit {
                                    name: "rangeMax"
                                    onFieldValueChanged: (fieldName, newValue, modelIndex) => {
                                                             console.info("Range Max changed:", fieldName, "=", newValue, "at index", modelIndex)
                                                             acceptChange = validator.validateRange("rangeMax", parseFloat(newValue), modelIndex)
                                                         }
                                }

                                FieldEdit {
                                    name: "rangeMin"
                                    onFieldValueChanged: (fieldName, newValue, modelIndex) => {
                                                             console.info("Range Min changed:", fieldName, "=", newValue, "at index", modelIndex)
                                                             acceptChange = validator.validateRange("rangeMin", parseFloat(newValue), modelIndex)
                                                         }
                                }
                                FieldEdit {
                                    name: "targetNumber"
                                    visible: dataType === "fixed"
                                    onFieldValueChanged: (fieldName, newValue,modelIndex)=>{
                                                             console.info("===========Target number changedd ==============")
                                                             console.info("4.  value of acceptChange is "+ acceptChange)/*
                                                             acceptChange=validator.validateTargetNumber(parseFloat(newValue),modelIndex)*/    //uncomment this line later
                                                             acceptChange=false;
                                                             console.info("5. value of acceptChange is " +  acceptChange)
                                                         }
                                    
                                }

                                FieldEdit {
                                    name: "displayedRangeLengthMax"
                                    visible: fitLimits === false
                                }

                                FieldEdit {
                                    name: "displayedRangeLengthMin"
                                    visible: fitLimits === false
                                }

                            }
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: mainModel = datasetEditor.jsonToListModel(prototypeStack, JSON.parse(textActivityData))
}


