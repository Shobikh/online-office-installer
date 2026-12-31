import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: delegateRoot
    
    required property var model
    required property string name
    required property string icon
    required property bool selected
    required property bool available

    color: "#f8f9fb"
    opacity: available ? 1.0 : 0.4
    Layout.fillHeight: true
    Layout.fillWidth: true

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 9

        Image {
            source: "../../resources/assets/" + delegateRoot.icon + ".png"
            fillMode: Image.PreserveAspectFit
            Layout.preferredHeight: 27
            Layout.preferredWidth: 27
        }

        Text {
            text: delegateRoot.name
            font.pixelSize: 12
            Layout.fillWidth: true
        }

        Switch {
            id: productSwitch
            enabled: delegateRoot.available
            checked: delegateRoot.selected
            onToggled: delegateRoot.model.selected = checked
            display: AbstractButton.IconOnly        
            Layout.preferredHeight: 18
            Layout.preferredWidth: 30
            indicator: Rectangle {
                color: productSwitch.checked ? "#D94D25" : "#CBD1DA"
                radius: 12
                implicitWidth: 30
                implicitHeight: 18
                Rectangle {
                    x: productSwitch.checked ? parent.width - width - 3 : 3
                    width: 12
                    height: 12
                    color: "#ffffff"
                    radius: 10
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }                
        }
    }
}