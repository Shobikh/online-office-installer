import QtQuick
import QtQuick.Controls

ComboBox {
    id: control

    implicitHeight: 44
    leftPadding: 16
    rightPadding: 40
    font.pixelSize: 13

    readonly property color textColor: "#1F2937"
    readonly property color mutedColor: "#9CA3AF"
    readonly property color borderColor: "#D9DEE5"
    readonly property color accentColor: "#D94D25"
    readonly property color accentSoft: "#FDECE7"

    background: Rectangle {
        radius: 6
        color: control.enabled ? "#FFFFFF" : "#F3F4F6"
        border.width: 1
        border.color: (control.visualFocus || control.popup.visible) ? control.accentColor
                    : control.hovered ? "#B8C0CC" : control.borderColor
    }

    contentItem: Text {
        text: control.displayText
        font: control.font
        color: control.enabled ? control.textColor : control.mutedColor
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    indicator: Canvas {
        x: control.width - width - 16
        y: (control.height - height) / 2
        width: 12
        height: 8
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.lineWidth = 1.8
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.strokeStyle = "#6B7280"
            ctx.beginPath()
            ctx.moveTo(1, 1.5)
            ctx.lineTo(6, 6.5)
            ctx.lineTo(11, 1.5)
            ctx.stroke()
        }
    }

    delegate: ItemDelegate {
        id: item
        required property var model
        required property int index

        width: ListView.view ? ListView.view.width : control.width
        height: 36
        highlighted: control.highlightedIndex === index

        contentItem: Text {
            text: item.model[control.textRole]
            font: control.font
            color: item.highlighted ? control.accentColor : control.textColor
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            leftPadding: 4
        }
        background: Rectangle {
            radius: 6
            color: item.highlighted ? control.accentSoft : "transparent"
        }
    }

    popup: Popup {
        y: control.height + 4
        width: control.width
        padding: 6
        implicitHeight: Math.min(contentItem.implicitHeight + topPadding + bottomPadding, 320)

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.popup.visible ? control.delegateModel : null
            currentIndex: control.highlightedIndex
            ScrollBar.vertical: ScrollBar {}
        }

        background: Rectangle {
            radius: 8
            color: "#FFFFFF"
            border.width: 1
            border.color: control.borderColor
        }
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
}
