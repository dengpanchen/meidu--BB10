/* Copyright (c) 2012 Research In Motion Limited.
 * 
 */

import bb.cascades 1.2
import bb.system 1.2

import qapps.library 1.0
import "Common.js" as CommonJs

Page {
    id: idPageSearch
    property variant pgSearchWord: ""
    property variant pgBook: null
    
    
    
    
    titleBar: TitleBar {
        title: "搜索结果"
    }

    Container {
        
        Header {
            id: idHeader
            title: "搜索\"" + pgSearchWord + "\"的结果"
            subtitle: ""
        }
        
        
        ListView {
            id: idListView
            dataModel: _feeder.dataModelSearchResult
            
            listItemComponents: [
                ListItemComponent {
                    type: "item"
                    // items
                    StandardListItem {
                        id: idStandardListItem
                        
                        title: ListItemData.name
                        description: "点击跳转"
                        status: Math.round(100 * ListItemData.offset / Qt.idPageSearch.pgBook.length) + "%"
                    }
                }
            ]
            
            onTriggered: {
                var selectedItem = dataModel.data(indexPath);
                
                // 读书窗口（已打开）跳转
                var loadStart;
                if(selectedItem.offset - 20 > 0){
                    loadStart = selectedItem.offset - 20;
                }
                else{
                    loadStart = 0;
                }
                pgBook.lastPosition = loadStart;
                
                // 跳转
                _feeder.clear();
                _feeder.jumpTo(pgBook.lastPosition);
                _feeder.loadNext();
        
                // pop
                Qt.navigationPane_1.pop(idPageSearch);
            }

        }
    }
    


    onCreationCompleted: {
        Qt.idPageSearch = idPageSearch;
        
        _feeder.search(pgSearchWord);
        
        idHeader.subtitle = idListView.dataModel.childCount([]) + "条记录";
    }



//    actions: [
//        
//        ActionItem {
//            enabled: (pgBook != null)
//            title:"物理删除"
//            ActionBar.placement: ActionBarPlacement.OnBar
//            
//            onTriggered: {
//                idToastXXX.show();
//            }
//            imageSource: "asset:///img/ic_delete.png"
//       
//       
//            attachedObjects: [
//                SystemToast {
//                    id: idToastXXX
//                    body: qsTr("此功能还未添加哦")
//                    icon: "asset:///img/ic_info.png"
//                }
//            ]
//            
//        }
//    ]
}
