import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

CheckBox {
    id: langCheck

    required property var model
    required property string name
    required property bool selected

    text: name
    checked: selected
    onToggled: model.selected = checked
    Layout.fillWidth: true

    indicator: Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 16
        height: 16
        border.color: langCheck.checked ? "#D94D25" : "#C8CED8"
        color: langCheck.checked ? "#D94D25" : "#FFFFFF"

        Text {
            anchors.centerIn: parent
            text: langCheck.checked ? "✓️" : ""
            color: "white"
        }
    }
    
    contentItem: Text {
        text: langCheck.text
        font.pixelSize: 12
        color: "black"
        leftPadding: 19
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }

    HoverHandler {
        cursorShape:Qt.PointingHandCursor
    }
}