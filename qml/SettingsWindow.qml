import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Anemoneo

Window {
    id: root
    width: 400
    height: 300
    title: qsTr("Settings")

    ScrollView {
        anchors.fill: parent
        contentWidth: availableWidth

        ColumnLayout {

            width: parent.width
            spacing: 0
            Layout.alignment: Qt.AlignHCenter

            Text {
                text: qsTr("Account")
            }

            AccountSettings {
                user: core.selectedUser()
                onLogoutClicked: {
                    // TODO: confirmation dialog
                    core.handleLogout()
                }
                onChangePasswordClicked: {
                    // TODO:
                }
                onChangeUsernameClicked: {
                    // TODO:
                }
                onChangeBirthdateClicked: {
                    // TODO:
                }
                onChangeProfilePictureClicked: {
                    // TODO:
                }
            }
            //
            // Rectangle {
            //     width: 300
            //     height: 50
            //     Layout.alignment: Qt.AlignHCenter
            //     color: Theme.surfaceColor
            //     bottomLeftRadius: 8
            //     bottomRightRadius: 8
            //     topLeftRadius: usersView.count > 0 ? 0 : 8
            //     topRightRadius: usersView.count > 0 ? 0 : 8
            //
            //     Text {
            //         anchors.left: parent.left
            //         anchors.leftMargin: 16
            //         anchors.verticalCenter: parent.verticalCenter
            //         text: qsTr("Add User")
            //         color: Theme.textColorPrimary
            //     }
            //
            //     Rectangle {
            //         anchors.fill: parent
            //         topLeftRadius: parent.topLeftRadius
            //         topRightRadius: parent.topRightRadius
            //         bottomLeftRadius: parent.bottomLeftRadius
            //         bottomRightRadius: parent.bottomRightRadius
            //         color: addTap.pressed ? Qt.alpha(Theme.textColorPrimary, 0.16)
            //             : addHover.hovered ? Qt.alpha(Theme.textColorPrimary, 0.08)
            //                 : "transparent"
            //
            //         HoverHandler {
            //             id: addHover
            //             cursorShape: Qt.ArrowCursor
            //         }
            //
            //         TapHandler {
            //             id: addTap
            //             onTapped: addUserClicked()
            //         }
            //     }
            // }

        }
    }
}