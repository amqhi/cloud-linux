import QtQuick

QtObject {
    id: tab

    property var history: [{
        folderId: QmlCore.itemManager.homeFolderId,
        name: qsTr("Home")
    }]
    property int historyIndex: 0

    readonly property var folderId: history[historyIndex].folderId
    readonly property string folderName: history[historyIndex].name

    readonly property QmlItemListModel items: QmlItemListModel {
        parentId: tab.folderId
    }

    function openFolder(id, name) {
        if (id === folderId)
            return
        history = history.slice(0, historyIndex + 1).concat([{ folderId: id, name: name }])
        historyIndex = history.length - 1
    }

    function resetTo(id, name) {
        history = [{ folderId: id, name: name }]
        historyIndex = 0
    }

    readonly property bool canBack: historyIndex > 0
    readonly property bool canForward: historyIndex < history.length - 1

    function back() {
        if (canBack)
            historyIndex -= 1
    }

    function forward() {
        if (canForward)
            historyIndex += 1
    }
}