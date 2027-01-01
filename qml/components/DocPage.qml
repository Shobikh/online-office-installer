import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root

    property string text
    property bool markdown: true

    anchors.fill: parent
    anchors.leftMargin: 20
    anchors.rightMargin: 20
    Layout.fillWidth: true
    Layout.fillHeight: true
    radius: 8
    color: "#F8F9FB"
    border.color: "#D7DCE3"
    border.width: 1
    clip: true

    ScrollView {
        anchors.fill: parent
        anchors.margins: 12
        ScrollBar.horizontal.policy: ScrollBar.AsNeeded
        ScrollBar.vertical.policy: ScrollBar.AsNeeded

        TextArea {
            readOnly: true
            selectByMouse: true
            textFormat: root.markdown ? TextEdit.RichText : TextEdit.PlainText
            wrapMode: TextEdit.Wrap
            text: root.text
            color: "#1F2937"
            selectionColor: "#FDECE7"
            selectedTextColor: "#1F2937"
            onLinkActivated: (link) => Qt.openUrlExternally(link)
            font.family: Qt.platform.os === "windows" ? "Consolas" : "monospace"
            font.pixelSize: 12
            padding: 0
            background: Item {}
        }
    }
}