/* Copyright (c) 2012 Research In Motion Limited.
 * 
 */

import bb.cascades 1.2
import bb.system 1.2
import qapps.library 1.0

import "Common.js" as CommonJs

Page {
    id: idPageLibrary

    function refreshAll() {
        //        _db.loadBook();
        _db.readDir(Qt.curDir);

        _db.loadFavor();
        _db.loadRecent(CommonJs.getRecentCount(_setting.recStorageIndex) + "");

        idHeaderInfo.title = Qt.curDir //_db.dataModelBook.size() + "本电子书";
        idHeaderInfoFavor.title = _db.dataModelFavor.size() + Qt.en ? " book(s) in favorites" : "本已收藏";

        idLastRead.enabled = idLstRecent.dataModel.data([ 0 ]) != null;
    }

    function updateBookLastTime() {

    }
    titleBar: TitleBar {
        id: idSegmentedControl

        kind: TitleBarKind.Segmented
        options: [
            Option {
                text: Qt.en ? "Folders" : "浏览文件夹"
                value: idCtnAll
            },
            Option {
                text: Qt.en ? "Recent" : "最近阅读"
                value: idCtnRecent

            },
            Option {
                text: Qt.en ? "Favorites" : "收藏夹"
                value: idCtnFavor
            }
        ]

        onSelectedOptionChanged: {
        }
        selectedIndex: 0
    }

    Container {
        leftPadding: 20.0

        topPadding: 20.0
        bottomPadding: 20.0
        rightPadding: 20.0

        //                background: back.imagePaint
        //                attachedObjects: [
        //                    ImagePaintDefinition {
        //                        id: back
        //                        repeatPattern: RepeatPattern.XY
        //                        imageSource: "asset:///img/bkgnd_books.amd"
        //                    }
        //                ]

        Container {
            id: idCtnAll
            visible: idCtnAll == idSegmentedControl.selectedValue

            Header {
                visible: false
                id: idHeaderInfo
                title: Qt.en ? " book(s)" : "本电子书"
                //                subtitle: "手机或者存储卡的books文件夹"
            }

            //            SegmentedControl {
            //                options: [
            //                    Option {
            //                        text: "手机存储"
            //                        value: idCtnAll
            //                    },
            //                    Option {
            //                        text: "存储卡"
            //                        value: idCtnFavor
            //                    }
            //                ]
            //
            //                onSelectedOptionChanged: {
            //                }
            //                selectedIndex: 0
            //            }

            DropDown {
                title: Qt.en ? "Browse" : "浏览电子书"
                selectedIndex: 0

                Option {
                    text: Qt.en ? "Device Memory" : "手机自带存储的Books文件夹"
                    //description: Qt.en?"show books in device memory":"显示手机存储中books文件夹下的电子书"
                    value: 0
                    imageSource: "asset:///img/device_mem.png"

                }
                Option {
                    text: Qt.en ? "Media Card" : "存储卡的Books文件夹"
                    //description: Qt.en?"show books in media card":"显示存储卡中books文件夹下的电子书"
                    value: 1
                    imageSource: "asset:///img/tf_card.png"

                }

                onSelectedValueChanged: {

                    if (selectedValue == 0) {
                        Qt.curDir = "/accounts/1000/shared/books";
                    } else {
                        Qt.curDir = "/accounts/1000/removable/sdcard/books";
                    }
                    // 打开文件夹

                    refreshAll();
                }

            }

            ListView {
                id: idLstBook
                horizontalAlignment: HorizontalAlignment.Fill

                dataModel: _db.dataModelBook

                listItemComponents: [

                    ListItemComponent {
                        type: "item"

                        BookListItem {
                            id: idBookListItem

                            contextActions: [
                                // Add a set of four actions to the context menu for
                                // a list item
                                ActionSet {
                                    title: idBookListItem.ListItem.data.name

                                    DeleteActionItem {
                                        title: Qt.en ? "Delete Book" : "物理删除"
                                        onTriggered: {
                                            // delete selected
                                            var view = idBookListItem.ListItem.view;
                                            var dataModel = view.dataModel;

                                            var selectedItem = dataModel.data(view.selected());

                                            if (selectedItem != null) {
                                                idDlgDelConfirm.selectedItem = selectedItem;
                                                idDlgDelConfirm.show();
                                            }

                                        }

                                        attachedObjects: [
                                            SystemToast {
                                                id: idToastDel
                                                body: Qt.en ? "Delete book successfully" : qsTr("成功删除电子书,再也找不回来啦")
                                                icon: "asset:///img/ic_info.png"
                                            },
                                            SystemDialog {
                                                id: idDlgDelConfirm
                                                property variant selectedItem: null

                                                title: Qt.en ? "Delete Book" : qsTr("删除电子书")
                                                body: Qt.en ? "Will delete book, continue?" : qsTr("将会从手机中删除电子书文件，确定?")
                                                confirmButton.label: qsTr("删除")
                                                confirmButton.enabled: true
                                                cancelButton.label: qsTr("取消")
                                                onFinished: {
                                                    var x = result;
                                                    if (x == SystemUiResult.ConfirmButtonSelection) {
                                                        if (Qt._app.deleteFile(selectedItem.path)) {
                                                            // 删除数据库
                                                            var book = Qt._db.readBookRecord(selectedItem.path);
                                                            if (book.id != -1) {
                                                                Qt._db.deleteBookRecord(book.id);
                                                            }
                                                            // 刷新
                                                            Qt.idPageLibrary.refreshAll();
                                                            // 提示
                                                            idToastDel.show();
                                                        }
                                                    }
                                                }
                                            }
                                        ]
                                    }
                                    //                                    ActionItem {
                                    //                                        title: "重命名"
                                    //                                        onTriggered: {
                                    //                                            // edit selected note
                                    //                                            var view = idBookListItem.ListItem.view;
                                    //                                            var dataModel = view.dataModel;
                                    //
                                    //                                            var selectedItem = dataModel.data(view.selected());
                                    //
                                    //                                        }
                                    //                                        imageSource: "asset:///img/aic_rename.png"
                                    //
                                    //                                    }
                                    ActionItem {
                                        title: Qt.en ? "Favor/Unfavor" : "收藏/取消收藏"
                                        onTriggered: {
                                            var view = idBookListItem.ListItem.view;
                                            var dataModel = view.dataModel;

                                            var selectedItem = dataModel.data(view.selected());

                                            // 更新或者创建数据库记录
                                            var book = Qt._db.readBookRecord(selectedItem.path);
                                            if (book.id == -1) {
                                                Qt._db.createBookRecord(selectedItem.name, selectedItem.path, 0, 0 /*time*/, selectedItem.length, ! selectedItem.flag /*favor*/, CommonJs.bookEncode(selectedItem.path));
                                            } else {
                                                // 标记为收藏/非收藏
                                                Qt._db.updateBookFlag(book.id, ! selectedItem.flag);
                                            }

                                            // 更新idlstbook内存
                                            selectedItem.flag = ! selectedItem.flag;

                                            // 更新favor list的内存
                                            if (selectedItem.flag) {
                                                // 设为favor:创建变量并添加
                                                var favorBook = Qt._db.readBookRecord(selectedItem.path);
                                                Qt.idLstFavor.dataModel.insert(favorBook);
                                            } else {
                                                var data = CommonJs.getBookByPath(Qt.idLstFavor.dataModel, selectedItem.path);
                                                if (data != null) {
                                                    // 内存删除
                                                    Qt.idLstFavor.dataModel.remove(data);
                                                }
                                            }

                                            // 更新favorlist的label
                                            Qt.idHeaderInfoFavor.title = Qt.idLstFavor.dataModel.size() + Qt.en ? " book(s) in favorites" : "本已收藏";

                                            // 更新recent list的内存
                                            var data = CommonJs.getBookByPath(Qt.idLstRecent.dataModel, selectedItem.path);
                                            if (data != null) {
                                                data.flag = selectedItem.flag;
                                            }

                                        }
                                        imageSource: "asset:///img/ic_favor.png"

                                    }
                                    ActionItem {
                                        title: Qt.en ? "Detail of Book" : "书籍详情"
                                        onTriggered: {
                                            // edit selected note
                                            var view = idBookListItem.ListItem.view;
                                            var dataModel = view.dataModel;

                                            var selectedItem = dataModel.data(view.selected());

                                            var component = Qt.createComponent("PageProperty.qml");
                                            var _pageProperty = component.createObject(null, {
                                                    "pgBook": selectedItem
                                                });

                                            Qt.navigationPane_1.push(_pageProperty);

                                        }
                                        imageSource: "asset:///img/ic_properties.png"
                                    }
                                } // end of ActionSet
                            ]
                        }

                    }
                ]

                // When an item is selected
                onTriggered: {
                    // readonly view selected note
                    //                    console.log("indexPath:" + indexPath);
                    //                    console.log("dataModel:" + dataModel);

                    var selectedItem = dataModel.data(indexPath);
                    console.log("selectedItem id:" + selectedItem.id);
                    console.log("selectedItem name:" + selectedItem.name);
                    console.log("selectedItem path:" + selectedItem.path);
                    console.log("selectedItem lastPosition:" + selectedItem.lastPosition);
                    console.log("selectedItem length:" + selectedItem.length);

                    if (selectedItem.dir == 1 || selectedItem.dir == 0) {
                        // 打开文件夹
                        Qt.curDir = selectedItem.path;
                        refreshAll();
                    } else {
                        var book = _db.readBookRecord(selectedItem.path);
                        if (book.id == -1) {
                            _db.createBookRecord(selectedItem.name, selectedItem.path, 0, (new Date()).valueOf(), selectedItem.length, false, CommonJs.bookEncode(selectedItem.path));
                        } else {
                            // 数据库中已有记录 更新访问时间
                            selectedItem.lastTime = (new Date()).valueOf()
                            _db.updateBookTime(book.id, selectedItem.lastTime);
                        }

                        var component = Qt.createComponent("PageRecord.qml");
                        var _pageRecord = component.createObject(null, {
                                "pgBook": selectedItem,
                                "fromWhich": 0
                            });

                        Qt.navigationPane_1.push(_pageRecord);
                    }

                }

                onCreationCompleted: {
                    dataModel.sortedAscending = true;
                }

                leadingVisual: Container {
                    leftPadding: 20.0
                    rightPadding: 20.0
                    topPadding: 20.0
                    bottomPadding: 20.0
                    horizontalAlignment: HorizontalAlignment.Fill
                    layout: StackLayout {
                        orientation: LayoutOrientation.TopToBottom

                    }
//                    background: Color.DarkGray
                    
                   
                    Button {
                        text: "点我刷新书目列表"
                        horizontalAlignment: HorizontalAlignment.Center

                        onClicked: {
                            refreshAll();
                        }
                        imageSource: "asset:///img/ic_to_bottom.png"
                        
                    }
                    Divider {
                    
                    }
                }

            } // listview
        }

        Container {
            id: idCtnFavor
            visible: idCtnFavor == idSegmentedControl.selectedValue

            Header {
                id: idHeaderInfoFavor
                title: Qt.en ? " book(s)" : "本电子书"
                //                opacity: 0.5
            }

            ListView {
                id: idLstFavor
                horizontalAlignment: HorizontalAlignment.Fill

                dataModel: _db.dataModelFavor

                listItemComponents: [

                    ListItemComponent {
                        type: "item"

                        BookListItem {
                            id: idBookListItemFavor

                            contextActions: [
                                // Add a set of four actions to the context menu for
                                // a list item
                                ActionSet {
                                    title: idBookListItemFavor.ListItem.data.name

                                    //                                    DeleteActionItem {
                                    //                                        onTriggered: {
                                    //                                            // delete selected
                                    //                                            var view = idBookListItem.ListItem.view;
                                    //                                            var dataModel = view.dataModel;
                                    //
                                    //                                            var selectedItem = dataModel.data(view.selected());
                                    //
                                    //                                        }
                                    //                                    }
                                    //                                    ActionItem {
                                    //                                        title: "Rename"
                                    //                                        onTriggered: {
                                    //                                            // edit selected note
                                    //                                            var view = idBookListItem.ListItem.view;
                                    //                                            var dataModel = view.dataModel;
                                    //
                                    //                                            var selectedItem = dataModel.data(view.selected());
                                    //
                                    //                                        }
                                    //
                                    //                                    }
                                    ActionItem {
                                        title: Qt.en ? "Unfavor" : "取消收藏"
                                        onTriggered: {
                                            var view = idBookListItemFavor.ListItem.view;
                                            var dataModel = view.dataModel;

                                            var selectedItem = dataModel.data(view.selected());

                                            // 更新建数据库记录
                                            // 标记为非收藏
                                            Qt._db.updateBookFlag(selectedItem.id, false);

                                            // 更新book list的内存
                                            var data = CommonJs.getBookByPath(Qt.idLstBook.dataModel, selectedItem.path);
                                            if (data != null) {
                                                data.flag = false;
                                            }

                                            // 更新recent list的内存
                                            var data = CommonJs.getBookByPath(Qt.idLstRecent.dataModel, selectedItem.path);
                                            if (data != null) {
                                                data.flag = false;
                                            }

                                            // 最后更新idlstfavor内存
                                            dataModel.remove(selectedItem);

                                            // 更新favorlist的label
                                            Qt.idHeaderInfoFavor.title = Qt.idLstFavor.dataModel.size() + "本已收藏";
                                        }

                                        imageSource: "asset:///img/ic_unfavor.png"

                                    }
                                    ActionItem {
                                        title: Qt.en ? "Detail of Book" : "书籍详情"
                                        onTriggered: {
                                            // edit selected note
                                            var view = idBookListItemFavor.ListItem.view;
                                            var dataModel = view.dataModel;

                                            var selectedItem = dataModel.data(view.selected());

                                            var component = Qt.createComponent("PageProperty.qml");
                                            var _pageProperty = component.createObject(null, {
                                                    "pgBook": selectedItem
                                                });

                                            Qt.navigationPane_1.push(_pageProperty);

                                        }
                                        imageSource: "asset:///img/ic_properties.png"
                                    }
                                } // end of ActionSet
                            ]
                        }

                    }
                ]

                // When an item is selected
                onTriggered: {
                    var selectedItem = dataModel.data(indexPath);

                    var book = _db.readBookRecord(selectedItem.path);
                    console.log("book.id: ", book.id);
                    if (book.id == -1) {
                        _db.createBookRecord(selectedItem.name, selectedItem.path, 0, (new Date()).valueOf(), selectedItem.length, false, CommonJs.bookEncode(selectedItem.path));
                    } else {
                        // 数据库中已有记录 更新访问时间
                        selectedItem.lastTime = (new Date()).valueOf()
                        _db.updateBookTime(book.id, selectedItem.lastTime);
                    }

                    var component = Qt.createComponent("PageRecord.qml");
                    var _pageRecord = component.createObject(null, {
                            "pgBook": selectedItem,
                            "fromWhich": 1
                        });

                    Qt.navigationPane_1.push(_pageRecord);

                }
                leadingVisual: Container {
                    leftPadding: 20.0
                    rightPadding: 20.0
                    topPadding: 20.0
                    bottomPadding: 20.0
                    horizontalAlignment: HorizontalAlignment.Fill
                    layout: StackLayout {
                        orientation: LayoutOrientation.TopToBottom
                    
                    }
                    //                    background: Color.DarkGray
                    
                    
                    Button {
                        text: "点我刷新书目列表"
                        horizontalAlignment: HorizontalAlignment.Center
                        
                        onClicked: {
                            refreshAll();
                        }
                        imageSource: "asset:///img/ic_to_bottom.png"
                    
                    }
                    Divider {
                    
                    }
                }
            } // listview
        }

        Container {
            id: idCtnRecent

            visible: idCtnRecent == idSegmentedControl.selectedValue

            Header {
                title: Qt.en ? "Click book name to read" : "点击打开电子书"
            }

            ListView {
                id: idLstRecent
                horizontalAlignment: HorizontalAlignment.Fill

                dataModel: _db.dataModelRecent

                listItemComponents: [

                    ListItemComponent {
                        type: "item"

                        BookListItem {
                            id: idBookListItemRecent

                            contextActions: [
                                // Add a set of four actions to the context menu for
                                // a list item
                                ActionSet {
                                    title: idBookListItemRecent.ListItem.data.name

                                    ActionItem {
                                        title: Qt.en ? "Detail of Book" : "书籍详情"
                                        onTriggered: {
                                            // edit selected note
                                            var view = idBookListItemRecent.ListItem.view;
                                            var dataModel = view.dataModel;

                                            var selectedItem = dataModel.data(view.selected());

                                            var component = Qt.createComponent("PageProperty.qml");
                                            var _pageProperty = component.createObject(null, {
                                                    "pgBook": selectedItem
                                                });

                                            Qt.navigationPane_1.push(_pageProperty);

                                        }
                                        imageSource: "asset:///img/ic_properties.png"
                                    }
                                    ActionItem {
                                        title: Qt.en ? "Favor/Unfavor" : "收藏/取消收藏"
                                        onTriggered: {
                                            var view = idBookListItemRecent.ListItem.view;
                                            var dataModel = view.dataModel;

                                            var selectedItem = dataModel.data(view.selected());

                                            // 更新或者创建数据库记录
                                            var book = Qt._db.readBookRecord(selectedItem.path);
                                            if (book.id == -1) {
                                                Qt._db.createBookRecord(selectedItem.name, selectedItem.path, 0, 0 /*time*/, selectedItem.length, ! selectedItem.flag /*favor*/, CommonJs.bookEncode(selectedItem.path));
                                            } else {
                                                // 标记为收藏/非收藏
                                                Qt._db.updateBookFlag(book.id, ! selectedItem.flag);
                                            }

                                            // 更新idlstbook内存
                                            selectedItem.flag = ! selectedItem.flag;

                                            // 更新favor list的内存
                                            if (selectedItem.flag) {
                                                // 设为favor:创建变量并添加
                                                var favorBook = Qt._db.readBookRecord(selectedItem.path);
                                                Qt.idLstFavor.dataModel.insert(favorBook);
                                            } else {
                                                var data = CommonJs.getBookByPath(Qt.idLstFavor.dataModel, selectedItem.path);
                                                if (data != null) {
                                                    // 内存删除
                                                    Qt.idLstFavor.dataModel.remove(data);
                                                }
                                            }

                                            // 更新favorlist的label
                                            Qt.idHeaderInfoFavor.title = Qt.idLstFavor.dataModel.size() + "本已收藏";

                                            // 更新recent list的内存
                                            var data = CommonJs.getBookByPath(Qt.idLstRecent.dataModel, selectedItem.path);
                                            if (data != null) {
                                                data.flag = selectedItem.flag;
                                            }

                                            // 更新browse list的内存
                                            var data = CommonJs.getBookByPath(Qt.idLstBook.dataModel, selectedItem.path);
                                            if (data != null) {
                                                data.flag = selectedItem.flag;
                                            }

                                        }
                                        imageSource: "asset:///img/ic_favor.png"

                                    }
                                    DeleteActionItem {
                                        title: Qt.en ? "Delete History" : "删除浏览记录"
                                        onTriggered: {
                                            // delete selected
                                            var view = idBookListItemRecent.ListItem.view;
                                            var dataModel = view.dataModel;

                                            var selectedItem = dataModel.data(view.selected());

                                            Qt._db.deleteBookRecord(selectedItem.id);
                                            dataModel.remove(selectedItem);

                                            // 刷新
                                            Qt.idPageLibrary.refreshAll();
                                        }
                                    }
                                    //                                    DeleteActionItem {
                                    //                                        title: "删除所有浏览记录"
                                    //                                        onTriggered: {
                                    //
                                    //                                            dataModel.remove(selectedItem);
                                    //                                            Qt._db.deleteBookRecord(selectedItem.id);
                                    //                                        }
                                    //                                    }
                                } // end of ActionSet
                            ]
                        }

                    }
                ]

                onCreationCompleted: {
                    dataModel.sortedAscending = false;
                }
                // When an item is selected
                onTriggered: {
                    var selectedItem = dataModel.data(indexPath);

                    var book = _db.readBookRecord(selectedItem.path);
                    console.log("book.id: ", book.id);
                    if (book.id == -1) {
                        _db.createBookRecord(selectedItem.name, selectedItem.path, 0, (new Date()).valueOf(), selectedItem.length, false, CommonJs.bookEncode(selectedItem.path));
                    } else {
                        // 数据库中已有记录 更新访问时间
                        selectedItem.lastTime = (new Date()).valueOf()
                        _db.updateBookTime(book.id, selectedItem.lastTime);
                    }

                    var component = Qt.createComponent("PageRecord.qml");
                    var _pageRecord = component.createObject(null, {
                            "pgBook": selectedItem,
                            "fromWhich": 2
                        });

                    Qt.navigationPane_1.push(_pageRecord);

                }
                
                leadingVisual: Container {
                    leftPadding: 20.0
                    rightPadding: 20.0
                    topPadding: 20.0
                    bottomPadding: 20.0
                    horizontalAlignment: HorizontalAlignment.Fill
                    layout: StackLayout {
                        orientation: LayoutOrientation.TopToBottom
                    
                    }
                    //                    background: Color.DarkGray
                    
                    
                    Button {
                        text: "点我刷新书目列表"
                        horizontalAlignment: HorizontalAlignment.Center
                        
                        onClicked: {
                            refreshAll();
                        }
                        imageSource: "asset:///img/ic_to_bottom.png"
                    
                    }
                    Divider {
                    
                    }
                }

            } // listview
        }

    }

    onCreationCompleted: {
        console.log("page lib onCreationCompleted");
        Qt.en = false;
        Qt._app = _app;
        Qt._db = _db;
        Qt._setting = _setting;
        Qt._feeder = _feeder;
        Qt.curDir = "/accounts/1000/shared/books";

        Qt.idHeaderInfoFavor = idHeaderInfoFavor;
        Qt.idLstBook = idLstBook;
        Qt.idLstFavor = idLstFavor;
        Qt.idLstRecent = idLstRecent;
        Qt.idPageLibrary = idPageLibrary;
        Qt.idLastRead = idLastRead;

        Qt.idTextStyleDefinition = idTextStyleDefinition;

    }

    attachedObjects: [
        TextStyleDefinition {
            id: idTextStyleDefinition

            // A FontFaceRule is used to add an internal font family name to an external font.
            // Here a custom font is loaded from the fonts folder in assets.
            rules: [
                FontFaceRule {
                    id: baseStyleFontRule
                    source: "file:///accounts/1000/shared/books/meidu.ttf"
                    fontFamily: "stxihei"
                }
            ]
        }
    ]

    actions: [
        //        ActionItem {
        //            title: qsTr("搜索") + Retranslate.onLanguageChanged
        //            ActionBar.placement: ActionBarPlacement.OnBar
        //
        //            onTriggered: {
        //            }
        //            imageSource: "asset:///img/ic_search.png"
        //        },
        //        ActionItem {
        //            title: Qt.en?"Refresh":qsTr("刷新") + Retranslate.onLanguageChanged
        //            ActionBar.placement: ActionBarPlacement.InOverflow
        //
        //            onTriggered: {
        //                refreshAll();
        //            }
        //            imageSource: "asset:///img/ic_reload.png"
        //        },
        ActionItem {
            id: idLastRead
            title: Qt.en ? "Last Book" : qsTr("上次阅读") + Retranslate.onLanguageChanged
            ActionBar.placement: ActionBarPlacement.Signature
            //            enabled: idLstRecent.dataModel.data([ 0 ]) != null
            onTriggered: {
                var selectedItem = idLstRecent.dataModel.data([ 0 ])
                if (selectedItem != null) {
                    var book = _db.readBookRecord(selectedItem.path);
                    // 数据库中已有记录 更新访问时间
                    selectedItem.lastTime = (new Date()).valueOf()
                    _db.updateBookTime(book.id, selectedItem.lastTime);

                    var component = Qt.createComponent("PageRecord.qml");
                    var _pageRecord = component.createObject(null, {
                            "pgBook": selectedItem,
                            "fromWhich": idSegmentedControl.selectedIndex
                        });

                    Qt.navigationPane_1.push(_pageRecord);
                }

            }
            imageSource: "asset:///img/ic_history.png"
        }

    ]
}
