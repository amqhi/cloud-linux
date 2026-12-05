import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Anemoneo
import QtQuick.Dialogs

Item {
    id: root
    property bool sidebarVisible: true
    property var hoveredFolderId: null
    property bool hoveredAcceptsDrop: false
    property bool dropHandled: false
    property bool syncing: false
    property list<ItemsViewTab> tabs: [ ItemsViewTab {} ]
    property int currentTabIndex: 0
    readonly property ItemsViewTab currentTab: tabs[currentTabIndex]

    Connections {
        target: notifier

        function onNotify(code) {
            switch (code) {
                case EventCode.SYNC_STARTED:
                    root.syncing = true
                    break
                case EventCode.SYNC_SUCCESS:
                    root.syncing = false
                    break
                case EventCode.SYNC_FAILURE:
                    root.syncing = false
                    toast.show(qsTr("Failed to sync"))
                    break
                case EventCode.REFRESH_SUCCESS:
                    root.syncing = false
                    break
                case EventCode.REFRESH_FAILURE:
                    root.syncing = false
                    toast.show(qsTr("Failed to refresh"))
                    break
                case EventCode.USER_SWITCHED:
                    root.resetNavigation()
                    break
                default:
                    break
            }
        }

        function onNotifyString(code, data) {
        }

        function onNotifyJson(code, jsonData) {
            switch(code) {
                case EventCode.FETCH_FILE_DOWNLOAD_URL_SUCCESS:
                    // Open an online-only file once its download URL has been successfully fetched.
                    core.itemManager.openFileFromUrl(jsonData.url)
                case EventCode.FETCH_FILE_DOWNLOAD_URL_FAILURE:
                    toast.show(qsTr("Failed to fetch file download url"))
                default:
                    break
            }
        }
    }

    Component {
        id: tabComponent
        ItemsViewTab {}
    }

    function newTab(folderId, name) {
        const tab = tabComponent.createObject(root, {
            history: [{ folderId: folderId, name: name }]
        })
        tabs.push(tab)
        currentTabIndex = tabs.length - 1
    }

    function buildLocationPath(folderId, folderName) {
        const homeId = core.itemManager.homeFolderId
        const trashId = core.itemManager.trashFolderId
        const home = { folderId: homeId, name: qsTr("Home") }
        const trash = { folderId: trashId, name: qsTr("Trash") }

        if (folderId === homeId)
            return [home]
        if (folderId === trashId)
            return [trash]

        const segments = []
        let current = folderId
        for (let guard = 0; guard < 32; ++guard) {
            if (!current || current === homeId || current === trashId)
                break

            const item = core.itemManager.itemById(current)
            const name = item && item.name ? item.name : (current === folderId ? folderName : "")
            if (name)
                segments.unshift({ folderId: current, name: name })

            const parentId = item ? item.parentId : null
            if (!name || !parentId || parentId === current)
                break
            current = parentId
        }

        if (current === trashId)
            segments.unshift(trash)
        else
            segments.unshift(home)
        return segments
    }

    readonly property var locationPath: buildLocationPath(currentTab.folderId, currentTab.folderName)

    readonly property bool inTrash: locationPath.length > 0
            && locationPath[0].folderId === core.itemManager.trashFolderId

    function placeAcceptsDrop(folderId) {
        const homeId = core.itemManager.homeFolderId
        const trashId = core.itemManager.trashFolderId
        if (folderId === trashId)
            return !root.inTrash
        if (folderId === homeId)
            return root.inTrash || root.currentTab.folderId !== homeId
        return false
    }

    function placeDragEntered(folderId, acceptsDrop) {
        root.hoveredFolderId = folderId
        root.hoveredAcceptsDrop = acceptsDrop
        root.dropHandled = false
    }

    function placeDragExited(folderId) {
        if (root.hoveredFolderId === folderId)
            root.hoveredFolderId = null
    }

    function placeItemDropped(folderId, acceptsDrop, itemIds) {
        if (root.dropHandled || !acceptsDrop || !itemIds || itemIds.length === 0)
            return
        root.dropHandled = true
        root.dropItems(folderId, itemIds)
    }

    // A tab can take a drop into whatever folder it is showing. Trash only accepts a soft delete,
    // and a drop from the trash onto Home restores. The folder already on screen accepts nothing.
    function folderAcceptsDrop(folderId) {
        if (folderId === root.currentTab.folderId)
            return false
        const homeId = core.itemManager.homeFolderId
        const trashId = core.itemManager.trashFolderId
        if (folderId === trashId)
            return !root.inTrash
        if (root.inTrash)
            return folderId === homeId
        return true
    }

    function dropItems(folderId, itemIds) {
        if (!itemIds || itemIds.length === 0)
            return

        const currentId = root.currentTab.folderId
        if (root.inTrash && folderId === core.itemManager.homeFolderId) {
            if(itemIds.length === 1) {
                core.itemManager.restoreItem(itemIds[0])
            }
            else {
                core.itemManager.restoreItems(itemIds, currentId)
            }
            return
        }
        if (folderId === core.itemManager.trashFolderId) {
            if(itemIds.length === 1) {
                core.itemManager.softDeleteItem(itemIds[0])
            }
            else {
                core.itemManager.softDeleteItems(itemIds, currentId)
            }
            return
        }
        if(itemIds.length === 1) {
            core.itemManager.moveItem(itemIds[0], folderId)
        }
        else {
            core.itemManager.moveItems(itemIds, folderId, currentId)
        }
    }

    function resetNavigation() {
        currentTabIndex = 0
        while (tabs.length > 1) {
            const closing = tabs[tabs.length - 1]
            tabs.splice(tabs.length - 1, 1)
            closing.destroy()
        }
        tabs[0].resetTo(core.itemManager.homeFolderId, qsTr("Home"))
    }

    function closeTab(index) {
        if (tabs.length === 1) {
            tabs[0].resetTo(core.itemManager.homeFolderId, qsTr("Home"))
            return
        }

        const closing = tabs[index]
        tabs.splice(index, 1)
        closing.destroy()

        if (currentTabIndex > index)
            currentTabIndex -= 1
        else if (currentTabIndex >= tabs.length)
            currentTabIndex = tabs.length - 1
    }

    AnemoneoSplitView {
        id: splitView

        anchors.fill: parent
        sidebarWidth: 240
        centerVisible: false
        sidebarVisible: root.sidebarVisible
        contentToolbarMarginStart: root.sidebarVisible ? 0 : 40

        sidebarToolbar: RowLayout {
            anchors.fill: parent
            anchors.rightMargin: 8
            spacing: 4

            Item {
                Layout.fillWidth: true
            }

            Text {
                text: Icons.sync
                font.family: "Icons"
                font.pixelSize: 18
                color: Theme.iconColor
                visible: root.syncing
                RotationAnimation on rotation {
                    from: 0
                    to: 360
                    duration: 1500
                    loops: Animation.Infinite
                    running: true
                }
            }

            AnemoneoIconButton {
                id: menuButton
                icon: Icons.menu
                accessibleName: qsTr("Menu")
                onClicked: {
                    if(menu.visible) {
                        menu.close()
                    }
                    else {
                        menu.popup(menuButton, menuButton.width - menu.implicitWidth, menuButton.height + 4)
                    }
                }
            }

            AnemoneoMenu {
                id: menu

                AnemoneoMenuItem {
                    text: qsTr("Users")
                    onTriggered: {
                        usersWindow.show()
                    }
                }
                AnemoneoMenuItem { text: qsTr("Refresh")
                    onTriggered: {
                        root.syncing = true
                        core.itemManager.refresh()
                    }
                }
                AnemoneoMenuItem {
                    text: qsTr("New Tab")
                    onTriggered: {
                        newTab(core.itemManager.homeFolderId, qsTr("Home"))
                    }
                }
                AnemoneoMenuItem {
                    text: qsTr("Settings")
                    onTriggered: {
                        settingsWindow.show()
                    }
                }
            }
        }

        sidebarBody: Column {
            id: places
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            anchors.topMargin: 4
            spacing: 2

            SidebarPlace {
                width: places.width
                icon: Icons.homeOutlined
                label: qsTr("Home")
                folderId: core.itemManager.homeFolderId
                current: root.currentTab.folderId === core.itemManager.homeFolderId
                acceptsDrop: root.placeAcceptsDrop(folderId)
                onActivated: root.currentTab.openFolder(folderId, label)
                onDragEntered: root.placeDragEntered(folderId, acceptsDrop)
                onDragExited: root.placeDragExited(folderId)
                onItemDropped: (itemIds) => root.placeItemDropped(folderId, acceptsDrop, itemIds)
            }

            SidebarPlace {
                width: places.width
                icon: Icons.trash
                label: qsTr("Trash")
                folderId: core.itemManager.trashFolderId
                current: root.currentTab.folderId === core.itemManager.trashFolderId
                acceptsDrop: root.placeAcceptsDrop(folderId)
                onActivated: root.currentTab.openFolder(folderId, label)
                onDragEntered: root.placeDragEntered(folderId, acceptsDrop)
                onDragExited: root.placeDragExited(folderId)
                onItemDropped: (itemIds) => root.placeItemDropped(folderId, acceptsDrop, itemIds)
            }
        }

        contentToolbar: RowLayout {
            anchors.fill: parent
            anchors.rightMargin: 8
            anchors.leftMargin: root.sidebarVisible ? 8 : 4
            spacing: 4

            AnemoneoIconButton {
                icon: Icons.back
                onClicked: {
                    root.currentTab.back()
                }
                color: root.currentTab.canBack ? Theme.iconButtonColor : Qt.alpha(Theme.iconButtonColor, 0.5)
            }
            AnemoneoIconButton {
                icon: Icons.forward
                onClicked: {
                    root.currentTab.forward()
                }
                color: root.currentTab.canForward ? Theme.iconButtonColor : Qt.alpha(Theme.iconButtonColor, 0.5)
            }
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.leftMargin: 4
                clip: true

                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Repeater {
                        model: root.locationPath

                        Row {
                            id: crumb
                            required property int index
                            required property string name
                            required property var folderId
                            spacing: 2

                            Text {
                                visible: crumb.index > 0
                                anchors.verticalCenter: parent.verticalCenter
                                text: "\u203A"
                                font.pixelSize: 16
                                color: Theme.iconColor
                            }

                            DropArea {
                                id: crumbButton
                                anchors.verticalCenter: parent.verticalCenter
                                implicitWidth: crumbLabel.implicitWidth + 12
                                implicitHeight: 28
                                width: implicitWidth
                                height: implicitHeight
                                keys: ["items"]
                                readonly property bool current: crumb.index === root.locationPath.length - 1
                                readonly property bool acceptsDrop: root.folderAcceptsDrop(crumb.folderId)

                                HoverHandler {
                                    id: crumbHover
                                    cursorShape: Qt.ArrowCursor
                                }

                                TapHandler {
                                    onTapped: root.currentTab.openFolder(crumb.folderId, crumb.name)
                                }

                                onEntered: (drag) => {
                                    root.placeDragEntered(crumb.folderId, crumbButton.acceptsDrop)
                                    drag.accepted = crumbButton.acceptsDrop
                                }
                                onExited: root.placeDragExited(crumb.folderId)
                                onPositionChanged: (drag) => {
                                    drag.accepted = crumbButton.acceptsDrop
                                }
                                onDropped: (drop) => {
                                    const ids = drop.source ? drop.source.itemIds : []
                                    if (!crumbButton.acceptsDrop || !ids || ids.length === 0) {
                                        drop.accepted = false
                                        return
                                    }
                                    root.placeItemDropped(crumb.folderId, crumbButton.acceptsDrop, ids)
                                    drop.accept(Qt.MoveAction)
                                }

                                Rectangle {
                                    anchors.fill: parent
                                    radius: 6
                                    color: crumbButton.containsDrag && crumbButton.acceptsDrop
                                           ? Qt.alpha(Theme.primaryColor, 0.18)
                                           : crumbHover.hovered ? Qt.alpha(Theme.textColorPrimary, 0.06)
                                           : "transparent"
                                }

                                Text {
                                    id: crumbLabel
                                    anchors.centerIn: parent
                                    text: crumb.name
                                    font.pixelSize: 14
                                    font.bold: crumbButton.current
                                    color: Theme.textColorPrimary
                                    elide: Text.ElideRight
                                    width: Math.min(implicitWidth, 220)
                                }
                            }
                        }
                    }
                }
            }
            AnemoneoIconButton {
                id: searchButton
                icon: Icons.magnifyingGlass
                onClicked: {

                }
            }
            AnemoneoIconButton {
                id: sortButton
                icon: Icons.grid
                onClicked: {

                }
            }

        }

        contentBody: ColumnLayout {
            anchors.fill: parent
            spacing: 0

            Row {
                id: tabBar
                visible: root.tabs.length > 1
                Layout.fillWidth: true
                Layout.preferredHeight: visible ? 32 : 0
                Layout.leftMargin: 4
                Layout.rightMargin: 4
                spacing: 4

                Repeater {
                    model: root.tabs

                    DropArea {
                        id: tabButton
                        required property int index
                        required property string folderName
                        required property var folderId

                        readonly property bool acceptsDrop: root.folderAcceptsDrop(folderId)
                        readonly property bool current: index === root.currentTabIndex

                        width: (tabBar.width - tabBar.spacing * Math.max(0, root.tabs.length - 1))
                            / Math.max(1, root.tabs.length)
                        height: tabBar.height
                        keys: ["items"]

                        onEntered: (drag) => {
                            root.placeDragEntered(folderId, tabButton.acceptsDrop)
                            drag.accepted = tabButton.acceptsDrop
                        }
                        onExited: root.placeDragExited(folderId)
                        onPositionChanged: (drag) => {
                            drag.accepted = tabButton.acceptsDrop
                        }
                        onDropped: (drop) => {
                            const ids = drop.source ? drop.source.itemIds : []
                            if (!tabButton.acceptsDrop || !ids || ids.length === 0) {
                                drop.accepted = false
                                return
                            }
                            root.placeItemDropped(folderId, tabButton.acceptsDrop, ids)
                            drop.accept(Qt.MoveAction)
                        }

                        HoverHandler {
                            id: tabHover
                            cursorShape: Qt.ArrowCursor
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: 6
                            color: tabButton.containsDrag && tabButton.acceptsDrop
                                   ? Qt.alpha(Theme.primaryColor, 0.18)
                                   : tabButton.current ? Qt.alpha(Theme.textColorPrimary, 0.10)
                                   : tabHover.hovered ? Qt.alpha(Theme.textColorPrimary, 0.06)
                                   : "transparent"

                            Behavior on color {
                                ColorAnimation { duration: 120 }
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 30
                            anchors.rightMargin: 30
                            elide: Text.ElideRight
                            font.bold: tabButton.current
                            color: Theme.textColorPrimary
                            text: tabButton.folderName
                        }

                        AnemoneoIconButton {
                            id: closeButton
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.rightMargin: 4
                            icon: Icons.xmark
                            width: 22
                            height: 22
                            iconSize: 10
                            onClicked: root.closeTab(tabButton.index)
                        }

                        TapHandler {
                            onTapped: root.currentTabIndex = tabButton.index
                        }
                    }
                }
            }

            ItemsGridView {
                id: itemsView
                Layout.fillWidth: true
                Layout.fillHeight: true

                model: root.currentTab.items
                canDropOnFolder: (folderId) => root.folderAcceptsDrop(folderId)

                onFolderDropped: (folderId, itemIds) => {
                    if (root.dropHandled || !root.folderAcceptsDrop(folderId)
                            || !itemIds || itemIds.length === 0)
                        return
                    root.dropHandled = true
                    root.dropItems(folderId, itemIds)
                }

                onSecondaryClicked: (x, y) => {
                    itemsViewContextMenu.popup(x, y)
                }

                onItemDragReleased: (itemIds) => {
                    if (root.hoveredFolderId === null || root.dropHandled || !root.hoveredAcceptsDrop
                            || !itemIds || itemIds.length === 0)
                        return
                    root.dropHandled = true
                    root.dropItems(root.hoveredFolderId, itemIds)
                }

                onItemClicked: (itemId, itemName, type) => {
                    if(type === ItemType.FOLDER) {
                        root.currentTab.openFolder(itemId, itemName)
                    }
                    else {
                        core.itemManager.handleFileClick(itemId)
                    }
                }

                onItemSecondaryClicked: (itemId, itemName, type, x, y) => {
                    //menu.popup(menuButton, menuButton.width - menu.implicitWidth, menuButton.height + 4)
                    const item = core.itemManager.itemById(itemId)
                    itemContextMenu.itemId = itemId
                    itemContextMenu.itemName = itemName
                    itemContextMenu.itemType = type
                    itemContextMenu.itemStatus = item.status
                    itemContextMenu.isItemDeleted = root.currentTab.history[0] === core.itemManager.trashFolderId
                    itemContextMenu.popup(x, y)
                }

                AnemoneoContextMenu {
                    id: itemsViewContextMenu
                    AnemoneoContextMenuItem {
                        text: qsTr("New File")
                        onTriggered: {
                            filePickerDialog.fileMode = FileDialog.OpenFiles
                            filePickerDialog.open()
                        }
                    }
                    AnemoneoContextMenuItem {
                        text: qsTr("New Folder")
                        onTriggered: {
                            editItemWindow.title = qsTr("New Folder")
                            editItemWindow.itemType = ItemType.FOLDER
                            editItemWindow.open({
                                name: "",
                                parentId: root.currentTab.folderId,
                                encrypted: false,
                                comment: null,
                                eventAt: null,
                                appScope: AppType.ALL
                            })
                        }
                    }
                }

                AnemoneoContextMenu {
                    id: itemContextMenu
                    property var itemId
                    property string itemName
                    property int itemType
                    property int itemStatus
                    property bool isItemDeleted

                    AnemoneoContextMenuItem {
                        text: qsTr("Details")
                        onTriggered: {

                        }
                    }

                    AnemoneoContextMenuItem {
                        visible: itemContextMenu.itemType === ItemType.FILE
                        text: qsTr("Export")
                        onTriggered: {
                            filePickerDialog.fileMode = FileDialog.SaveFile
                            filePickerDialog.itemId = itemContextMenu.itemId
                            filePickerDialog.selectedFile = filePickerDialog.currentFolder + "/" + itemContextMenu.itemName
                            filePickerDialog.open()
                        }
                    }

                    AnemoneoContextMenuItem {
                        text: itemContextMenu.itemStatus === ItemStatus.AVAILABLE_OFFLINE ? qsTr("Make online only") : qsTr("Make available offline")
                        onTriggered: {
                            if(itemContextMenu.itemStatus === ItemStatus.AVAILABLE_OFFLINE) {
                                core.itemManager.makeItemOnlineOnly(itemContextMenu.itemId)
                            }
                            else {
                                core.itemManager.makeItemAvailableOffline(itemContextMenu.itemId)
                            }
                        }
                    }

                    AnemoneoContextMenuItem {
                        text: qsTr("Edit")
                        onTriggered: {

                            const item = core.itemManager.itemById(itemContextMenu.itemId)
                            editItemWindow.title = qsTr("Edit")
                            editItemWindow.itemType = item.type
                            editItemWindow.itemId = item.id

                        // 원래 item 의 타입은 Item 구조체를 QVariantMap 으로 바꾼거고, editItemWindow 가 받는거는 ItemAttributes 를 QVariantMap 으로 바꾼건데, 둘이 키값이 동일해서 따로 변환 안하고 바로 넘김
                            editItemWindow.open(item)
                        }
                    }

                    AnemoneoContextMenuItem {
                        text: itemContextMenu.isItemDeleted ? qsTr("Delete permanently") : qsTr("Move to Trash")
                        onTriggered: {
                            if(itemContextMenu.isItemDeleted) {
                                // TODO: confirmation dialog and delete perma
                            }
                            else {
                                //
                            }
                        }
                    }
                }
            }
        }
    }

    AnemoneoIconButton {
        icon: Icons.sidebar
        x: 8
        y: 8
        onClicked: {
            root.sidebarVisible = !root.sidebarVisible
        }
    }

    EditItemWindow {
        id: editItemWindow
        onConfirmed: (itemId, itemType, attributes) => {
            if (itemId) {
                core.itemManager.updateItem(itemId, attributes)
            }
            else if(itemType === ItemType.FOLDER) {
                core.itemManager.createFolder(attributes)
            }
        }
    }

    FileDialog {
        id: filePickerDialog
        fileMode: FileDialog.OpenFiles

        // 선택한 아이템의 아이디인데, 여기에 변수 안두고 바로 넘기고 싶은데 딱히 좋은 방법이 안 떠올라서 걍 이렇게 해둠
        property var itemId: null

        onAccepted: {
            if(fileMode === FileDialog.OpenFiles) {
                for (let i = 0; i < selectedFiles.length; ++i) {
                    core.itemManager.createFile(root.currentTab.folderId, selectedFiles[i])
                }
            }
            else if(fileMode === FileDialog.SaveFile && itemId !== null) {
                core.itemManager.exportFile(itemId, selectedFile)
            }
        }
    }

    AnemoneoToast {
        id: toast
    }
}
