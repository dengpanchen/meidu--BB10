import bb.cascades 1.0

Container {
    signal refreshTriggered
    id: refreshContainer
    property bool readyForRefresh: false
    property bool refreshing: false       // True if currently refreshing the list
    property string refreshedAt: ""
    property int refresh_threshold: 0    // How the user needs to pull to trigger before release to refresh 
    horizontalAlignment: HorizontalAlignment.Fill
    layout: DockLayout {
    }

    //TODO: add last refreshed item
    Container {
//        visible: false;
        id: refreshStatusContainer
        horizontalAlignment: HorizontalAlignment.Fill
        bottomPadding: 20.0
        ImageView {
            id: refreshImage
            imageSource: "asset:///img/ic_to_bottom.png"
            verticalAlignment: VerticalAlignment.Center
            horizontalAlignment: HorizontalAlignment.Center
            preferredHeight: 75.0
            preferredWidth: 75.0
        }
        Label {
            id: refreshStatus
            text: ""//qsTr("下拉加载前面内容")
            verticalAlignment: VerticalAlignment.Center
            textStyle.textAlign: TextAlign.Center
            textStyle.color: Color.create("#0098F0")
            horizontalAlignment: HorizontalAlignment.Fill
        }
    }
    Container {
//        visible: false;
        horizontalAlignment: HorizontalAlignment.Fill
        ActivityIndicator {
            id: loadingIndicator
            preferredWidth: 100
            preferredHeight: 100
            verticalAlignment: VerticalAlignment.Center
            horizontalAlignment: HorizontalAlignment.Center
        }
    }
    Divider {
        opacity: 0.0
    }
    attachedObjects: [
        LayoutUpdateHandler {
            id: refreshHandler
            onLayoutFrameChanged: {
                if (refreshing) {
                    return;
                }
                readyForRefresh = false;

                if (layoutFrame.y >= 0) {
                    refreshImage.rotationZ = layoutFrame.y*2;
                    if (layoutFrame.y >= refresh_threshold) {
                        if (! refreshing) {
                            readyForRefresh = true;
                        }
                        refreshStatus.text = ""// qsTr("松手加载前面内容")
                    }
                } else if (layoutFrame.y >= -100) {
                    refreshStatusContainer.visible = true;
                    
                    refreshTriggered();
                    
//                    if (refreshContainer.refreshedAt == "") {
//                        refreshStatus.text = qsTr("下拉加载前面内容")
//                    } else {
//                        refreshStatus.text = qsTr("")
////                        refreshStatus.text = qsTr("Pull to refresh. Last refreshed ") + timeSince(refreshContainer.refreshedAt);
//                    }
                    refreshImage.rotationZ = 0;
                } else {
                    //don't refresh
                    refreshImage.rotationZ = 0;
                }
            }
        }
    ]
    function released() {
        if (readyForRefresh) {
            readyForRefresh = false;
            refreshing = false;
            refreshTriggered();
        }
    }
    onRefreshingChanged: {
        if (refreshing) {
            var tmpDate = new Date();
            refreshContainer.refreshedAt = tmpDate.getTime() / 1000;
                        
            refreshStatusContainer.visible = false;
            loadingIndicator.visible = true;
            loadingIndicator.running = true;
        } else {
            loadingIndicator.running = false;
            loadingIndicator.visible = false;
            refreshStatusContainer.visible = true;
            refreshContainer.setPreferredHeight(0);
        }
    }

    function onListViewTouch(event) {
        refreshContainer.resetPreferredHeight();
        if (event.touchType == TouchType.Up) { //pulled and released
            released();
        }
    }
}