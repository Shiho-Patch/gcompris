/* GCompris - TensComplementSwapEditor.qml
 *
 * SPDX-FileCopyrightText: 2026 Timothée Giet <animtim@gmail.com>
 *
 * Authors:
 *   Timothée Giet <animtim@gmail.com>
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls.Basic

import "../../singletons"
import "../../components"

import ".."


DatasetEditorBase {
    id: editor
    required property string textActivityData               // Json array stringified as stored in database (dataset_/dataset_content)
    property ListModel mainModel: ({})                      // The main ListModel, declared as a property for dynamic creation
    readonly property var prototypeStack: [ editor.mainPrototype, editor.subPrototype ]   // A stack of two prototypes

    property ListModel mainPrototype: ListModel {
        property bool multiple: true
        ListElement { name: "values";       label: qsTr("Additions");   type: "model";      def: "[]"}
    }

    property ListModel subPrototype: ListModel {
        property bool multiple: true
        ListElement { name: "randomValues";  label: qsTr("Random operands");       type: "boolean";        def: "true" }
        ListElement { name: "numberOfElements"; label: qsTr("Number of operands"); type: "boundedDecimal"; def: "4";  decimalRange: '[4, 6]'; stepSize: 1; decimals: 0 }
        ListElement { name: "numberValue";    label: qsTr("Operands"); type: "number_array"; def: '[]' }
        ListElement { name: "randomizeOrder";      label: qsTr("Shuffle");     type: "boolean";    def: "true" }
    }

    StyledSplitView {
        anchors.fill: parent

        EditorBox {
            id: levelEditor
            SplitView.minimumWidth: levelEditor.minWidth
            SplitView.preferredWidth: editor.width * 0.25 - Style.margins
            SplitView.fillHeight: true
            editorPrototype: editor.mainPrototype
            editorModel: editor.mainModel

            fieldsComponent: Component {
                Column {
                    id: fieldsColumn
                    // Properties required by FieldEdit. Must be in the parent
                    property ListModel currentPrototype: levelEditor.editorPrototype
                    property ListModel currentModel: levelEditor.editorModel
                    property int modelIndex: parent.index
                    x: Style.margins
                    y: Style.margins
                    spacing: Style.smallMargins

                    FieldEdit { name: "values"; visible: !fieldsColumn.randomValues }
                }
            }

            onCurrentChanged: {
                subLevelEditor.current = -1;
                if(current > -1 && current < editorModel.count) {
                    subLevelEditor.editorModel = editor.mainModel.get(levelEditor.current).values;
                } else {
                    subLevelEditor.editorModel = null;
                }
            }
        }

        EditorBox {
            id: subLevelEditor
            SplitView.minimumWidth: subLevelEditor.minWidth
            SplitView.fillWidth: true
            SplitView.fillHeight: true
            editorPrototype: editor.subPrototype
            editorModel: null // set in levelEditor onCurrentChanged

            toolBarEnabled: levelEditor.current != -1
            addEnabled: editorModel && editorModel.count < 4 // Max 4 questions per level to avoid layout overflow

            fieldsComponent: Component {
                Column {
                    id: subLevelFieldColumn
                    // Properties required by FieldEdit. Must be in the parent
                    property ListModel currentPrototype: subLevelEditor.editorPrototype
                    property ListModel currentModel: subLevelEditor.editorModel
                    property int modelIndex: parent.index
                    x: Style.margins
                    y: Style.margins
                    spacing: Style.smallMargins

                    readonly property bool randomValues: currentModel &&
                        currentModel.get(modelIndex) ?
                            currentModel.get(modelIndex).randomValues : true

                    FieldEdit { name: "randomValues" }

                    // For Random mode
                    FieldEdit { name: "numberOfElements"; visible: subLevelFieldColumn.randomValues }

                    // For Fixed mode
                    FieldEdit {
                        name: "numberValue"
                        visible: !subLevelFieldColumn.randomValues
                        maxNumberOfItems: 6
                        maxWidth: subLevelEditor.maxWidth
                    }
                    FieldEdit { name: "shuffle"; visible: !subLevelFieldColumn.randomValues }
                }
            }
        }
    }

    function validateDataset() {
        var isValid = true;
        var globalError = "";
        var textError = "";
        var currentDataset = editor.mainModel.get(0)
        //check if dataset is not empty
        if(!currentDataset) {
            globalError = ("<ul><li>") + qsTr('Dataset is empty.') + ("</li></ul>")
            instructionPanel.setInstructionText(false, globalError);
            instructionPanel.open();
            return false;
        }
        for(var datasetId = 0; datasetId < editor.mainModel.count; ++datasetId) {
            currentDataset = editor.mainModel.get(datasetId);
            var datasetQuestions = currentDataset.values;
            if(datasetQuestions.count < 1) {
                isValid = false;
                textError = textError + ("<li>") + qsTr('Level %1 must not be empty.').arg(datasetId+1) + ("</li>");
            } else {
                for(var i = 0; i < datasetQuestions.count; i++) {
                    var sublevel = datasetQuestions.get(i);
                    if(!sublevel.randomValues) {
                        var subLevelValid = true;
                        var operands = JSON.parse(sublevel.numberValue);
                        if(operands.length < 4 || operands.length > 6) {
                            subLevelValid = false;
                        } else {
                            // Check that operands contains only integer numbers between 1 and 9
                            for(var numberId = 0; numberId < operands.length; numberId++) {
                                var operand = operands[numberId];
                                var operandNumber = parseFloat(operand);
                                if(isNaN(operand) || !Number.isInteger(operandNumber) ||
                                    operandNumber < 1 || operandNumber > 9) {
                                    subLevelValid = false
                                    break;
                                }
                            }

                            // Check that all operands have a matching pair, except 1 if 5 operands
                            var noMatchAllowed = operands.length === 5 ? true : false
                            while(operands.length > 0) {
                                var operand = operands.pop();
                                var operandNumber = parseFloat(operand);
                                var hasMatch = false;
                                for(var numberId = 0; numberId < operands.length; numberId++) {
                                    if(operandNumber + parseFloat(operands[numberId]) === 10) {
                                        operands.splice(numberId, 1);
                                        hasMatch = true;
                                        break;
                                    }
                                }
                                if(!hasMatch) {
                                    if(noMatchAllowed) {
                                        noMatchAllowed = false;
                                    } else {
                                        subLevelValid = false;
                                        break;
                                    }
                                }
                            }
                        }

                        if(!subLevelValid) {
                            isValid = false;
                            textError = textError + ("<li>") + qsTr('Operands of addition %2 of Level %1 are not valid.').arg(datasetId+1).arg(i+1) + ("</li>");
                        }
                    }
                }
            }
        }
        if(!isValid) {
            globalError = qsTr("The following errors need to be fixed:<ul>%1</ul>").arg(textError)
            instructionPanel.setInstructionText(false, globalError);
            instructionPanel.open();
        }
        return isValid;
    }

    Component.onCompleted:  {
        mainModel = datasetEditor.jsonToListModel(prototypeStack, JSON.parse(textActivityData));
    }
}

