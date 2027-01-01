import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: root

    property string appVersion: ""
    property var licenseText
    property var aboutText
    property var creditsText
    property var howToUseText
    property int currentTab: 0

    modal: true
    anchors.centerIn: Overlay.overlay
    width: Math.min(820, parent ? parent.width - 64 : 820)
    height: Math.min(600, parent ? parent.height - 80 : 600)
    padding: 0
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    onAboutToShow: currentTab = 0

    Overlay.modal: Rectangle {
        color: "#660F172A"
    }

    background: Rectangle {
        color: "white"
        radius: 12
        border.color: "#E4E7EC"
        border.width: 1
    }

    component TabButtonItem: Button {
        property int tabIndex: 0
        implicitHeight: 36
        Layout.preferredWidth: tabLabel.implicitWidth + 28

        background: Rectangle {
            radius: 7
            color: root.currentTab === tabIndex ? "#FDECE7"
                 : hovered ? "#F3F4F6"
                 : "transparent"
        }

        contentItem: Text {
            id: tabLabel
            text: parent.text
            font.pixelSize: 13
            font.weight: root.currentTab === tabIndex ? Font.DemiBold : Font.Medium
            color: root.currentTab === tabIndex ? "#D94D25" : "#4B5563"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        HoverHandler {
            cursorShape: Qt.PointingHandCursor
        }

        onClicked: root.currentTab = tabIndex
    }

    contentItem: ColumnLayout {
        spacing: 0

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 74
            color: "transparent"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 24
                anchors.rightMargin: 20
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "Online Office Installer"
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                        color: "#1F2937"
                    }

                    Text {
                        text: "Version " + root.appVersion
                        font.pixelSize: 12
                        color: "#6B7280"
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 54
            color: "white"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                spacing: 8

                TabButtonItem { text: "About"; tabIndex: 0 }
                TabButtonItem { text: "How to Use"; tabIndex: 1 }
                TabButtonItem { text: "Credits"; tabIndex: 2 }
                TabButtonItem { text: "License"; tabIndex: 3 }
                Item { Layout.fillWidth: true }
            }
        }

        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: root.currentTab

            Item {
                DocPage{ text: backend.readDoc("about")}
            }
            Item {
                DocPage{ text: backend.readDoc("how-to-use")}
            }
            Item {
                DocPage{ text: backend.readDoc("credits")}
            }
            Item {
                DocPage {
                    markdown: false
                    text: backend.readDoc("license")
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 60
            Layout.rightMargin: 20
            spacing: 12

            Item { Layout.fillWidth: true }

            Button {
                id: closeHelpButton
                text: "Close"
                implicitHeight: 38
                implicitWidth: 100

                background: Rectangle {
                    radius: 7
                    color: "#D94D25"
                    opacity: closeHelpButton.hovered ? 0.88 : 1.0
                }

                contentItem: Text {
                    text: closeHelpButton.text
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: "#FFFFFF"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
                }

                onClicked: root.close()
            }
        }
    }
}
