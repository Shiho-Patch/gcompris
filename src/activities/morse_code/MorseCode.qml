/* GCompris - MorseCode.qml
 *
 * SPDX-FileCopyrightText: 2016 SOURADEEP BARUA <sourad97@gmail.com>
 *
 * Authors:
 *   SOURADEEP BARUA <sourad97@gmail.com>
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.12
import "../../core"
import GCompris 1.0
import "dataset.js" as Dataset

ActivityBase {
    id: activity
    property string resourcesUrl: "qrc:/gcompris/src/activities/morse_code/resource/"
    onStart: focus = true
    onStop: {}

    // When opening a dialog, it steals the focus and re set it to the activity.
    // We need to set it back to the textinput item in order to have key events.
    signal resetFocus
    onFocusChanged: {
       if(focus)
            resetFocus();
    }

    pageComponent: Image {
        id: background
        source: resourcesUrl + "background.svg"
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: Math.max(parent.width, parent.height)

        signal start
        signal stop
        signal resetFocus

        Component.onCompleted: {
            activity.start.connect(start)
            activity.stop.connect(stop)
        }

        onResetFocus: {
            if (!ApplicationInfo.isMobile)
                textInput.forceActiveFocus();
        }

        property int layoutMargins: 10 * ApplicationInfo.ratio

        // Add here the QML items you need to access in javascript
        QtObject {
            id: items
            property Item main: activity.main
            property alias background: background
            property alias bar: bar
            property alias bonus: bonus
            property alias score: score
            property alias textInput: textInput
            property var dataset: Dataset.get()
            property bool toAlpha: dataset[currentLevel].toAlpha
            property bool audioMode: dataset[currentLevel].audioMode ? dataset[currentLevel].audioMode : false
            property string questionText: dataset[currentLevel].question
            property string questionValue
            property string instruction: dataset[currentLevel].instruction
            property int currentLevel: 0
            property int numberOfLevel: dataset.length
            readonly property string middleDot: '\u00B7'

            onToAlphaChanged: {
                textInput.text = ''
                morseConverter.alpha = 0
                if(toAlpha)
                    keyboard.populateAlpha()
                else
                    keyboard.populateMorse()
            }

            function start() {
                if (!ApplicationInfo.isMobile)
                    textInput.forceActiveFocus();
                items.currentLevel = 0
                initLevel()
            }

            function initLevel() {
                // Reset the values on the text fields
                toAlphaChanged();
                score.currentSubLevel = 1
                score.numberOfSubLevels = dataset[currentLevel].values[1].length
                initSubLevel()
            }

            function initSubLevel() {
                if(dataset[currentLevel].values[0] == '_random_') {
                    var randomIndex = Math.floor(Math.random() * dataset[currentLevel].values[1].length)
                    questionValue = dataset[currentLevel].values[1][randomIndex]
                    questionValue = questionValue.replace(/\./g, items.middleDot);
                    dataset[currentLevel].values[1].splice(randomIndex,1)
                } else {
                    questionValue = dataset[currentLevel].values[1][score.currentSubLevel - 1]
                    questionValue = questionValue.replace(/\./g, items.middleDot);
                }
                // Play the audio at start of the sublevel
                if(items.audioMode) {
                    repeatItem.clicked();
                }
            }

            function nextLevel() {
                if(numberOfLevel - 1 == currentLevel) {
                    currentLevel = 0
                } else {
                    currentLevel++
                }

                initLevel();
            }

            function previousLevel() {
                if(currentLevel == 0) {
                    currentLevel = numberOfLevel - 1
                } else {
                    currentLevel--
                }

                initLevel();
            }

            function nextSubLevel() {
                textInput.text = ''
                if(++score.currentSubLevel > score.numberOfSubLevels) {
                    nextLevel();
                }
                else {
                    initSubLevel();
                }
            }

            property bool isChecking: false
            function check() {
                if(isChecking) {
                    return
                }
                isChecking = true
                if(feedback.value === items.questionValue) {
                    bonus.good('tux');
                } else {
                    bonus.bad('tux', bonus.checkAnswer);
                }
            }
        }

        onStart: {
            firstScreen.visible = true
            items.start()
        }
        onStop: {}

        Keys.enabled: !firstScreen.visible && !morseMap.visible && !bonus.isPlaying
        Keys.onPressed: {
            if ((event.key === Qt.Key_Enter) || (event.key === Qt.Key_Return)) {
                items.check()
            }
        }

        QtObject {
            id: morseConverter
            property string alpha
            property string morse
            property string last
            property var table : {
             "A" : ".-", "B" : "-...", "C" : "-.-.", "D" : "-..",  "E" : ".", "F" : "..-.", "G" : "--.",
             "H" : "....", "I" : "..", "J" : ".---", "K" : "-.-",  "L" : ".-..","M" : "--","N" : "-.",
             "O" : "---", "P" : ".--.", "Q" : "--.-", "R" : ".-.",  "S" : "...","T" : "-", "U" : "..-",
             "V" : "...-", "W" : ".--",  "X" : "-..-",  "Y" : "-.--","Z" : "--..","1" : ".----","2" : "..---",
             "3" : "...--",  "4" : "....-", "5" : ".....", "6" : "-....",  "7" : "--...",  "8" : "---..",
             "9" : "----." , "0" : "-----"
            };
            function morse2alpha(str) {
                var letter = ""
                var input = []
                input = str.split(' ')
                if(input[0] === "") return ''

                for(var key in table)
                {
                    if(table[key] === input[0])
                        letter = key
                }

                if(!letter) return ''
                return letter
            }

            function alpha2morse(str) {
                if(str === "0" && last !== "9") return ''

                var code = "";

                if(table[str])
                    code = table[str];
                else
                    code = "";

                morseConverter.last = str
                return code
            }
            onAlphaChanged: morse = alpha2morse(alpha)
            onMorseChanged: alpha = morse2alpha(morse)

        }
        Rectangle {
            id: questionArea
            anchors.top: background.top
            anchors.left: background.left
            anchors.right: background.right
            anchors.margins: background.layoutMargins
            color: "#f2f2f2"
            radius: background.layoutMargins
            height: questionLabel.height + 20 * ApplicationInfo.ratio
            Rectangle {
                anchors.centerIn: parent
                width: parent.width - background.layoutMargins
                height: parent.height - background.layoutMargins
                color: "#f2f2f2"
                radius: parent.radius
                border.width: 3 * ApplicationInfo.ratio
                border.color: "#9fb8e3"
                GCText {
                    id: questionLabel
                    anchors.centerIn: parent
                    wrapMode: TextEdit.WordWrap
                    text: items.questionValue ? items.questionText.arg(items.questionValue) : ''
                    color: "#373737"
                    width: parent.width * 0.9
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }

        Rectangle {
            id: inputArea
            anchors.top: questionArea.bottom
            anchors.left: background.left
            anchors.margins: background.layoutMargins
            color: "#f2f2f2"
            radius: background.layoutMargins
            width: questionArea.width * 0.5 - background.layoutMargins * 0.5
            height: textInput.height
            TextInput {
                id: textInput
                x: parent.width / 2
                width: parent.width
                color: "#373737"
                enabled: !firstScreen.visible && !morseMap.visible && !bonus.isPlaying
                text: ''
                maximumLength: items.toAlpha ? 1 : 5
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                anchors.horizontalCenter: parent.horizontalCenter
                font.pointSize: questionLabel.pointSize
                font.weight: Font.DemiBold
                font.family: GCSingletonFontLoader.fontLoader.name
                font.capitalization: ApplicationSettings.fontCapitalization
                font.letterSpacing: ApplicationSettings.fontLetterSpacing
                cursorVisible: true
                wrapMode: TextInput.Wrap
                // TODO Use RegularExpressionValidator when supporting Qt5.14 minimum
                // TOOD In first level, after inputting a dot, we can input any letter...
                validator: RegExpValidator { regExp: items.toAlpha ?
                                                       /^[a-zA-Z0-9]+$/ :
                                                       /^[-.]+$/
                                           }
                onTextChanged: {
                    print("items.toalpha", items.toAlpha, text)
                    if(text) {
                        text = text.replace(/\./g, items.middleDot);
                        text = text.toUpperCase();
                        if(items.toAlpha) {
                            morseConverter.alpha = text.replace(/\W/g , '');
                        }
                        else {
                            morseConverter.morse = text.replace(/\u00B7/g, '.');
                        }
                    }
                    else {
                        morseConverter.morse = "";
                        morseConverter.alpha = "";
                    }
                }

                function appendText(car) {
                    if(car === keyboard.backspace) {
                        if(text && cursorPosition > 0) {
                            var oldPos = cursorPosition
                            text = text.substring(0, cursorPosition - 1) + text.substring(cursorPosition)
                            cursorPosition = oldPos - 1
                        }
                        return
                    }
                    var oldPos = cursorPosition
                    text = text.substring(0, cursorPosition) + car + text.substring(cursorPosition)
                    cursorPosition = oldPos + 1
                }
            }
        }

        Rectangle {
            id: feedbackArea
            anchors.top: questionArea.bottom
            anchors.margins: background.layoutMargins
            anchors.right: background.right
            width: inputArea.width
            height: inputArea.height
            color: "#f2f2f2"
            radius: background.layoutMargins

            GCText {
                id: feedback
                anchors.horizontalCenter: parent.horizontalCenter
                text: items.toAlpha ?
                qsTr("Morse value: %1").arg(value) :
                qsTr('Alphabet/Numeric value: %1').arg(value)
                color: "#373737"
                property string value: firstScreen.visible ? '' : items.toAlpha ?
                                           morseConverter.morse.replace(/\./g, items.middleDot).trim() :
                                           morseConverter.alpha ? morseConverter.alpha.replace(/\./g, items.middleDot) : ''
                verticalAlignment: Text.AlignVCenter
                width: parent.width * 0.9
                height: parent.height * 0.9
                fontSizeMode: Text.Fit
                minimumPointSize: 10
                fontSize: mediumSize
            }
        }

        Rectangle {
            id: instructionArea
            visible: items.instruction != ''
            anchors.top: feedbackArea.bottom
            anchors.bottom: okButton.top
            anchors.left: background.left
            anchors.right: background.right
            anchors.margins: background.layoutMargins
            color: "#9fb8e3"
            Rectangle {
                width: parent.width - background.layoutMargins
                height: parent.height - background.layoutMargins
                anchors.centerIn: parent
                color: "#f2f2f2"
                GCText {
                    id: instruction
                    wrapMode: TextEdit.WordWrap
                    anchors.centerIn: parent
                    width: parent.width
                    height: parent.height
                    text: items.instruction
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: "#373737"
                    fontSizeMode: Text.Fit
                    minimumPointSize: 8
                    fontSize: mediumSize
                }
            }
        }

        Rectangle {
            id: morseMap
            width: parent.width * 0.8
            height: parent.height * 0.7
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: bar.top
            visible: false

            Flickable {
                id: flick
                anchors.fill: parent
                contentWidth: parent.width
                contentHeight: grid1.height * 1.1
                flickableDirection: Flickable.VerticalFlick
                clip: true

                Flow {
                    id: grid1
                    width: parent.width * 0.9
                    anchors {
                        top: parent.top
                        topMargin: 10 * ApplicationInfo.ratio
                        horizontalCenter: parent.horizontalCenter
                    }
                    spacing: 5 * ApplicationInfo.ratio

                    Repeater {
                        id: cardRepeater
                        model: [
                            "A", "B", "C", "D", "E", "F", "G", "H", "I", "J",
                            "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T",
                            "U", "V", "W", "X", "Y", "Z", "1", "2", "3", "4",
                            "5", "6", "7", "8", "9", "0"
                        ]

                        Column {
                            Rectangle {
                                id: rect1
                                width:  100
                                height: ins.height
                                border.width: 3
                                border.color: "black"
                                color: "white"

                                GCText {
                                    id: ins
                                    text: morseConverter.table[modelData].replace(/\./g, items.middleDot)
                                    style: Text.Outline
                                    styleColor: "white"
                                    color: "black"
                                    fontSize: 10
                                    anchors.centerIn: parent
                                }
                            }
                            GCText {
                                id: text1
                                text: modelData
                                font.weight: Font.DemiBold
                                style: Text.Outline
                                styleColor: "black"
                                color: "black"
                                fontSize: Math.max(Math.min(parent.width * 0.2, 24), 12)
                                anchors {
                                    horizontalCenter: parent.horizontalCenter
                                }
                            }
                        }
                    }
                }
            }
        }

        Score {
            id: score
            visible: !firstScreen.visible
            anchors.right: repeatItem.left
            anchors.verticalCenter: okButton.verticalCenter
            anchors.bottom: undefined
            currentSubLevel: 0
            numberOfSubLevels: 1
        }

        DialogHelp {
            id: dialogHelp
            onClose: home()
        }

        VirtualKeyboard {
            id: keyboard
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !firstScreen.visible
            function populateAlpha() {
                layout = [ [
                              { label: "0" },
                              { label: "1" },
                              { label: "2" },
                              { label: "3" },
                              { label: "4" },
                              { label: "5" },
                              { label: "6" },
                              { label: "7" },
                              { label: "8" },
                              { label: "9" }
                           ],
                           [
                              { label: "A" },
                              { label: "B" },
                              { label: "C" },
                              { label: "D" },
                              { label: "E" },
                              { label: "F" },
                              { label: "G" },
                              { label: "H" },
                              { label: "I" },
                              { label: "J" },
                              { label: "K" },
                              { label: "L" },
                              { label: "M" }
                           ],
                           [
                              { label: "N" },
                              { label: "O" },
                              { label: "P" },
                              { label: "Q" },
                              { label: "R" },
                              { label: "S" },
                              { label: "T" },
                              { label: "U" },
                              { label: "W" },
                              { label: "X" },
                              { label: "Y" },
                              { label: "Z" },
                              { label: keyboard.backspace }

                           ]
                         ]

            }

            function populateMorse() {
                layout = [ [
                    { label: items.middleDot },
                    { label: "-" },
                    { label: keyboard.backspace }
                ] ]
            }

            onKeypress: {
                if(!morseMap.visible && !bonus.isPlaying)
                    textInput.appendText(text)
                // Set the focus back to the InputText for keyboard input
                resetFocus();
            }
            onError: console.log("VirtualKeyboard error: " + msg);
        }

        FirstScreen {
            id: firstScreen
            visible: true
        }

        Bar {
            id: bar
            anchors.bottom: keyboard.top
            content: BarEnumContent {
                value: !firstScreen.visible ? (help | home | level | hint) : (help | home)
            }
            onHelpClicked: {
                displayDialog(dialogHelp)
            }
            onPreviousLevelClicked: items.previousLevel()
            onNextLevelClicked: items.nextLevel()
            onHomeClicked: activity.home()
            onHintClicked: {
                morseMap.visible = !morseMap.visible
                keyboard.visible = !morseMap.visible & ApplicationSettings.isVirtualKeyboard
            }
            level: items.currentLevel + 1
        }
        BarButton {
            id: repeatItem
            source: "qrc:/gcompris/src/core/resource/bar_repeat.svg";
            sourceSize.height: visible ? 80 * ApplicationInfo.ratio : 1
            visible: !firstScreen.visible && items.audioMode
            anchors {
                verticalCenter: okButton.verticalCenter
                right: okButton.left
            }
            onClicked: {
                if (!activity.audioVoices.isPlaying()) {
                    for(var f = 0 ; f < items.questionValue.length; ++ f) {
                        var audioFile;
                        if(items.questionValue[f] === '-') {
                            audioFile = resourcesUrl + "dash.wav";
                        }
                        else {
                            audioFile = resourcesUrl + "dot.wav";
                        }
                        print("audio: ", audioFile);
                        activity.audioVoices.append(audioFile);
                    }
                }
            }
        }

        BarButton {
          id: okButton
          source: "qrc:/gcompris/src/core/resource/bar_ok.svg";
          visible: !firstScreen.visible
          anchors.right: background.right
          anchors.bottom: bar.top
          anchors.margins: 2 * background.layoutMargins
          height: bar.height;
          width: height
          sourceSize.height: height
          sourceSize.width: height
          onClicked: items.check()
        }

        Bonus {
            id: bonus
            Component.onCompleted: win.connect(items.nextSubLevel)
            onWin: items.isChecking = false
            onLoose: items.isChecking = false
        }
    }
}
