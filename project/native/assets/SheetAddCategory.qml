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
import qapps.library 1.0

Sheet {
    id: addSheet

    // JOSON
    property variant pgCategory: null // Obj Category
    property variant pgDataModel: null // Obj DataModel

    // 自动获得焦点,弹出键盘
    property bool readyForFocus: false
    onReadyForFocusChanged: {
        if (readyForFocus) {
            idName.requestFocus();
        }
    }

    Page {

        Container {

            CustomTitleBar {
                id: idCustomTitleBar

                text: (pgCategory == null) ? "Add Category" : "Edit Category"

                leftText: "Cancel"

                rightText: "Save"
                rightEnabled: (pgCategory != null)
                //textStyle.color: (pgCategory == null) ? Color.Darkgray : Color.White
                
                
                
                onLeftClicked: {
                    addSheet.close();
                }
                onRightClicked: {
                    if (pgCategory == null) {
                        // add a new category
                        if (! _db.checkCategoryNameExist(CommonJs.trim(idName.text))) {
                            // QString name, int color, int size, bool flag
                            var id = _db.createCategoryRecord(CommonJs.trim(idName.text), idCustomColorPicker.selectedColor, 0, 0, idFlag.checked, false/*no has new by default*/);

                            // 向dataModel插入一个Category对象
                            var category = _db.readCategoryRecord(id);
                            pgDataModel.insert(category);

                            // 如果是从idPageLibrary打开的，还要手动刷信息显示，蛋疼
                            Qt.idPageLibrary.refreshVoiceCountLabel();

                            // 关闭
                            addSheet.close();
                        } else {
                            // prompt user
                            idToastNameExists.show();
                        }
                    } else {
                        // modify a exists category
                        // QString name, int color, int size, bool flag
                        // _db no this virable. WTF!!
                        if (Qt._db.updateCategoryRecord(pgCategory.id, CommonJs.trim(idName.text), idCustomColorPicker.selectedColor, pgCategory.size, pgCategory.voiceCount, idFlag.checked, objCategory.hasNew)) {
                            // 上一步保存成功，再修改显示
                            // 因为传入的是引用，dataModel中的数据会自动根据pgCategory更新
                            // 而对应的listview也会自动更新
                            pgCategory.name = CommonJs.trim(idName.text);
                            pgCategory.color = idCustomColorPicker.selectedColor;
                            pgCategory.flag = idFlag.checked;

                            // 关闭
                            addSheet.close();
                        } else {
                            // prompt user
                            idToastSaveFail.show();
                        }

                    }
                }

                attachedObjects: [
                    SystemToast {
                        id: idToastNameExists
                        body: qsTr("Category name already exists. \nPlease use a different name.")
                        icon: "asset:///img/ic_info.png"
                    },
                    SystemToast {
                        id: idToastSaveFail
                        body: qsTr("Save category failed. Please re-open this app and try again.")
                        icon: "asset:///img/ic_info.png"
                    }
                ]
            }

            ScrollView {
                Container {
                    leftPadding: 40.0

                    rightPadding: 40.0
                    topPadding: 20.0
                    bottomPadding: 20.0

                    Container {

                        Label {
                            text: "Name:"

                        }
                        TextField {
                            id: idName
                            horizontalAlignment: HorizontalAlignment.Center

                            hintText: qsTr("input category name")
                            textFormat: TextFormat.Plain
                            text: (pgCategory == null) ? "" : pgCategory.name
                            enabled: (pgCategory == null) || (pgCategory.id > 0)
                            onTextChanging: {
                                idCustomTitleBar.rightEnabled = (text != "");
                            }
                        }
                    }

                    Divider {

                    }
                    Label {
                        text: "Color:"

                    }
                    CustomColorPicker {
                        id: idCustomColorPicker
                        selectedColor: (pgCategory == null) ? 0x00A8DF : pgCategory.color

                        onSelectedColorChanged: {
                        }
                    }

                    Divider {

                    }

                    CustomTextToggleButton {
                        id: idFlag
                        text: "Flag:"
                        description: "turn this ON to mark the folder as flagged. It can be used as mark kind of important."
                    }

                    Divider {
                    
                    }
                }
            }

        }

        onCreationCompleted: {
            console.log("onCreationCompleted pgCategory: " + pgCategory);

//            idSave.textStyle.color = (pgCategory == null) ? Color.DarkGray : Color.White;
        }
    }
}