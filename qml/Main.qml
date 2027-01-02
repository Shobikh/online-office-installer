import QtQuick
import QtQuick.Dialogs
import QtQuick.Controls
import "components"

Window {
    width: 1440
    height: 956

    visible: true
    title: "Online Office Installer"

    FileDialog {
        id: exportDialog
        title: qsTr("Export Configuration")
        fileMode: FileDialog.SaveFile
        nameFilters: ["XML (*.xml)"]
        defaultSuffix: "xml"
        onAccepted: backend.exportConfig(
            selectedFile,
            mainView.installerForm.versionComboBox.currentValue,
            mainView.installerForm.architectureComboBox.currentValue,
            mainView.installerForm.installationComboBox.currentValue)
    }

    MessageDialog { id: messageDialog; buttons: MessageDialog.Ok }

    HelpDialog {
        id: helpDialog
        appVersion: backend.appVersion
    }
    
    Dialog {
        id: installDialog
        anchors.centerIn: parent
        modal: true
        title: "CAUTION"
        Label {
            text: "Apps that are not selected will not be installed,\nand will be removed if they are already on this PC"
            anchors.leftMargin: 5
            anchors.rightMargin: 5
        }
        standardButtons: Dialog.Ok | Dialog.Cancel

        onAccepted: { backend.startInstall(
            mainView.installerForm.versionComboBox.currentValue,
            mainView.installerForm.architectureComboBox.currentValue,
            mainView.installerForm.installationComboBox.currentValue
        ); console.log("accepted") }

        onRejected: { 
            console.log("Rejected")
            installDialog.close()
        }
    }

    Connections {
        target: backend
        function onExported(path) {
            messageDialog.title = qsTr("Berhasil")
            messageDialog.text = qsTr("Konfigurasi disimpan di:\n%1").arg(path)
            messageDialog.open()
        }
        function onErrorOccurred(message) {
            messageDialog.title = qsTr("Gagal")
            messageDialog.text = message
            messageDialog.open()
        }
        function onInstallLog(line) { console.log(line) }
        function onInstallFinished(ok, message) {
            messageDialog.title = ok ? ("Selesai") : ("Gagal")
            messageDialog.text = message
            messageDialog.open()
        }
    }

    MainWindow {
        id: mainView
        anchors.fill: parent

        sidebar.pcName: backend.pcName
        sidebar.osName: backend.osName
        sidebar.appVersion: backend.appVersion
        sidebar.helpDocMouseArea.onClicked: helpDialog.open()

        installerForm.productModel: backend.productModel
        installerForm.languageModel: backend.languageModel
        installerForm.versionModel: backend.versions
        installerForm.architectureModel: backend.architectures
        installerForm.channelModel: backend.channels

        installerForm.versionComboBox.onActivated: {
            backend.applyVersion(installerForm.versionComboBox.currentIndex)
            installerForm.installationComboBox.currentIndex = backend.defaultChannelIndex
        }
        installerForm.exportButton.onClicked: exportDialog.open()
        installerForm.resetButton.onClicked: {
            backend.resetDefaults()
            installerForm.versionComboBox.currentIndex = 0
            installerForm.architectureComboBox.currentIndex = backend.defaultArchitectureIndex
            installerForm.installationComboBox.currentIndex = backend.defaultChannelIndex
        }

        installerForm.installButton.enabled: !backend.isInstalling
        installerForm.installButton.onClicked: installDialog.open()
    }
}