import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root

    property alias officeInstallButton: officeInstallButton
    property alias helpDocMouseArea: helpDocMouseArea
    property string pcName: "PC NAME"
    property string osName: "OS VERSION"
    property string appVersion: "App Version"

    width: 242
    height: 956
    color: "#ffffff"

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 30
        anchors.bottomMargin: 22
        spacing: 28

        Rectangle {
            color: "#ffffff"
            Layout.preferredWidth: 175
            Layout.preferredHeight: 40
            Layout.alignment: Qt.AlignLeft | Qt.AlignTop
            Layout.fillWidth: true

            RowLayout {
                anchors.fill: parent
                spacing: 12

                Image {
                    source: "../../resources/assets/365-logo.png"
                    Layout.preferredHeight: 40
                    Layout.preferredWidth: 36
                    Layout.fillHeight: false
                    Layout.fillWidth: false
                    fillMode: Image.PreserveAspectFit
                }

                ColumnLayout {
                    spacing: 0

                    Text {
                        text: ("Office Deployment")
                        font.letterSpacing: 0
                        font.pixelSize: 14
                        font.wordSpacing: 0
                        font.weight: Font.DemiBold
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                    }

                    Text {
                        color: "#747c8b"
                        text: ("Wrapper")
                        font.pixelSize: 10
                        font.weight: Font.Medium
                    }
                }
            }
        }

        Rectangle {
            color: "#ffffff"
            Layout.preferredHeight: 177
            Layout.alignment: Qt.AlignLeft | Qt.AlignTop
            Layout.fillWidth: true
            Layout.fillHeight: false

            ColumnLayout {
                anchors.fill: parent
                spacing: 8

                Button {
                    id: officeInstallButton
                    checkable: true
                    autoExclusive: true
                    checked: true
                    hoverEnabled: true
                    text: ("Office Installation")
                    Layout.alignment: Qt.AlignTop
                    Layout.preferredHeight: 46
                    Layout.fillWidth: true

                    background: Rectangle {
                        color: officeInstallButton.checked ? "#FDECE7" : (officeInstallButton.hovered ? "#F5F6F8" : "#FFFFFF")
                        radius: 8
                    }

                    contentItem: RowLayout {
                        anchors.fill: parent
                        spacing: 12

                        Image {
                            source: "../../resources/assets/download.png"
                            Layout.leftMargin: 12
                            Layout.preferredHeight: 20
                            Layout.preferredWidth: 20
                            Layout.fillHeight: false
                            Layout.fillWidth: false
                            fillMode: Image.PreserveAspectFit
                        }

                        Text {
                            text: officeInstallButton.text
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            Layout.fillHeight: false
                            Layout.fillWidth: true
                        }
                    }
                }
            }
        }

        Rectangle {
            color: "#ffffff"
            Layout.fillHeight: true
        }

        Rectangle {
            color: "#ffffff"
            Layout.preferredHeight: 70
            Layout.fillWidth: true
            Layout.fillHeight: false

            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                anchors.topMargin: 16
                anchors.bottomMargin: 16
                spacing: 6

                RowLayout {
                    spacing: 8
                    Layout.fillHeight: true
                    Layout.fillWidth: true

                    Image {
                        source: "../../resources/assets/win10.png"
                        Layout.preferredHeight: 16
                        Layout.preferredWidth: 16
                        Layout.fillHeight: false
                        Layout.fillWidth: false
                        fillMode: Image.PreserveAspectFit
                    }

                    Text {
                        text: root.pcName
                        font.pixelSize: 12
                        Layout.fillHeight: false
                        Layout.fillWidth: false
                    }
                }

                Text {
                    text: root.osName
                    font.pixelSize: 12
                }
            }
        }

        Rectangle {
            color: "#ffffff"
            Layout.preferredHeight: 18
            Layout.fillWidth: true
            Layout.fillHeight: false

            RowLayout {
                anchors.fill: parent
                spacing: 10

                Image {
                    source: "../../resources/assets/help.png"
                    fillMode: Image.PreserveAspectFit
                    Layout.preferredWidth: 16
                    Layout.preferredHeight: 16
                    Layout.leftMargin: 0
                    Layout.fillWidth: false
                    Layout.fillHeight: false
                }

                Text {
                    id: helpDocText
                    text: ("Help & Documentation")
                    font.pixelSize: 12
                    font.weight: Font.Normal
                    Layout.fillWidth: true
                    Layout.fillHeight: false
                    color: helpDocMouseArea.containsMouse ? "#D94D25" : "black"

                    MouseArea {
                        id: helpDocMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            }
        }

        Rectangle {
            color: "#ffffff"
            Layout.preferredHeight: 15
            Layout.fillWidth: true
            Layout.fillHeight: false

            Text {
                text: "Version " + root.appVersion
                font.pixelSize: 12
            }
        }
    }
}
