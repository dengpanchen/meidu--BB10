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

Page {
    id: idVoicePage

    property variant pgCategory : null

    

    attachedObjects: [
        ComponentDefinition {
            id: idPagePlayer
            source: "PagePlayer.qml"
        },
        Voice {
            id: __voice
        }
    ]

    Container {
        CustomSystemTitle {
            
        }
        CustomTitleBar {
            text: pgCategory.name
            
            leftText: "Folders"
            
            onLeftClicked: {
                navigationPane_1.pop(idVoicePage); 
            }
            
            rightText: (_setting.showTip) ? "Import" : ""
            rightImageSource: "asset:///img/aic_import_voice.png"
            rightImagePreferredHeight: 64
            rightImagePreferredWidth: 64
            
            onRightClicked: {
                
            }
        }
        
        Container {
            topPadding: 20.0
            bottomPadding: 20.0
            
            Header {
                id: idHeaderVoiceInfo
                title: CommonJs.formatVoiceCount(Qt._db.getCategorySubitemCount(pgCategory.id)) // why auto update? FIX
                subtitle: "";//CommonJs.formatSize(pgCategory.size) + " Total";
            }
        }
        ListView {
            id: idlstVoice
            horizontalAlignment: HorizontalAlignment.Fill

            dataModel: _db.dataModelVoice

            listItemComponents: [

                ListItemComponent {
                    type: "item"

                    VoiceListItem {
                        id: idVoiceListItem
                        
                        contextActions: [
                            // Add a set of four actions to the context menu for
                            // a list item
                            ActionSet {
                                title: "FIX ME"
                                
                                DeleteActionItem {
                                    onTriggered: {
                                        // delete selected
                                        var view = idVoiceListItem.ListItem.view;
                                        var dataModel = view.dataModel;
                                        
                                        var selectedItem = dataModel.data(view.selected());

                                        // 刷新category列表的显示信息
                                        var objCategory = CommonJs.getCategoryById(Qt.idPageLibraryLst.dataModel, Qt.idVoicePage.pgCategory.id);
                                        objCategory.voiceCount--;
                                        objCategory.size -= selectedItem.size;
                                        // 更新数据库中的category表
                                        Qt._db.updateCategoryRecord(objCategory.id, objCategory.name, objCategory.color, objCategory.size, objCategory.voiceCount, objCategory.flag, objCategory.hasNew);
                                        
                                        console.log("objCategory: " + objCategory);
                                        
                                        console.log("selectedItem.id: " + selectedItem.id);
                                        console.log("selectedItem.title: " + selectedItem.title);
                                        
                                        // 先数据库删除voice及其note
                                        Qt._db.deleteVoiceRecord(selectedItem.id);
                                        Qt._db.deleteNoteRecordOfVoice(selectedItem.id);
                                        // 再更新当前列表(从dataModel中移除)
                                        dataModel.remove(selectedItem);
                                        
                                        
                                        // 因为pgVoice属性变化，所以pagevoice 的label会自动更新
                                        
                                        // 但是pagelibrary的就要手动刷了
                                        // refresh library label.UGLY FIX
                                        Qt.idPageLibrary.refreshVoiceCountLabel();
                                    }
                                }
                                ActionItem {
                                    title: "Move To"
                                    onTriggered: {
                                        // edit selected note
                                        var view = idVoiceListItem.ListItem.view;
                                        var dataModel = view.dataModel;
                                        
                                        var selectedItem = dataModel.data(view.selected());
                                        
                                    }
                                    imageSource: "asset:///img/ic_moveto.png"
                                }
                                ActionItem {
                                    title: "Flag"
                                    onTriggered: {
                                        // edit selected note
                                        var view = idVoiceListItem.ListItem.view;
                                        var dataModel = view.dataModel;
                                        
                                        var selectedItem = dataModel.data(view.selected());
                                        
                                        Qt._db.updateVoiceRecordFlag(selectedItem.id, !selectedItem.flag);
                                        // 刷新当前列表
                                        Qt._db.readVoiceRecordOfCategory(Qt.idVoicePage.pgCategory.id);
                                    }
                                    imageSource: "asset:///img/ic_flag.png"
                                }
                                ActionItem {
                                    title: "Rename"
                                    onTriggered: {
                                        // edit selected note
                                        var view = idVoiceListItem.ListItem.view;
                                        var dataModel = view.dataModel;
                                        
                                        var selectedItem = dataModel.data(view.selected());
                                        
                                        idDlgRename.voice = selectedItem;
                                        idDlgRename.show();
                                    }
                                    imageSource: "asset:///img/ic_rename.png"
                                    
                                    attachedObjects: [
                                        SystemPrompt {
                                            property variant voice:0
                                            id: idDlgRename
                                            title: qsTr("Edit Name")
                                            inputField.emptyText: "input voice name here"
                                            inputField.defaultText: voice.title;
                                            
                                            modality: SystemUiModality.Application
                                            confirmButton.label: qsTr("save")
                                            confirmButton.enabled: (inputFieldTextEntry() != "")
                                            cancelButton.label: qsTr("Cancel")
                                            cancelButton.enabled: true
                                            onFinished: {
                                                if (result == SystemUiResult.ConfirmButtonSelection) {
                                                    var newName = inputFieldTextEntry();
                                                    Qt._db.updateVoiceRecordTitle(voice.id, newName);
                                                    Qt._db.readVoiceRecordOfCategory(Qt.idVoicePage.pgCategory.id);
                                                } else if (result == SystemUiResult.CancelButtonSelection) {
                                                    console.log("cancel");
                                                }
                                            }
                                        }
                                    ]
                                }
//                                ActionItem {
//                                    title: "Export"
//                                    onTriggered: {
//                                        var view = idVoiceListItem.ListItem.view;
//                                        var dataModel = view.dataModel;
//                                        
//                                        var selectedItem = dataModel.data(view.selected());
//                                        
//                                    }
//                                    imageSource: "asset:///img/ic_export.png"
//                                }
                                ActionItem {
                                    title: "Share"
                                    onTriggered: {
                                        var view = idVoiceListItem.ListItem.view;
                                        var dataModel = view.dataModel;
                                        
                                        var selectedItem = dataModel.data(view.selected());
//                                        query.uri = "file://" + selectedItem.filePath;

                                        idShare.query.uri = "file://" + selectedItem.filePath;
                                        idShare.trigger("bb.action.SHARE");
                                    }
//                                    query {
//                                        //invokeTargetId: "sys.bbm.sharehandler"
//                                        invokeActionId: "bb.action.SHARE"
//                                        uri: "file://" + (((idVoiceListItem.ListItem.view).dataModel).data( (idVoiceListItem.ListItem.view).selected() )).filePath // "file:///accounts/1000/shared/voice/VN-20141031-205855.m4a"
//                                    }
                                    
                                    attachedObjects: [
                                        Invocation {
                                            id: idShare
                                            query {
                                                invokeActionId: "bb.action.SHARE"
                                            }
                                        }
                                    
                                    ]
                                }
                            } // end of ActionSet
                        ]
                    }

                }
            ]

            

            // When an item is selected
            onTriggered: {
                //  play audio
                console.log("indexPath:" + indexPath);
                console.log("navigationPane_1:" + navigationPane_1);
                console.log("indexPath:" + indexPath);

                var selectedItem = dataModel.data(indexPath);

                // reload datamodel of note
//                _db.readNoteRecordOfVoice(selectedItem.id);


//                __voice.id = selectedItem.id;
//                                __voice.title = selectedItem.title;
//                                __voice.filePath = selectedItem.filePath;
//                                __voice.format = selectedItem.format;
//                                __voice.categoryId = selectedItem.categoryId;
//                                __voice.duration = selectedItem.duration;
//                                __voice.size = selectedItem.size;
//                                __voice.timeStamp = selectedItem.timeStamp;
//                                __voice.flag = selectedItem.flag;
//                                __voice.noteCount = selectedItem.noteCount;
//                                __voice.tagCount = selectedItem.tagCount;
//                                __voice.picCount = selectedItem.picCount;
//                                __voice.addresser = selectedItem.addresser;
//                                __voice.subject = selectedItem.subject;
//                                __voice.place = selectedItem.place;
                
                
                var component = Qt.createComponent("PagePlayer.qml");
                var _pagePlayer = component.createObject(null, 
               {
                   "pgNaviPane" : navigationPane_1,
                   "pgDataModel" : dataModel,
                   "pgVoice": selectedItem
                } );
                navigationPane_1.push(_pagePlayer);

            }
            onCreationCompleted: {
                var sortkeys;
//                if(_setting.cmSortByIndex == 0)
//                    sortkeys = "title";
//                else if(_setting.cmSortByIndex == 1)
//                    sortkeys = "size";
//                else 
//                    sortkeys = "duration";
                
                
                var sortedAscending;
//                if(_setting.cmSortOrderIndex == 0)
//                    sortedAscending = true;
//                else
//                    sortedAscending = false;
                
                
                if(dataModel != null){
                    dataModel.sortingKeys = [sortkeys];
                    dataModel.sortedAscending = sortedAscending;
                }

            }
            leadingVisual: Container {
                leftPadding: 20.0
                rightPadding: 20.0
                topPadding: 20.0
                bottomPadding: 20.0
                DropDown {
                    title: "Sort"
//                    selectedIndex: _setting.cmSortByIndex
                    Option {
                        text: "Name"
                        value: "title"
                    }
                    Option {
                        text: "Duration"
                        value: "duration"
                    }
                    Option {
                        text: "Date"
                        value: "timeStamp"
                    }
                    
                    onSelectedValueChanged: {
                        if(idlstVoice.dataModel != null){
                            idlstVoice.dataModel.sortingKeys = [selectedValue];
                            //                        idlstVoice.dataModel.grouping = ItemGrouping.ByFirstChar;
//                            _setting.cmSortByIndex = selectedIndex;
                            _db.updateSettingRecord();
                            
                            console.log("sortingKeys:" + selectedValue);                            
                        }

                    }
                }
                DropDown {
                    title: "Order"
//                    selectedIndex: _setting.cmSortOrderIndex
                    Option {
                        text: "Ascending"
                        value: true
                    }
                    Option {
                        text: "Descending"
                        value: false
                    }
                    onSelectedValueChanged: {
                        if(idlstVoice.dataModel != null){
                            idlstVoice.dataModel.sortedAscending = selectedValue;
                            
//                            _setting.cmSortOrderIndex = selectedIndex;
                            _db.updateSettingRecord();
                            
                            console.log("sortedAscending:" + selectedValue);
                        }

                    }
                }
            }
            //! [0]
        }

    }

    onCreationCompleted: {
        console.log("voice page , pgCategory.id: " + pgCategory.id);
        Qt.idVoicePage = idVoicePage;
        
        _db.readVoiceRecordOfCategory(pgCategory.id);
    }

    actions: [

        ActionItem {
            ActionBar.placement: ActionBarPlacement.OnBar
            title: "Search"
            onTriggered: {
            }
            imageSource: "asset:///img/ic_search.png"
        },
        ActionItem {
            ActionBar.placement: ActionBarPlacement.Default
            title: "Sort"
            onTriggered: {
            }
            imageSource: "asset:///img/ic_sort.png"
        },
        ActionItem {
            ActionBar.placement: ActionBarPlacement.Default
            title: "Import Audio File"
            onTriggered: {
            }
            imageSource: "asset:///img/ic_import.png"
        }
    
    ]
    actionBarVisibility: ChromeVisibility.Hidden
}