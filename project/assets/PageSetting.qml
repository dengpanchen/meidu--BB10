/* Copyright (c) 2012 Research In Motion Limited.
 * 
 */

import bb.cascades 1.3
import bb.cascades.pickers 1.0
import "Common.js" as CommonJs

Page {
    property variant pgNaviPane: null

    titleBar: TitleBar {
        id: idSegmentedControl

        kind: TitleBarKind.Segmented
        options: [
            Option {
                text: "排版"
                value: idCtnLayout
            },
            Option {
                text: "阅读"
                value: idCtnRead
            },
            Option {
                text: "其它"
                value: idCtnMisc
            }
        ]

        onSelectedOptionChanged: {
        }
        selectedIndex: 0
    }

    Container {

        ScrollView {

            Container {
                leftPadding: 20.0
                rightPadding: 20.0
                topPadding: 20.0
                bottomPadding: 20.0

                Container {
                    id: idCtnLayout

                    visible: (idSegmentedControl.selectedValue == idCtnLayout)


                    Header {
                        title: "字体显示"

                        bottomMargin: 20.0
                        topMargin: 20.0
                    }
                    
                    SegmentedControl {
                        options: [
                            Option {
                                text: "大"
                                value: 0
                            },
                            Option {
                                text: "中"
                                value: 1
                            },
                            Option {
                                text: "默认"
                                value: 2
                            },
                            Option {
                                text: "小"
                                value: 3
                            }
                        ]
                        
                        onSelectedOptionChanged: {
                            _setting.recPostIndex = selectedOption.value;
                        }
                        selectedIndex: (_setting.recPostIndex > 3) ? 3 : _setting.recPostIndex // 本来是0-5，现在0-3
                    }
                    Divider {
                    opacity: 0
                    }
                    Header {
                        title: "行间距"
                        
                        bottomMargin: 20.0
                        topMargin: 20.0
                    }
                    SegmentedControl {
                        options: [
                            Option {
                                text: "大"
                                value: 0
                            },
                            Option {
                                text: "中"
                                value: 1
                            },
                            Option {
                                text: "默认"
                                value: 2
                            },
                            Option {
                                text: "小"
                                value: 3
                            }
                        ]
                        
                        onSelectedOptionChanged: {
                            _setting.recDefaultFolderId = selectedOption.value;
                        }
                        selectedIndex: _setting.recDefaultFolderId
                    }
                    Divider {
                        opacity: 0
                    }


                    Header {
                        title: "页边距"

                        bottomMargin: 20.0
                        topMargin: 20.0
                    }

                    SegmentedControl {
                        options: [
                            Option {
                                text: "左右"
                                value: 0
                                imageSource: "asset:///img/margin_left_right.png"
                            
                            },
                            Option {
                                text: "四周"
                                value: 1
                                imageSource: "asset:///img/margin_around.png"
                            },
                            Option {
                                text: "无边距"
                                value: 2
                                imageSource: "asset:///img/margin_none.png"
                            }
                        ]
                        
                        onSelectedOptionChanged: {
                            _setting.cmTimeIndex = selectedOption.value;
                        }
                        selectedIndex: _setting.cmTimeIndex
                    }
                    
                    Divider {
                        opacity: 0
                    }
                    Header {
                        title: "自定义阅读主题"

                        bottomMargin: 20.0
                        topMargin: 20.0
                    }

                    Picker {
                        id: idPickerTextColor
                        title: "文字颜色"
                        description: ""
                        expanded: false

                        function getDescriptionByValue(value) {

                            var n = dataModel.childCount([ 0 ]); // not []
                            //                            console.log("n: " + n);

                            var i;
                            for (i = 0; i < n; i ++) {
                                var type = dataModel.data([ 0, i ]);
                                //                                console.log("type.text:" + type.text);

                                if (type.background == value) {
                                    select(0, i)
                                    return type.text
                                }
                            }

                            return "ERR";
                        }
                        // A DataModel is used to populate the picker.
                        dataModel: XmlDataModel {
                            source: "model/custompickermodel.xml"
                        }

                        // Picker items are set up similarly as to how its done in a ListView.
                        pickerItemComponents: [
                            PickerItemComponent {
                                type: "pizza"

                                content: Container {
                                    layout: DockLayout {
                                    }
                                    horizontalAlignment: HorizontalAlignment.Fill

                                    leftPadding: 20.0
                                    rightPadding: 20.0
                                    bottomPadding: 25.0
                                    //verticalAlignment: VerticalAlignment.Center
                                    Container {
                                        preferredWidth: 64.0
                                        preferredHeight: 64.0
                                        background: Color.create(pickerItemData.background)
                                        verticalAlignment: VerticalAlignment.Center
                                        horizontalAlignment: HorizontalAlignment.Left
                                    }

                                    Label {
                                        multiline: true
                                        text: pickerItemData.text
                                        verticalAlignment: VerticalAlignment.Center
                                        horizontalAlignment: HorizontalAlignment.Right

                                        textStyle {
                                            base: SystemDefaults.TextStyles.BodyText
                                        }
                                    }

                                }
                            }
                        ]

                        onSelectedValueChanged: {
                            // These are the currently selected indexes.
                            var index0 = selectedIndex(0);

                            // Get the data items corresponding to the selection.
                            var type = dataModel.data([ 0, selectedIndex(0) ]);

                            // And calculate the total amount to pay for the pizza base on the new selection.
                            var color = Color.create(type.background);

                            _setting.cmPwd = type.background;

                            idPickerTextColor.description = type.text;

                            console.log("type.background : " + type.background);

                        }

                        onCreationCompleted: {
                            // set both des and selected item
                            description = getDescriptionByValue(_setting.cmPwd);
                        }

                    }

                    SegmentedControl {
                        id: idBkgndType
//                        selectedIndex:0
                        selectedIndex: _setting.recLedBlink ? 0 : 1
                        options: [
                            Option {
                                text: "自定义图片背景"
                                value: idCtnPureColor
                            },
                            Option {
                                text: "预置图片背景"
                                value: idCtnImage
                            }
                        ]

                        onSelectedIndexChanged: {
                            _setting.recLedBlink = (selectedIndex == 0);
                            _setting.recGainIndex = 2;
                        }
                    }

                    Container {
                        id: idCtnPureColor
                        visible: idCtnPureColor == idBkgndType.selectedValue
//                       
                        

                        
                        Container {
                            layout: StackLayout {
                                orientation: LayoutOrientation.RightToLeft
                            
                            }
                            verticalAlignment: VerticalAlignment.Center
                            ImageView {
                                id: idPreviewBkgnd
                                preferredWidth: 96.0
                                preferredHeight: 96.0
                                imageSource: _setting.cmShowHelp
                            
                            }
                            Button {
                                //                            imageSource: "asset:///img/image_picker.png"
                                text: "选择背景图片"
                                
                                onClicked: {
                                    picker.open();
                                }
                                appearance: ControlAppearance.Primary
                            }
                        }
                        
                        Label {
                            multiline: true
                            text: "敬告：该功能电脑菜鸟慎入，前方高能！\n\t要想取得最佳背景效果，选择的背景图片最好和手机屏幕同样分辨率。比如用pp的，最好选择一张分辨率为1440*1440的图片，可以找度娘要。需要帮助可以联系莓读热情周到的暖男客服，BBM：2BE09E53，暗号莓读。"
                        }



//                        ImageButton {
//                            horizontalAlignment: HorizontalAlignment.Fill
//                            defaultImageSource: "asset:///img/image_picker.png"
//                            pressedImageSource: "asset:///img/image_picker.png"
//                            disabledImageSource: "asset:///img/image_picker.png"
//                        }
//                        Picker {
//                            title: "背景颜色"
//                            expanded: false
//                            description: ""
//
//                            function getDescriptionByValue(value) {
//
//                                var n = dataModel.childCount([ 0 ]); // not []
//                                //                            console.log("n: " + n);
//
//                                var i;
//                                for (i = 0; i < n; i ++) {
//                                    var type = dataModel.data([ 0, i ]);
//                                    //                                console.log("type.text:" + type.text);
//
//                                    if (type.background == value) {
//                                        select(0, i)
//                                        return type.text
//                                    }
//                                }
//
//                                return "ERR";
//                            }
//
//                            // A DataModel is used to populate the picker.
//                            dataModel: XmlDataModel {
//                                source: "model/custompickermodel.xml"
//                            }
//
//                            // Picker items are set up similarly as to how its done in a ListView.
//                            pickerItemComponents: [
//                                PickerItemComponent {
//                                    type: "pizza"
//
//                                    content: Container {
//                                        layout: DockLayout {
//                                        }
//                                        horizontalAlignment: HorizontalAlignment.Fill
//                                        leftPadding: 20.0
//                                        rightPadding: 20.0
//                                        bottomPadding: 25.0
//
//                                        Container {
//                                            preferredWidth: 64.0
//                                            preferredHeight: 64.0
//                                            background: Color.create(pickerItemData.background)
//                                            verticalAlignment: VerticalAlignment.Center
//                                        }
//
//                                        Label {
//                                            multiline: true
//                                            text: pickerItemData.text
//                                            verticalAlignment: VerticalAlignment.Center
//                                            horizontalAlignment: HorizontalAlignment.Right
//
//                                            textStyle {
//                                                base: SystemDefaults.TextStyles.BodyText
//                                            }
//                                        }
//
//                                    }
//                                }
//                            ]
//
//                            onSelectedValueChanged: {
//                                // These are the currently selected indexes.
//                                var index0 = selectedIndex(0);
//
//                                // Get the data items corresponding to the selection.
//                                var type = dataModel.data([ 0, selectedIndex(0) ]);
//
//                                // And calculate the total amount to pay for the pizza base on the new selection.
//                                var color = Color.create(type.background);
//
//                                _setting.cmPwdQ = type.background;
//
//                                description = type.text;
//
//                                console.log("type.background : " + type.background);
//                                console.log("_setting.cmPwdQ : " + _setting.cmPwdQ);
//
//                            }
//
//                            onCreationCompleted: {
//                                // set both des and selected item
//                                description = getDescriptionByValue(_setting.cmPwdQ);
//                            }
//                        }
                    }

                    Container {
                        id: idCtnImage
                        visible: idCtnImage == idBkgndType.selectedValue

                        ListView {
                            id: idListView
                            dataModel: XmlDataModel {
                                source: "model/image_bkgnd_model.xml"
                            }

                            layout: GridListLayout {
                                columnCount: 4
                                horizontalCellSpacing: 2.0
                                verticalCellSpacing: 2.0

                            }

                            listItemComponents: [
                                ListItemComponent {
                                    type: "item"

                                    Container {
                                        id: itemRoot

                                        topPadding: 2.0
                                        leftPadding: 2.0
                                        bottomPadding: 2.0
                                        rightPadding: 2.0

                                        Container {
                                            horizontalAlignment: HorizontalAlignment.Center

                                            layout: DockLayout {

                                            }
                                            ImageView {
                                                imageSource: ListItemData.imagePath
                                                verticalAlignment: VerticalAlignment.Center
                                                horizontalAlignment: HorizontalAlignment.Center
                                            }

                                            ImageView {
                                                visible: itemRoot.ListItem.selected
                                                imageSource: "asset:///img/ic_round_check.png"
                                                verticalAlignment: VerticalAlignment.Center
                                                horizontalAlignment: HorizontalAlignment.Center
                                            }

                                        }

                                        //                                        Label {
                                        //                                            text: ListItemData.title
                                        //                                            horizontalAlignment: HorizontalAlignment.Center
                                        //                                            textStyle.fontSize: FontSize.Small
                                        //                                        }
                                    }
                                }
                            ]

                            onCreationCompleted: {
                                clearSelection();
                                select([ _setting.recTimeCounterFontIndex ], true);
                            }

                            onTriggered: {
                                var selectedItem = dataModel.data(indexPath);

                                _setting.recTimeCounterFontIndex = indexPath[0];
                                console.log("_setting.recTimeCounterFontIndex: " + _setting.recTimeCounterFontIndex);

                                clearSelection();
                                select(indexPath, true);
                                
                                _setting.recGainIndex = 2;
                            }
                            scrollRole: ScrollRole.None
                            preferredHeight: 400.0
                            implicitLayoutAnimationsEnabled: false

                        } // listview
                    }

                }

                Container {
                    id: idCtnRead

                    visible: (idSegmentedControl.selectedValue == idCtnRead)
                    implicitLayoutAnimationsEnabled: false

                    Header {
                        title: "背光时间"
                        bottomMargin: 10.0
                        topMargin: 20.0
                    }
                    SegmentedControl {
                        options: [
                            Option {
                                text: "5分钟"
                                value: 0
                            },
                            Option {
                                text: "10分钟"
                                value: 1
                            },
                            Option {
                                text: "跟随系统"
                                value: 2
                            },
                            Option {
                                text: "背光常亮"
                                value: 3
                            }
                        ]
                        
                        onSelectedOptionChanged: {
                            _setting.cmDateIndex = selectedOption.value;
                            
                            if (selectedOption.value == 0) {
                            
                            } else if (selectedOption.value == 1) {
                            
                            } else if (selectedOption.value == 2) {
                                Application.mainWindow.screenIdleMode = 0;
                            } else if (selectedOption.value == 3) {
                                Application.mainWindow.screenIdleMode = 1;
                            } else {
                            
                            }
                        }
                        selectedIndex: _setting.cmDateIndex
                    }
                    Divider {
                        opacity: 0
                    }

                    Header {
                        title: "翻页设置"
                        bottomMargin: 10.0
                        topMargin: 20.0
                    }

                    SegmentedControl {
                        options: [
                            Option {
                                text: "上下翻页"
                                value: true
                            },
                            Option {
                                text: "左右翻页"
                                value: false
                            }
                        ]
                        
                        onSelectedOptionChanged: {
                                _setting.recBackground = selectedOption.value;
                        }
                        selectedIndex:  _setting.recBackground ? 0 : 1
                    }

                    Divider {
                        opacity: 0
                    }

                    CustomTextToggleButton {
                        text: "使用翻页动画"
                        description: "虽然不华丽，但好歹也是动画"
                        checked: _setting.recWhenStart

                        onCheckedChanged: {
                            _setting.recWhenStart = checked;
                        }
                    }
                   

                }

                Container {
                    id: idCtnMisc

                    visible: (idSegmentedControl.selectedValue == idCtnMisc)

                    Header {
                        title: "阅读历史条数"
                        subtitle: "下次启动生效"
                    }
                    SegmentedControl {
                        options: [
                            Option {
                                text: "3条"
                                value: 0
                            },
                            Option {
                                text: "5条"
                                value: 1
                            },
                            Option {
                                text: "10条"
                                value: 2
                            }
                        ]
                        
                        onSelectedOptionChanged: {
                            _setting.recStorageIndex = selectedOption.value;
                        }
                        selectedIndex: _setting.recStorageIndex
                    }
                    Divider {
                        opacity: 0
                    }
                    Header {
                        title: "快速阅读"
                        bottomMargin: 10.0
                        topMargin: 20.0
                    }
                    
                    CustomTextToggleButton {
                        text: "自动打开上次阅读的书"
                        description: "打开电子书软件后，自动打开上次阅读的书"
                        checked: _setting.playAutoPlay
                        
                        onCheckedChanged: {
                            _setting.playAutoPlay = checked;
                            
                            console.log("_setting.playAutoPlay : ", _setting.playAutoPlay);
                        }
                    }
                    Divider {
                        opacity: 0
                    }
                    Header {
                        title: "颜色主题"
                        bottomMargin: 10.0
                        topMargin: 20.0
                    }
                    CustomTextToggleButton {
                        text: "使用明亮主题色"
                        description: "App默认使用白色主题，关闭此选项将使用黑色主题"
                        checked: _setting.cmDelConfirm

                        onCheckedChangedA: {
                            if (checked) {
                                Application.themeSupport.setVisualStyle(VisualStyle.Bright);
                            } else {
                                Application.themeSupport.setVisualStyle(VisualStyle.Dark);
                            }

                            _setting.cmDelConfirm = checked;
                        }
                    }

                }

            }

        }
    }

    onCreationCompleted: {
    }

    actions: [

        ActionItem {
            ActionBar.placement: ActionBarPlacement.Signature
            title: "恢复默认设置"
            imageSource: "asset:///img/ic_reset.png"
            onTriggered: {
                _setting.reset();

                _db.updateSettingRecord();

                pgNaviPane.pop();
            }
        }
    ]

    // Override the default back button to just pop the current
    // screen off of the stack, instead of pop and delete
    paneProperties: NavigationPaneProperties {
        backButton: ActionItem {
            onTriggered: {
                console.log("backButton onTriggered");

                _db.updateSettingRecord();

                pgNaviPane.pop();
            }
        }
    }
    
    //! [3]
    attachedObjects: [
        FilePicker {
            id: picker
            
            property string selectedFile
            
            title: qsTr ("选择背景图片")
            mode: FilePickerMode.Picker
            type: FileType.Picture
            viewMode: FilePickerViewMode.GridView
            sortBy: FilePickerSortFlag.Date
            sortOrder: FilePickerSortOrder.Descending
            
            onFileSelected: {
                idPreviewBkgnd.imageSource = "file://" + selectedFiles[0];
                _setting.cmShowHelp = idPreviewBkgnd.imageSource;
                
                _setting.recGainIndex = 2;
            }
        }
    ]
    //! [3]
}
