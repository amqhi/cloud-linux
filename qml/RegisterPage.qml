import QtQuick
import QtQuick.Controls.Basic
import Anemoneo

RegisterPageBase {
    doorIconGlyph: Icons.door
    onRegisterClicked: (instanceUrl, name, email, password) => {
        core.handleRegister(instanceUrl, name, email, password)
    }
    onLoginClicked: {
        // 로그인 페이지로 돌아감
        StackView.view.pop()
    }
}