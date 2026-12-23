/* Copyright (c) 2012, 2013  BlackBerry Limited.
 * 
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 * 
 * http://www.apache.org/licenses/LICENSE-2.0
 * 
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import bb.cascades 1.0
import bb.system 1.0

import qapps.library 1.0
 
import "Common.js" as CommonJs

Sheet {
    id: addSheet

    property variant  pgVoice: null
    
    property bool readyForFocus: false
    onReadyForFocusChanged: {
        if (readyForFocus) {
            idAddresser.requestFocus();
        }
    }

    Page {

        Container {
            
            CustomTitleBar {
                text: "Voice Summary"
                leftText: "Cancel"
                
                rightText: "Save"
                
                onLeftClicked: {
                    addSheet.close();
                }
                
                onRightClicked: {
                    //更新数据库
                    if( _db.updateVoiceRecordDetail(pgVoice.id, idAddresser.text, idSubject.text, idPlace.text, idExtraInfo.text) ){
                        pgVoice.addresser = idAddresser.text;
                        pgVoice.subject = idSubject.text;
                        pgVoice.place = idPlace.text;
                        pgVoice.extraInfo = idExtraInfo.text;
                        
                        // 关闭
                        addSheet.close();
                    }
                    else{
                        idToastSaveFail.show();
                    }
                }
                
                
                attachedObjects: [ 
                    SystemToast {
                        id: idToastSaveFail
                        body: qsTr("Save summary failed. Please re-open this app and try again.")
                        icon: "asset:///img/ic_info.png"
                    }
                ]
            }


            
            ScrollView {
                Container {
                    leftPadding: 20.0

                    rightPadding: 20.0
                    topPadding: 20.0
                    bottomPadding: 20.0

                    Container {
                        //                        ImageView {
                        //                            imageSource: "asset:///img/ic_contact.png"
                        //                        }
                        Label {
                            text: "Addresser:"

                        }

                    }

                    TextField {
                        id: idAddresser
                        horizontalAlignment: HorizontalAlignment.Center

                        hintText: qsTr("e.g. Doctor Otto")
                        text: pgVoice.addresser
                        input.submitKeyFocusBehavior: SubmitKeyFocusBehavior.Next
                    }

                    Label {
                        text: "Subject:"

                    }
                    TextArea {
                        id: idSubject
                        horizontalAlignment: HorizontalAlignment.Center

                        hintText: qsTr("how to create the Sun")
                        text: pgVoice.subject
                    }

                    Label {
                        text: "Location:"

                    }
                    TextArea {
                        id: idPlace
                        horizontalAlignment: HorizontalAlignment.Center

                        hintText: qsTr("his institute")
                        text: pgVoice.place
                    }

                    Label {
                        text: "Extra infomation:"

                    }
                    TextArea {
                        id: idExtraInfo
                        horizontalAlignment: HorizontalAlignment.Center

                        hintText: qsTr("The project is sponsored by OSCORP")
                        text: pgVoice.extraInfo
                    }
                }

            }
        }

        //! [0]
    }

    onCreationCompleted: {
    }
}