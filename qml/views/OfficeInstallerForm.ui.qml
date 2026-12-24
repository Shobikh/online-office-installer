import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Rectangle {
    id: root
    property var productModel
    property var languageModel
    property var channelModel
    property var versionModel
    property var architectureModel

    property alias versionComboBox: versionComboBox
    property alias architectureComboBox: architectureComboBox
    property alias installationComboBox: installationComboBox

    width: 1198
    height: 956
    color: "#f5f6f8"

    ColumnLayout {
        id: columnLayout
        anchors.fill: parent
        anchors.leftMargin: 36
        anchors.rightMargin: 36
        anchors.topMargin: 30
        anchors.bottomMargin: 22
        spacing: 24

        RowLayout {
            id: rowLayout
            spacing: 12
            Layout.preferredHeight: 64
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignLeft | Qt.AlignTop
            Layout.fillHeight: false

            ColumnLayout {
                id: columnLayout1
                spacing: 4
                Layout.fillWidth: true

                Text {
                    id: text1
                    text: ("Office Installer")
                    font.pixelSize: 28
                    font.weight: Font.DemiBold
                    Layout.fillWidth: true
                }

                Text {
                    id: text2
                    text: "Build and Install Your Own Setup"
                    font.pixelSize: 13
                }
            }

            Button {
                id: resetButton
                text: ("Reset to Default")
                background: Rectangle {
                    border.color: "#e4e7ec"
                    implicitHeight: 42
                    implicitWidth: 133
                    radius: 8
                    color: resetButton.down ? "#E4E7EC" : "#FFFFFF"
                }
            }
        }

        RowLayout {
            id: rowLayout1
            visible: true
            spacing: 20
            Layout.preferredHeight: 619
            Layout.fillHeight: false
            Layout.fillWidth: true

            ColumnLayout {
                id: columnLayout2
                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                spacing: 16
                Layout.fillWidth: true
                Layout.fillHeight: false

                Rectangle {
                    id: rectangle2
                    color: "#ffffff"
                    radius: 12
                    Layout.preferredHeight: 232
                    Layout.fillWidth: true
                    Layout.fillHeight: false

                    ColumnLayout {
                        id: columnLayout3
                        anchors.fill: parent
                        anchors.leftMargin: 22
                        anchors.rightMargin: 22
                        anchors.topMargin: 22
                        anchors.bottomMargin: 22
                        spacing: 16

                        Text {
                            id: text5
                            text: ("Deployment Settings")
                            font.pixelSize: 15
                            font.weight: Font.DemiBold
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                        }

                        ColumnLayout {
                            id: columnLayout5
                            Layout.preferredHeight: 66
                            spacing: 7

                            Text {
                                id: text4
                                text: ("Office Version")
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }

                            Rectangle {
                                id: rectangle20
                                color: "#ffffff"
                                radius: 6
                                border.color: "#d7dce3"
                                Layout.fillHeight: true
                                Layout.fillWidth: true

                                ComboBox {
                                    id: versionComboBox
                                    model: root.versionModel
                                    textRole: "name"
                                    valueRole: "value"
                                    visible: true
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 14
                                    hoverEnabled: true
                                    flat: true
                                }
                            }
                        }

                        RowLayout {
                            id: rowLayout2
                            spacing: 12
                            Layout.preferredHeight: 66

                            ColumnLayout {
                                id: columnLayout6
                                Layout.fillWidth: false
                                Layout.preferredWidth: 300
                                Layout.preferredHeight: 66

                                Text {
                                    id: text6
                                    text: ("Architecture")
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                }

                                Rectangle {
                                    id: rectangle21
                                    color: "#ffffff"
                                    radius: 6
                                    border.color: "#d7dce3"
                                    Layout.fillHeight: true
                                    Layout.fillWidth: true

                                    ComboBox {
                                        id: architectureComboBox
                                        model: root.architectureModel
                                        textRole: "name"
                                        valueRole: "value"
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 14
                                        flat: true
                                    }
                                }
                            }

                            ColumnLayout {
                                id: columnLayout7
                                Layout.fillHeight: false
                                Layout.preferredHeight: 66
                                Layout.fillWidth: true

                                Text {
                                    id: text7
                                    text: ("Installation Channel")
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                }

                                Rectangle {
                                    id: rectangle22
                                    color: "#ffffff"
                                    radius: 6
                                    border.color: "#d7dce3"
                                    Layout.fillHeight: true
                                    Layout.fillWidth: true

                                    ComboBox {
                                        id: installationComboBox
                                        model: root.channelModel
                                        textRole: "name"
                                        valueRole: "value"
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 14
                                        flat: true
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    id: rectangle3
                    color: "#ffffff"
                    radius: 12
                    Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                    Layout.preferredHeight: 371
                    Layout.fillWidth: true
                    Layout.fillHeight: false

                    ColumnLayout {
                        id: columnLayout4
                        anchors.fill: parent
                        anchors.leftMargin: 22
                        anchors.rightMargin: 22
                        anchors.topMargin: 22
                        anchors.bottomMargin: 22
                        spacing: 14

                        Text {
                            id: text3
                            text: ("Office Products")
                            font.pixelSize: 15
                            Layout.fillWidth: true
                            font.weight: Font.DemiBold
                            Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                        }

                        GridLayout {
                            id: productGrid
                            Layout.fillHeight: true
                            Layout.fillWidth: true
                            rows: 7
                            columns: 2
                            columnSpacing: 12
                            rowSpacing: 8

                            Repeater {
                                model: root.productModel
                                ProductDelegate {}
                            }
                        }
                    }
                }
            }

            Rectangle {
                id: rectangle1
                color: "#ffffff"
                radius: 12
                Layout.preferredWidth: 250
                Layout.preferredHeight: -1
                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                Layout.fillHeight: true

                ColumnLayout {
                    id: columnLayout8
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    anchors.topMargin: 22
                    anchors.bottomMargin: 12
                    spacing: 16

                    Text {
                        id: text22
                        text: ("Languages")
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                    }

                    ListView {
                        id: languageList
                        Layout.fillHeight: true
                        Layout.fillWidth: true
                        clip: true
                        model: root.languageModel
                        ScrollBar.vertical: ScrollBar {}
                        delegate: LanguageDelegate {
                            width: ListView.view.width
                        }
                    }
                }
            }
        }

        Row {
            id: row
            spacing: 5
            Layout.fillWidth: true
            Layout.fillHeight: true

            Button {
                id: installButton
                text: "Install Office"
                background: Rectangle {
                    border.color: "#D94D25"
                    implicitHeight: 48
                    implicitWidth: 240
                    radius: 8
                    color: installButton.down ? "#D94D25" : "#D94D25"
                    opacity: installButton.hovered ? "0.9" : "1.25"
                }
            }

            Button {
                id: exportButton
                text: "Export Config to XML"
                font.weight: Font.Medium
                background: Rectangle {
                    border.color: "#e4e7ec"
                    implicitHeight: 48
                    implicitWidth: 240
                    radius: 8
                    color: exportButton.down ? "#E4E7EC" : "#FFFFFF"
                }

                contentItem: Text {
                    text: exportButton.text
                    color: "black"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.weight: Font.Medium
                }
            }
        }
    }
}
