/*
 * Copyright (c) 2011-2014 BlackBerry Limited.
 */

import bb.cascades 1.3
import "Common.js" as CommonJs

NavigationPane {
    id: navigationPane_1

    function onManualExit() {
        //  save progress
        if (Qt.idPageRecord != null) {
            Qt.idPageRecord.saveCurProgress();
        }

        // exit
        Application.quit();
    }

    PageLibrary {

    }

    onPopTransitionEnded: {

        Application.menuEnabled = true; // 允许弹出顶部菜单



        // 保存阅读进度
        if (page == Qt.idPageRecord) {
            // 自动关闭背光常亮
            Application.mainWindow.screenIdleMode = 0;
            
            Qt.idPageRecord.saveCurProgress();
            console.log("Qt.idPageRecord__timerLight: " + Qt.idPageRecord__timerLight);
            Qt.idPageRecord__timerLight.stop();

            Qt.idPageRecord = null;

            // 刷新另外两个list
            if (page.fromWhich == 0) {
                _db.loadFavor();
                _db.loadRecent(CommonJs.getRecentCount(_setting.recStorageIndex) + "");
            } else if (page.fromWhich == 1) {
//                _db.loadBook();

                _db.readDir(Qt.curDir);
                _db.loadRecent(CommonJs.getRecentCount(_setting.recStorageIndex) + "");
            } else if (page.fromWhich == 2) {
                _db.readDir(Qt.curDir);
                _db.loadFavor();
            } else {
                Qt.idPageLibrary.refreshAll();
            }

        }

        // Destroy the popped Page once the back transition has ended.
        page.destroy();
    }

    onCreationCompleted: {
        Qt.screenWidth = _app.getScreenWidth();
        Qt.screenHeight = _app.getScreenHeight();
        
        console.log("Qt.screenWidth " + Qt.screenWidth);
        console.log("Qt.screenHeight " + Qt.screenHeight);
        
        console.log("main tab onCreationCompleted");

        Qt.navigationPane_1 = navigationPane_1;

        Qt.idPageLibrary.refreshAll();

//        var component = Qt.createComponent("PageRecord.qml");
//        var _pageRecord = component.createObject(null, {
//                "pgBook": null,
//                "fromWhich": 0
//        });
//    
//    Qt.navigationPane_1.push(_pageRecord);
    
        // 自动打开上次阅读
        if(_setting.playAutoPlay){
            var selectedItem = Qt.idLstRecent.dataModel.data([ 0 ])
            if (selectedItem != null) {
                var book = _db.readBookRecord(selectedItem.path);
                // 数据库中已有记录 更新访问时间
                selectedItem.lastTime = (new Date()).valueOf()
                _db.updateBookTime(book.id, selectedItem.lastTime);
                
                var component = Qt.createComponent("PageRecord.qml");
                var _pageRecord = component.createObject(null, {
                        "pgBook": selectedItem,
                        "fromWhich": 0
                });
            
                Qt.navigationPane_1.push(_pageRecord);
            }
        }
        
        

        Application.setAutoExit(false);

        Application.manualExit.connect(onManualExit);

        if (_setting.recNoteAheadTime == 5 || _setting.recNoteAheadTime == 50) {
            //提醒评论
            idReviewActionItem.triggered();
        } else if (_setting.recNoteAheadTime == 0) {
            // 弹出帮助页面
            idHelpActionItem.triggered();
            
//            // 首开
//            var _page = idFeature.createObject();
//            navigationPane_1.push(_page);
            
            _setting.cmPwdA = Application.applicationVersion;
            _db.updateSettingRecord();
        }
        
        if(_setting.cmPwdA != Application.applicationVersion && _setting.recNoteAheadTime != 0){
            // 新版本来了
            idHelpActionItem.triggered();
            
//            // 首开
//            var _page = idFeature.createObject();
//            navigationPane_1.push(_page);
            
            // 更新数值
            _setting.cmPwdA = Application.applicationVersion;
            _db.updateSettingRecord();
        }
        else{
            // 没有新版本
        }

        _setting.recNoteAheadTime ++;
        _db.updateSettingRecord();

        // 主题切换
        if (_setting.cmDelConfirm) {
            Application.themeSupport.setVisualStyle(VisualStyle.Bright);
        } else {
            Application.themeSupport.setVisualStyle(VisualStyle.Dark);
        }
        
        
    }
    
//    attachedObjects: [
//        ComponentDefinition {
//            id: idFeature
//            source: "PageFeature.qml"
//        }
//    ]

    Menu.definition: MenuDefinition {
        // Add a Help action
        helpAction: HelpActionItem {
            id: idHelpActionItem
            title: "更新"
            onTriggered: {
                Application.menuEnabled = false; // 临时禁用顶部菜单，防止重复弹出一个窗口

                var _page = idHelp.createObject();
                _page.pgNaviPane = navigationPane_1;

                navigationPane_1.push(_page);
                
//                // 首开
//                var _page = idFeature.createObject();
//                navigationPane_1.push(_page);
            }

            attachedObjects: [
                ComponentDefinition {
                    id: idHelp
                    source: "PageHelp.qml"
                }
            ]
        }

        // Add a Settings action
        settingsAction: SettingsActionItem {
            onTriggered: {
                Application.menuEnabled = false; // 临时禁用顶部菜单，防止重复弹出一个窗口

                var _page = idSetting.createObject();
                _page.pgNaviPane = navigationPane_1;

                navigationPane_1.push(_page);
            }

            attachedObjects: [
                ComponentDefinition {
                    id: idSetting
                    source: "PageSetting.qml"
                }
            ]
        }

        actions: [
            ActionItem {
                id: idReviewActionItem
                title: Qt.en?"Review":"评论"
                imageSource: "asset:///img/ic_review.png"
                onTriggered: {
                   

                    var _page = idReview.createObject();
                    _page.pgNaviPane = navigationPane_1;

                    navigationPane_1.push(_page);
                }

                attachedObjects: [
                    ComponentDefinition {
                        id: idReview
                        source: "PageReview.qml"
                    }
                ]
            },
            ActionItem {
                title: Qt.en?"About":"关于"
                imageSource: "asset:///img/ic_about.png"
                onTriggered: {
                    Application.menuEnabled = false; // 临时禁用顶部菜单，防止重复弹出一个窗口

                    var _page = idAbout.createObject();
                    _page.pgNaviPane = navigationPane_1;

                    navigationPane_1.push(_page);
                }

                attachedObjects: [
                    ComponentDefinition {
                        id: idAbout
                        source: "PageAbout.qml"
                    }
                ]
            }
        ]
    }
}

