import QtQuick
import QtQuick.Controls.Basic
import Anemoneo

LoginPageBase {
    doorIconGlyph: Icons.door
    inactiveUsers: QmlInactiveUserListModel {}
    // 0: First launch (only one session and first time logging in)
    // 1: First login for a new session while other sessions exist
    // 2: Re-login
    launchType: core.users().length === 0
        ? (core.settings.instanceUrl().length === 0 ? 0 : 2)
        : (core.settings.instanceUrl().length === 0 ? 1 : 2)
    onLoginClicked: (instanceUrl, email, password) => {
        core.handleLogin(instanceUrl, email, password)
    }
    onRegisterClicked: {
        StackView.view.push("RegisterPage.qml")
    }
    onSwitchUserClicked: (localId) => {
        core.switchUser(localId)
        StackView.view.pop()
    }
}