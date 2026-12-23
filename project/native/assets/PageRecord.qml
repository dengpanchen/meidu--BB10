/* Copyright (c) 2012 Research In Motion Limited.
 * 
 */

import bb.cascades 1.2
import bb.system 1.2

import qapps.library 1.0
import "Common.js" as CommonJs

Page {
    id: idPageRecord
    property variant pgBook: null
    property int fromWhich: 0

    property variant searchWord: "" // 上次的搜索词,仅限本次运行有效

    property int encodingIndex: 0
    
    property int minuteCounter: 0

    function getPrg() {
        return pgBook == null ? "" : Math.round(1000 * pgBook.lastPosition / pgBook.length) / 10;
    }

    function saveCurProgress() {
        console.log("saveCurProgress pgBook.id" + pgBook.id);
        if (pgBook != null) {

            var book = _db.readBookRecord(pgBook.path);
            pgBook.id = book.id;

            console.log("saveCurProgress pgBook.id" + pgBook.id);
            console.log("saveCurProgress pgBook.path" + pgBook.path);
            console.log("saveCurProgress pgBook.lastPosition" + pgBook.lastPosition);
            _db.updateBookRecord(pgBook);
        }
    }

    function toggleActionbarVisible() {
        if (idPageRecord.actionBarVisibility == ChromeVisibility.Hidden)
            idPageRecord.actionBarVisibility = ChromeVisibility.Overlay;
        else
            idPageRecord.actionBarVisibility = ChromeVisibility.Hidden
    }

    titleBar: TitleBar {

        kind: TitleBarKind.FreeForm
        kindProperties: FreeFormTitleBarKindProperties {

            CustomSystemTitle {
                id: idCustomSystemTitle
                title: pgBook.name 
                progress: getPrg() + "%"
            }
        }
        visibility: idPageRecord.actionBarVisibility
    }

    Container {
        layout: DockLayout {

        }

        background: _setting.recGainIndex == 0 ? Color.create("#fffffe") : _setting.recGainIndex == 1 ? Color.create("#0") : _setting.recGainIndex == 2 ? Color.Transparent : Color.Transparent

        ImageView {
            visible: (_setting.recGainIndex == 2 ) 
            imageSource:  (_setting.recLedBlink) ? _setting.cmShowHelp: "asset:///img/reading_bkgnd_" + _setting.recTimeCounterFontIndex + ".jpg"
            verticalAlignment: VerticalAlignment.Fill
            horizontalAlignment: HorizontalAlignment.Fill
        }

        Container {
            // 页边距选项：0-左右 1-四周  2-无
            topPadding: Qt._setting.cmTimeIndex==0 ? 0.0 : Qt._setting.cmTimeIndex==1 ? 50 : 0
            bottomPadding: Qt._setting.cmTimeIndex==0 ? 0.0 : Qt._setting.cmTimeIndex==1 ? 50 : 0
            leftPadding: Qt._setting.cmTimeIndex==0 ? 50.0 : Qt._setting.cmTimeIndex==1 ? 50 : 10
            rightPadding: Qt._setting.cmTimeIndex==0 ? 30.0 : Qt._setting.cmTimeIndex==1 ? 30 : 0

            PullToRefreshListView {
                id: idLst
                horizontalAlignment: HorizontalAlignment.Fill

                dataModel: _feeder.dataModelText

                listItemComponents: [

                    ListItemComponent {
                        type: "item"

                        TextListItem {
                            id: idTextListItem

                            //                            contextActions: [
                            //                                // Add a set of four actions to the context menu for
                            //                                // a list item
                            //                                ActionSet {
                            //                                    title: Qt.idPageRecord.pgBook.name
                            //
                            //                                    ActionItem {
                            //                                        title: "复制本段"
                            //                                        onTriggered: {
                            //                                            var view = idTextListItem.ListItem.view;
                            //                                            var dataModel = view.dataModel;
                            //                                            var selectedItem = dataModel.data(view.selected());
                            //
                            //                                            Qt._app.copyText(Qt._app.encodeQString(selectedItem.name));
                            //                                            idToastCopyed.show();
                            //                                        }
                            //                                        imageSource: "asset:///img/ic_copy.png"
                            //
                            //                                        attachedObjects: [
                            //                                            SystemToast {
                            //                                                id: idToastCopyed
                            //                                                body: qsTr("所选段落已经复制到剪贴板")
                            //                                                icon: "asset:///img/ic_info.png"
                            //                                            }
                            //                                        ]
                            //                                    }
                            //                                }
                            //                            ]
                        }

                    }

                ]

                gestureHandlers: TapHandler {
                    onTapped: {
                        // 只要点击，就reset理背景灯定时器
                        minuteCounter = 0;
                        __timerLight.stop();
                        __timerLight.start();

                        var capturePath = "file:data/screenshot.jpg";

                        if (idPageRecord.actionBarVisibility == ChromeVisibility.Overlay) {
                            // 未全屏，切换到全屏
                            toggleActionbarVisible();
                        } else {
                            if (_setting.recBackground) {
                                // 上下翻页模式：
                                // 上1/3：前翻页
                                // 中间1/3: 点击切换工具栏显示/隐藏
                                // 下1/3：后翻页
                                if (event.y < Qt.screenHeight * 1 / 3) {
                                    idLst.scroll(- (Qt.screenHeight - 15), _setting.recWhenStart ? ScrollAnimation.Smooth : ScrollAnimation.None);
                                } else if (event.y > Qt.screenHeight * 2 / 3) {
                                    idLst.scroll(Qt.screenHeight - 15, _setting.recWhenStart ? ScrollAnimation.Smooth : ScrollAnimation.None);
                                } else {
                                    toggleActionbarVisible();
                                }

                            } else {
                                // 左右翻页模式
                                // 上半部：点击切换工具栏显示/隐藏
                                // 下半部：左侧往前翻页，右侧往后翻页
                                if (event.y < Qt.screenHeight / 2) {
                                    toggleActionbarVisible();
                                } else if (event.x > Qt.screenWidth / 2) {
                                    // 下一页
                                    if (_setting.recWhenStart) {
                                        // Take a screen shot by calling the captureScreen function of the AppShot object.

                                        var filePath = appShot.captureWindow(capturePath, Application.mainWindow.handle);
                                        idImgFlip.imageSource = "";
                                        idImgFlip.imageSource = capturePath;

//                                        idImgFlip.visible = true;

                                        // page next
                                        idLst.scroll(Qt.screenHeight - 15, ScrollAnimation.None);

                                        // animation

                                        idHideAniNext.play();
                                    } else
                                        idLst.scroll(Qt.screenHeight - 15, ScrollAnimation.None);

                                } else {
                                    // 上一页
                                    if (_setting.recWhenStart) {
                                        _app.deleteFile(capturePath);
                                        // Take a screen shot by calling the captureScreen function of the AppShot object.
                                        var filePath = appShot.captureWindow(capturePath, Application.mainWindow.handle);
                                        idImgFlip.imageSource = "";
                                        idImgFlip.imageSource = capturePath;

                                        idImgFlip.visible = true;

                                        //
                                        idLst.scroll(- (Qt.screenHeight - 15), ScrollAnimation.None);

                                        // animation

                                        idHideAniPrev.play();
                                    } else
                                        idLst.scroll(- (Qt.screenHeight - 15), ScrollAnimation.None);

                                }
                            }
                        }

                    }
                }

                // When an item is selected
                onTriggered: {
                    // readonly view selected note
                    console.log("indexPath:" + indexPath);
                    console.log("dataModel:" + dataModel);
                    console.log("selected:" + selected());

                }

                onRefreshTriggered: {
                    _feeder.loadPrev();
                }
                attachedObjects: [
                    // This handler is tracking the scroll state of the ListView.
                    ListScrollStateHandler {
                        id: idScrollStateHandler

                        onFirstVisibleItemChanged: {
                            // 只要点击，就reset理背景灯定时器
                            minuteCounter = 0;
                            __timerLight.stop();
                            __timerLight.start();
                            
                            
                            var _indexPath = firstVisibleItem;
                            var _listItemData = idLst.dataModel.data(_indexPath);

                            if (_listItemData != null) {
                                console.log("ListScrollStateHandler pgBook: " +  pgBook);
                                pgBook.lastPosition = _listItemData.id; // 会导致标题栏显示百分比改变

                                var listSize = idLst.dataModel.childCount([]);

                                if ((listSize - _indexPath[0] < 50) && (listSize > 0) && (_indexPath[0] > 0)) {
                                    _feeder.loadNext();
                                }
                            }

                        }
                    }
                ]
                verticalAlignment: VerticalAlignment.Fill
                scrollIndicatorMode: ScrollIndicatorMode.None
                leftMargin: 10.0
                rightMargin: 10.0
                scrollRole: ScrollRole.Main
                focusPolicy: FocusPolicy.Default
            } // listview

        }
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Center
            //            visible: idPageRecord.actionBarVisibility == ChromeVisibility.Overlay
            visible: false
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight

            }
            leftPadding: 10.0
            rightPadding: 10.0

            background: Color.create("#c0000000")
            topPadding: 30.0
            bottomPadding: 30.0
            Label {
                text: "进度"
                textStyle.fontSize: FontSize.Small
                verticalAlignment: VerticalAlignment.Center
                textStyle.color: Color.LightGray
            }

        }

        ImageView {
            id: idImgFlip
            visible: false
            verticalAlignment: VerticalAlignment.Fill
            horizontalAlignment: HorizontalAlignment.Fill


            animations: [
                TranslateTransition {
                    id: idHideAniNext
                    duration: 500

                    onEnded: {
                        idImgFlip.visible = false;
                        idRePosition.play();
                    }
                    target: idImgFlip
                    toX: -1440
                    fromX: 0
                },
                TranslateTransition {
                    id: idHideAniPrev
                    duration: 500

                    onEnded: {
                        idImgFlip.visible = false;
                        idRePosition.play();
                    }
                    target: idImgFlip
                    toX: 1440
                    fromX: 0
                    delay: 3000
                }
                ,
                TranslateTransition {
                    id: idRePosition
                    duration: 0
                    
                    onEnded: {
                        
                    }
                    target: idImgFlip
                    toX: 0
                    fromX: -1440
                }
            ]

        }
    } // dock ctn

    shortcuts: [
        SystemShortcut {
            type: SystemShortcuts.NextSection
            onTriggered: {
                idLst.scroll(Qt.screenHeight - 15, _setting.recWhenStart ? ScrollAnimation.Smooth : ScrollAnimation.None);
            }
        },
        Shortcut {
            key: " "
            onTriggered: {
                idLst.scroll(Qt.screenHeight - 15, _setting.recWhenStart ? ScrollAnimation.Smooth : ScrollAnimation.None);
            }
        },
        SystemShortcut {
            type: SystemShortcuts.PreviousSection
            onTriggered: {
                idLst.scroll(- (Qt.screenHeight - 15), _setting.recWhenStart ? ScrollAnimation.Smooth : ScrollAnimation.None);
            }
        },
        Shortcut {
            key: "I"
            onTriggered: {
                // 减小字号
                if (_setting.recPostIndex < 5) {
                    _setting.recPostIndex ++;
                    _db.updateSettingRecord();
                }
            }
        },
        Shortcut {
            key: "O"
            onTriggered: {
                // 增大字号
                if (_setting.recPostIndex > 0) {
                    _setting.recPostIndex --;
                    _db.updateSettingRecord();
                }
            }
        }
    ]

    onCreationCompleted: {
        Qt.idPageRecord = idPageRecord;
        Qt.idLst = idLst;
        Qt.idPageRecord__timerLight = __timerLight;

        // 加载电子书
        _feeder.openBook(pgBook);
        _feeder.loadNext();

        // 默认开启背光常亮，会由定时器关闭-视用户设置
        Application.mainWindow.screenIdleMode = 1;
        __timerLight.start();
    }
    
    

    actions: [
        ActionItem {
            title: "屏幕方向"
            // Merrick Zhang ( anphorea@gmail.com )
            attachedObjects: [
                SystemListDialog {
                    function init() {
                        // setup the list
                        lockscreendialog.clearList();
                        lockscreendialog.appendItem(("锁定横屏"));
                        lockscreendialog.appendItem(("锁定竖屏"));
                        lockscreendialog.appendItem(("跟随系统"));
                        show();
                    }
                    id: lockscreendialog
                    includeRememberMe: false
                    rememberMeChecked: false
                    customButton.enabled: false
                    confirmButton.enabled: true
                    cancelButton.enabled: true
                    returnKeyAction: SystemUiReturnKeyAction.Done
                    title: qsTr("旋转锁定")
                    body: qsTr("你可以在此设置屏幕方向，该选项在应用程序下次启动时自动失效。")
                    onFinished: {
                        console.log(value)
                        console.log(selectedIndices)
                        if (value == SystemUiResult.ConfirmButtonSelection) {
                            switch (selectedIndices[0]) {
                                case 0:
                                    OrientationSupport.supportedDisplayOrientation = SupportedDisplayOrientation.DisplayLandscape
                                    break;
                                case 1:
                                    OrientationSupport.supportedDisplayOrientation = SupportedDisplayOrientation.DisplayPortrait
                                    break;
                                case 2:
                                    OrientationSupport.supportedDisplayOrientation = SupportedDisplayOrientation.All
                                    break;
                            }
                        }
                    }
                }
            ]
            ActionBar.placement: ActionBarPlacement.OnBar
            onTriggered: {
                lockscreendialog.init()
            }
            imageSource: "asset:///img/rotate.png"
        },
        ActionItem {
            enabled: (pgBook != null)
            title: _setting.recGainIndex == 0 ? "白天主题" : _setting.recGainIndex == 1 ? "夜间主题" : _setting.recGainIndex == 2 ? "自定义主题" : ""
            ActionBar.placement: ActionBarPlacement.Signature

            onTriggered: {
                if (_setting.recGainIndex >= 2) {
                    _setting.recGainIndex = 0;
                } else {
                    _setting.recGainIndex ++;
                }
                _db.updateSettingRecord();
            }
            imageSource: _setting.recGainIndex == 0 ? "asset:///img/ic_sun.png" : _setting.recGainIndex == 1 ? "asset:///img/ic_night.png" : _setting.recGainIndex == 2 ? "asset:///img/ic_user_color.png" : ""
        },
        ActionItem {
            title: "专治各种乱码"
            enabled: (pgBook != null) && (pgBook.encode != "EPUB")
            ActionBar.placement: ActionBarPlacement.InOverflow

            onTriggered: {

                var component = Qt.createComponent("PageEncode.qml");
                var _pageEncode = component.createObject(null, {
                        "pgBook": pgBook
                    });

                Qt.navigationPane_1.push(_pageEncode);
            }
            imageSource: "asset:///img/aic_encoding.png"
        },
        InvokeActionItem {
            ActionBar.placement: ActionBarPlacement.InOverflow
            query {
                //invokeTargetId: "sys.bbm.sharehandler"
                invokeActionId: "bb.action.SHARE"
                uri: "file://" + pgBook.path
            }
        },
        InvokeActionItem {
            title: "屏幕亮度"
            ActionBar.placement: ActionBarPlacement.InOverflow

            query {
                invokeTargetId: "sys.settings.target"
                invokeActionId: "bb.action.OPEN"
                mimeType: "settings/view"
                uri: "settings://display"

            }
            imageSource: "asset:///img/ic_sun.png"
        },
        //        ActionItem {
        //            title: "屏幕亮度"
        //            ActionBar.placement: ActionBarPlacement.InOverflow
        //
        //            onTriggered: { invokeSettings.trigger("bb.action.OPEN") }
        //
        //            attachedObjects: [
        //                Invocation {
        //                    id: invokeSettings
        //                    // query.invokeActionId: "bb.action.OPEN"
        //                    query.uri: "settings://display"
        //                    query.invokeTargetId: "sys.settings.target"
        //                }
        //            ]
        //            imageSource: "asset:///img/ic_sun.png"
        //        }
        //        ,
        ActionItem {
            title: "书籍详情"
            enabled: (pgBook != null)
            ActionBar.placement: ActionBarPlacement.InOverflow
            imageSource: "asset:///img/ic_entry.png"

            onTriggered: {

                var component = Qt.createComponent("PageProperty.qml");
                var _pageProperty = component.createObject(null, {
                        "pgBook": pgBook
                    });

                Qt.navigationPane_1.push(_pageProperty);
            }
        },
        ActionItem {

            title: Qt.en ? "----" : "提取章节"
            enabled: (pgBook != null) && ! Qt.en
            ActionBar.placement: ActionBarPlacement.InOverflow

            onTriggered: {

                var component = Qt.createComponent("PageChapter.qml");
                var _pageEncode = component.createObject(null, {
                        "pgBook": pgBook
                    });

                Qt.navigationPane_1.push(_pageEncode);
            }
            imageSource: "asset:///img/ic_properties.png"
        },
        ActionItem {
            title: "搜索"
            enabled: (pgBook != null)
            ActionBar.placement: ActionBarPlacement.InOverflow
            imageSource: "asset:///img/ic_search.png"

            onTriggered: {
                // 弹出对话框，用户输入搜索词
                idDlgSearch.show();
            }

            shortcuts: [
                SystemShortcut {
                    type: SystemShortcuts.Search
                    onTriggered: {
                        idDlgSearch.show();
                    }
                }
            ]

            attachedObjects: [
                SystemPrompt {
                    id: idDlgSearch
                    title: qsTr("搜索")
                    inputField.emptyText: "要搜点什么？"
                    inputField.defaultText: idPageRecord.searchWord

                    modality: SystemUiModality.Application
                    confirmButton.label: qsTr("搜索")
                    confirmButton.enabled: (inputFieldTextEntry() != "")
                    cancelButton.label: qsTr("取消")
                    onFinished: {
                        if (result == SystemUiResult.ConfirmButtonSelection) {
                            idPageRecord.searchWord = CommonJs.trim(inputFieldTextEntry());
                            console.log(idPageRecord.searchWord);

                            if (idPageRecord.searchWord == "的" || idPageRecord.searchWord == "，" || idPageRecord.searchWord == "。") {
                                idToastSxnk.show();
                            } else {
                                var component = Qt.createComponent("PageSearch.qml");
                                var _pageProperty = component.createObject(null, {
                                        "pgSearchWord": idPageRecord.searchWord,
                                        "pgBook": idPageRecord.pgBook
                                    });

                                Qt.navigationPane_1.push(_pageProperty);
                            }
                        }
                    }

                    returnKeyAction: SystemUiReturnKeyAction.Search
                },
                SystemToast {
                    id: idToastSxnk
                    body: qsTr("这种高频词你也要搜？你这是丧心病狂啊！")
                    icon: "asset:///img/ic_info.png"
                }
            ]
        },
        
        ActionItem {
            title: "跳转到"
            enabled: (pgBook != null)
            ActionBar.placement: ActionBarPlacement.OnBar
            imageSource: "asset:///img/ic_browser.png"

            onTriggered: {
                // 弹出对话框，用户输入搜索词
                idDlgJump.show();
            }

            shortcuts: [
                Shortcut {
                    key: "G"
                    onTriggered: {
                        idDlgJump.show();
                    }
                }
            ]

            attachedObjects: [
                SystemPrompt {
                    id: idDlgJump
                    title: qsTr("跳转到")
                    inputField.emptyText: "输入百分比数值，如：50"
                    inputField.defaultText: getPrg()
                    inputField.inputMode: SystemUiInputMode.NumbersAndPunctuation

                    modality: SystemUiModality.Application
                    confirmButton.label: qsTr("跳转")
                    confirmButton.enabled: (inputFieldTextEntry() != "")
                    cancelButton.label: qsTr("取消")
                    onFinished: {
                        var val = inputFieldTextEntry();

                        var calPos = Math.round(parseFloat(val) * (pgBook.length - 1) / 100);
                        calPos = calPos >= 0 ? calPos : 0;

                        console.log("idDlgJump calPos :" + calPos);

                        pgBook.lastPosition = calPos

                        // 跳转
                        _feeder.clear();
                        _feeder.jumpTo(pgBook.lastPosition);
                        _feeder.loadNext();
                    }
                    returnKeyAction: SystemUiReturnKeyAction.Go
                }
            ]
        }
    ]
    actionBarVisibility: ChromeVisibility.Overlay
    actionBarAutoHideBehavior: ActionBarAutoHideBehavior.Disabled

    attachedObjects: [
        Screenshot {
            // This is the Object that takes a screen shot of the application.
            id: appShot
        }
        ,
        QTimer {
            id: __timerLight
            interval: 10000 // 10秒一次
            onTimeout: {
                if(_setting.cmDateIndex == 2){
                    return;
                }
                
                if(_setting.cmDateIndex == 3){
                    // 常亮
                    return;
                }
                
                // 只剩下0 1 两种可能
                var userTimeOut = _setting.cmDateIndex == 0 ? 1*6:10*6; 
                 
                minuteCounter++;
                
                console.log("minuteCounter: " + minuteCounter + ", " + "userTimeOut: " + userTimeOut);
                if(minuteCounter > userTimeOut ){
                    // 超时,关闭常亮，过一会系统会让他熄灭的。
                    Application.mainWindow.screenIdleMode =  0;
                    
                    minuteCounter = 0;
                    __timerLight.stop();

                }
                else{
                    // 没到时间，始终常亮
                    Application.mainWindow.screenIdleMode = 1;
                }

            }
        }
    ]
}
