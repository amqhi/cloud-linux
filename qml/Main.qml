import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Anemoneo


ApplicationWindow {
    id: window
    width: 800
    height: 480
    minimumWidth: 200
    minimumHeight: 250
    visible: true
    title: qsTr("Cloud")
    color: Theme.backgroundColor

    FontLoader {
        id: icons
        source: "../fonts/Icons.ttf"
    }

    Connections {
        target: notifier

        function onNotify(code) {
            switch (code) {
                case EventCode.LOGIN_REQUIRED:
                    usersWindow.activeUser = core.selectedUser()
                    usersWindow.inactiveUsers.reload()
                case EventCode.RE_LOGIN_REQUIRED:
                    stackView.push("LoginPage.qml")
                    break
                case EventCode.USER_SWITCHED:
                    usersWindow.activeUser = core.selectedUser()
                    usersWindow.inactiveUsers.reload()
                    break
                case EventCode.LOGIN_SUCCESS:
                    if (stackView.depth > 1) {
                        stackView.pop()
                    }
                    break
                case EventCode.REGISTER_SUCCESS:
                    if (stackView.depth > 1) {
                        stackView.pop()
                    }
                    break
                default:
                    console.log("Code:", code)
                    break

            }
        }

        function onNotifyString(code, data) {

        }

        function onNotifyJson(code, jsonData) {

        }
    }

    StackView {
        id: stackView
        anchors.fill: parent
        initialItem: "MainPage.qml"
    }

    SettingsWindow {
        id: settingsWindow
    }

    UsersWindow {
        id: usersWindow
        activeUser: core.selectedUser()
        // 맨위에 선택된 유저 띄우고 그 밑에 다른 유저들 띄워야 되니까 inactive 목록인거임
        inactiveUsers: QmlInactiveUserListModel {}
        onAddUserClicked: {
            core.addUser()
            usersWindow.close()
        }
        onUserClicked: (localId) => {
            core.switchUser(localId)
            usersWindow.close()
        }
    }

    ConfirmationWindow {
        id: confirmationWindow
    }

}
