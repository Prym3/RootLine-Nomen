import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Theme 1.0

Item {
    id: root
    default property alias content: contentLayout.data
    property string title: "Section"
    property string icon: "⚙️"
    Layout.fillWidth: true
    Layout.preferredHeight: contentColumn.implicitHeight + 40
    Rectangle {
        id: bg
        anchors.fill: parent
        color: Theme.bgCard
        radius: 16
        border.color: Theme.border
        border.width: 1
        Behavior on color { ColorAnimation { duration: Theme.duration } }
    }
    /*MultiEffect {
        source: bg
        anchors.fill: bg
        shadowEnabled: true
        shadowColor: "#20000000"
        shadowBlur: 10
        shadowVerticalOffset: 4
    }*/

    ColumnLayout {
        id: contentColumn
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15
        RowLayout {
            spacing: 10
            Rectangle {
                width: 36
                height: 36
                radius: 8
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Theme.primary }
                    GradientStop { position: 1.0; color: Theme.primaryDark }
                }
                Text {
                    anchors.centerIn: parent
                    text: root.icon
                    color: "white"
                    font.pixelSize: 16
                }
            }
            Text {
                text: root.title
                font.pixelSize: 16
                font.bold: true
                color: Theme.textPrimary
            }
        }
        ColumnLayout {
            id: contentLayout
            Layout.fillWidth: true
            spacing: 10
        }
    }
}
