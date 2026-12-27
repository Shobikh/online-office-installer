import QtQuick
import QtQuick.Layouts
import 'components'
import 'views'

Rectangle {
    property alias sidebar: sidebar
    property alias installerForm: installerForm

    width: 1440
    height: 956

    RowLayout {
        anchors.fill: parent
        spacing: 0

        SidebarForm {
            id: sidebar
            Layout.preferredWidth: 242
            Layout.fillHeight: true
        }

        OfficeInstallerForm {
            id: installerForm

            Layout.fillHeight: true
            Layout.fillWidth: true
        }
    }
}


