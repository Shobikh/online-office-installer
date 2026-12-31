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
    property alias resetButton: resetButton
    property alias installButton: installButton
    property alias exportButton: exportButton


    width: 1198
    height: 956
    color: "#f5f6f8"

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 36
        anchors.rightMargin: 36
        anchors.topMargin: 30
        anchors.bottomMargin: 22
        spacing: 24

        RowLayout {
            spacing: 12
            Layout.preferredHeight: 64
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignLeft | Qt.AlignTop
            Layout.fillHeight: false

            ColumnLayout {
                spacing: 4
                Layout.fillWidth: true

                Text {
                    text: ("Office Installer")
                    font.pixelSize: 28
                    font.weight: Font.DemiBold
                    Layout.fillWidth: true
                }

                Text {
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
                    opacity: resetButton.hovered ? "0.4" : "1.25"
                }

                contentItem: Text {
                    text: resetButton.text
                    color: "black"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.weight: Font.Medium
                }

                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
                }
            }
        }

        RowLayout {
            visible: true
            spacing: 20
            Layout.preferredHeight: 619
            Layout.fillHeight: false
            Layout.fillWidth: true

            ColumnLayout {
                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                spacing: 16
                Layout.fillWidth: true
                Layout.fillHeight: false

                Rectangle {
                    color: "#ffffff"
                    radius: 12
                    Layout.preferredHeight: 232
                    Layout.fillWidth: true
                    Layout.fillHeight: false

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 22
                        anchors.rightMargin: 22
                        anchors.topMargin: 22
                        anchors.bottomMargin: 22
                        spacing: 16

                        Text {
                            text: ("Deployment Settings")
                            font.pixelSize: 15
                            font.weight: Font.DemiBold
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                        }

                        ColumnLayout {
                            Layout.preferredHeight: 66
                            spacing: 7

                            Text {
                                text: ("Office Version")
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }

                            Rectangle {
                                color: "#ffffff"
                                radius: 6
                                border.color: "#d7dce3"
                                Layout.fillHeight: true
                                Layout.fillWidth: true

                                StyledComboBox {
                                    id: versionComboBox
                                    model: root.versionModel
                                    textRole: "name"
                                    valueRole: "value"
                                    visible: true
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    flat: true
                                }
                            }
                        }

                        RowLayout {
                            spacing: 12
                            Layout.preferredHeight: 66

                            ColumnLayout {
                                Layout.fillWidth: false
                                Layout.preferredWidth: 300
                                Layout.preferredHeight: 66

                                Text {
                                    text: ("Architecture")
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                }

                                Rectangle {
                                    color: "#ffffff"
                                    radius: 6
                                    border.color: "#d7dce3"
                                    Layout.fillHeight: true
                                    Layout.fillWidth: true

                                    StyledComboBox {
                                        id: architectureComboBox
                                        model: root.architectureModel
                                        textRole: "name"
                                        valueRole: "value"
                                        anchors.fill: parent
                                        flat: true
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillHeight: false
                                Layout.preferredHeight: 66
                                Layout.fillWidth: true

                                Text {
                                    text: ("Installation Channel")
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                }

                                Rectangle {
                                    color: "#ffffff"
                                    radius: 6
                                    border.color: "#d7dce3"
                                    Layout.fillHeight: true
                                    Layout.fillWidth: true

                                    StyledComboBox {
                                        id: installationComboBox
                                        model: root.channelModel
                                        textRole: "name"
                                        valueRole: "value"
                                        anchors.fill: parent
                                        flat: true
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    color: "#ffffff"
                    radius: 12
                    Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                    Layout.preferredHeight: 371
                    Layout.fillWidth: true
                    Layout.fillHeight: false

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 22
                        anchors.rightMargin: 22
                        anchors.topMargin: 22
                        anchors.bottomMargin: 22
                        spacing: 14

                        Text {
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
                color: "#ffffff"
                radius: 12
                Layout.preferredWidth: 250
                Layout.preferredHeight: -1
                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    anchors.topMargin: 22
                    anchors.bottomMargin: 12
                    spacing: 16

                    Text {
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

                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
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
                    opacity: exportButton.hovered ? "0.4" : "1.25"
                }

                contentItem: Text {
                    text: exportButton.text
                    color: "black"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.weight: Font.Medium
                }

                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
                }
            }
        }
    }
}
