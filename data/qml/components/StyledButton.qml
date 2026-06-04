import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Theme 1.0

Rectangle {
    id: control
    property string text: "Button"
    property string icon: ""

    property color hoverColor: Theme.bgHover
    property color textColor: Theme.textPrimary
    property bool isPrimary: false
    property bool isSuccess: false
    property bool isWarning: false
    property bool isOutline: false
    signal clicked()
    Layout.preferredHeight: 40
    Layout.preferredWidth: row.implicitWidth + 30
    Layout.minimumWidth: 100
    radius: 8
    color: {
        if (mouseArea.containsMouse && !mouseArea.pressed) return isOutline ? hoverColor : Qt.darker(baseColor, 1.1)
        if (mouseArea.pressed) return Qt.darker(baseColor, 1.2)
        return isOutline ? "transparent" : baseColor
    }
    property color baseColor: {
        if (isPrimary) return Theme.primary
        if (isSuccess) return Theme.success
        if (isWarning) return Theme.warning
        return Theme.bgSecondary
    }
    border.width: isOutline || (!isPrimary && !isSuccess && !isWarning) ? 1 : 0
    border.color: isOutline ? Theme.border : Theme.border
    Behavior on color { ColorAnimation { duration: 150 } }
    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 8
        Text {
            visible: control.icon !== ""
            text: control.icon
            color: control.isOutline ? Theme.textPrimary : "white"
            font.pixelSize: 14
        }
        Text {
            text: control.text
            color: {
                if (control.isOutline) return Theme.textPrimary
                if (control.isPrimary || control.isSuccess || control.isWarning) return "white"
                return Theme.textPrimary
            }
            font.bold: true
            font.pixelSize: 14
        }
    }
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: control.clicked()
    }
}
