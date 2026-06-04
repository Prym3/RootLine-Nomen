import QtQuick
import QtQuick.Controls 6.2
import QtQuick.Layouts 6.2

Rectangle {
    id: root
    property int currentIndex: 0
    signal indexChanged(int index)
    implicitWidth: 240
    implicitHeight: 40
    color: "#1e293b"
    radius: 20
    border.color: "#334155"
    border.width: 1

    RowLayout {
        anchors.fill: parent
        spacing: 0
        Repeater {
            model: [
                { text: "Organizer", icon: "📦" },
                { text: "Renamer", icon: "📝" }
            ]
            Rectangle {
                id: tabBtn
                Layout.fillHeight: true
                Layout.fillWidth: true
                color: root.currentIndex === index ? "#0ea5e9" : "transparent"
                radius: 19
                Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.OutQuad } }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.indexChanged(index)
                    cursorShape: Qt.PointingHandCursor
                }
                RowLayout {
                    anchors.centerIn: parent
                    spacing: 8
                    Text { text: modelData.icon; font.pixelSize: 16 }
                    Text { 
                        text: modelData.text
                        color: root.currentIndex === index ? "white" : "#94a3b8"
                        font.weight: Font.DemiBold
                        font.pixelSize: 14
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.indexChanged(index)
                }
            }
        }
    }
}
