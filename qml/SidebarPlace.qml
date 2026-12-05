import QtQuick
import Anemoneo

Item {
    id: place

    property string icon: ""
    property string label: ""
    property var folderId
    property bool current: false
    property bool acceptsDrop: false

    signal activated()
    signal dragEntered()
    signal dragExited()
    signal itemDropped(var itemIds)

    implicitHeight: 36
    height: 36
    activeFocusOnTab: true

    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: place.activated()

    function activate() {
        place.activated()
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.ArrowCursor
    }

    TapHandler {
        onTapped: place.activate()
    }

    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            place.activate()
            event.accepted = true
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: placeDrop.containsDrag && place.acceptsDrop ? Qt.alpha(Theme.primaryColor, 0.18)
             : place.current ? Qt.alpha(Theme.textColorPrimary, 0.08)
             : hover.hovered ? Qt.alpha(Theme.textColorPrimary, 0.05)
             : "transparent"
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: 8
        color: "transparent"
        border.width: place.activeFocus ? 1 : 0
        border.color: Qt.alpha(Theme.textColorPrimary, 0.35)
    }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: place.icon
            font.family: "Icons"
            font.pixelSize: 16
            color: Theme.iconColor
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: place.label
            font.pixelSize: 14
            color: Theme.textColorPrimary
        }
    }

    DropArea {
        id: placeDrop
        anchors.fill: parent
        keys: ["items"]

        onEntered: (drag) => {
            place.dragEntered()
            drag.accepted = place.acceptsDrop
        }
        onExited: place.dragExited()
        onPositionChanged: (drag) => {
            drag.accepted = place.acceptsDrop
        }
        onDropped: (drop) => {
            const ids = drop.source ? drop.source.itemIds : []
            if (!place.acceptsDrop || !ids || ids.length === 0) {
                drop.accepted = false
                return
            }
            place.itemDropped(ids)
            drop.accept(Qt.MoveAction)
        }
    }
}
