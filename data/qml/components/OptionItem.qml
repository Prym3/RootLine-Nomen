import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Theme 1.0

AbstractButton {
    id: control
    hoverEnabled: true
    property string title: "Option"
    property string description: "Description"
    property string iconSymbol: "📄"
    checkable: true
    Layout.fillWidth: true
    Layout.preferredHeight: 80
    padding: 0
    background: Rectangle {
        color: control.checked ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.1) : Theme.bgPrimary
        border.width: 2
        border.color: control.checked ? Theme.primary : (control.hovered ? Theme.border : Theme.border)
        radius: 12
        Behavior on color { ColorAnimation { duration: 200 } }
        Behavior on border.color { ColorAnimation { duration: 200 } }
    }
    contentItem: Item {
        anchors.fill: parent
        RowLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            spacing: 16
        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            width: 40
            height: 40
            radius: 8
            color: control.checked ? Theme.primary : Theme.bgSecondary
            Text {
                anchors.centerIn: parent
                text: control.iconSymbol
                color: control.checked ? "white" : Theme.textMuted
                font.pixelSize: 18
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
            spacing: 4
            Text {
                Layout.alignment: Qt.AlignLeft
                text: control.title
                color: Theme.textPrimary
                font.bold: true
                font.pixelSize: 14
            }
            Text {
                Layout.alignment: Qt.AlignLeft
                Layout.fillWidth: true
                text: control.description
                color: Theme.textMuted
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
        }
    }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.NoButton
    }
}
