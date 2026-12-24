import QtQuick
import 'views'

Window {
    width: 1440
    height: 956

    // minimumHeight: 956
    // maximumHeight: 956
    // minimumWidth: 1440
    // maximumWidth: 1440

    visible: true
    title: "Online Office Installer"

    MainWindow {
        anchors.fill: parent

        installerForm.productModel: backend.productModel
        installerForm.languageModel: backend.languageModel
        installerForm.versionModel: backend.versions
        installerForm.architectureModel: backend.architectures
        installerForm.channelModel: backend.channels

        installerForm.versionComboBox.onActivated: {
            backend.applyVersion(installerForm.versionComboBox.currentIndex)
            installerForm.installationComboBox.currentIndex = 0
        }
    }

    // OfficeInstallerForm {
    //     anchors.fill: parent
    // }
}