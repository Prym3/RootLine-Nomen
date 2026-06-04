import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Theme 1.0

CheckBox {
    id: control

    property int size: 18
    background: null

    indicator: Rectangle {
        implicitWidth: control.size
        implicitHeight: control.size
        x: control.leftPadding
        y: parent.height / 2 - height / 2
        radius: 4
        color: control.checked ? "#3b82f6" : "transparent"
        border.color: control.checked ? "#3b82f6" : Theme.textMuted
        border.width: 1.5

        Behavior on color { ColorAnimation { duration: 150 } }
        Behavior on border.color { ColorAnimation { duration: 150 } }

        Text {
            anchors.centerIn: parent
            text: "✓" 
            font.pixelSize: 12
            font.bold: true
            color: "white"
            visible: control.checked
            opacity: control.checked ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 150 } }
        }
    }

    contentItem: Text {
        text: control.text
        font: control.font
        opacity: enabled ? 1.0 : 0.3
        color: control.palette.windowText
        verticalAlignment: Text.AlignVCenter
        leftPadding: control.indicator.width + 8
    }
}
