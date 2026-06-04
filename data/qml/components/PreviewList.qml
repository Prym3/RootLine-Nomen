import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Basic
import Theme 1.0

Rectangle {
    id: root
    property var previewData: []
    property bool isRenamer: false
    property string statusText: "No Preview Available"
    color: Theme.bgSecondary
    radius: 12
    border.width: 1
    border.color: Theme.border
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16
        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Preview"
                font.pixelSize: 18
                font.bold: true
                color: Theme.textPrimary
            }
            Item { Layout.fillWidth: true }
        }
        ListView {
            id: listView
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: root.previewData
            spacing: 8
            Layout.rightMargin: scrollBar.visible ? scrollBar.width : 0
            add: Transition {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 450 }
            }
            remove: Transition {
                NumberAnimation { property: "opacity"; to: 0; duration: 450 }
            }
            displaced: Transition {
                NumberAnimation { properties: "y"; duration: 450; easing.type: Easing.OutQuad }
            }
            populate: Transition {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 450 }
            }

            Text {
                anchors.centerIn: parent
                text: root.statusText
                color: Theme.textMuted
                visible: listView.count === 0
                font.pixelSize: 14
                z: 10
            }
            section.property: "relative_folder"
            section.criteria: ViewSection.FullString
            section.delegate: Rectangle {
                width: ListView.view.width - (scrollBar.visible ? scrollBar.width + 8 : 0)
                height: 32
                color: Theme.bgSecondary
                radius: 6
                opacity: 0
                NumberAnimation on opacity {
                    from: 0
                    to: 1
                    duration: 450
                    running: true
                }
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    Text {
                        text: "📂 " + section
                        font.bold: true
                        font.pixelSize: 12
                        color: Theme.textPrimary
                    }
                }
            }

            delegate: Rectangle {
                width: ListView.view.width - (scrollBar.visible ? scrollBar.width + 8 : 0)
                height: 40
                color: Theme.bgPrimary
                radius: 6
                border.width: 1
                border.color: Theme.border
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 10
                    Text {
                        text: "📄"
                        font.pixelSize: 14
                    }
                    Text {
                        text: modelData.original_name || ""
                        color: Theme.textSecondary
                        font.pixelSize: 13
                        elide: Text.ElideMiddle
                        Layout.preferredWidth: parent.width * 0.4
                    }
                    Text {
                        text: "→"
                        color: Theme.textMuted
                        font.pixelSize: 14
                    }
                    Text {
                        text: modelData.new_name || ""
                        color: Theme.success
                        font.bold: true
                        font.pixelSize: 13
                        elide: Text.ElideMiddle
                        Layout.fillWidth: true
                    }
                    Rectangle {
                        visible: modelData.is_placeholder === true
                        color: Qt.rgba(Theme.warning.r, Theme.warning.g, Theme.warning.b, 0.2)
                        radius: 4
                        width: badgeText.implicitWidth + 10
                        height: 20
                        Text {
                            id: badgeText
                            anchors.centerIn: parent
                            text: "Placeholder"
                            color: Theme.warning
                            font.pixelSize: 10
                            font.bold: true
                        }
                    }
                }
            }
            ScrollBar.vertical: ScrollBar {
                id: scrollBar
                policy: ScrollBar.AsNeeded
                active: listView.moving || listView.flicking
                contentItem: Rectangle {
                    implicitWidth: 8
                    radius: 4
                    color: scrollBar.pressed ? Theme.textMuted : Qt.rgba(Theme.textMuted.r, Theme.textMuted.g, Theme.textMuted.b, 0.5)
                    Behavior on color { ColorAnimation { duration: 200 } }
                }
                background: Rectangle {
                    implicitWidth: 8
                    color: "transparent"
                }
            }
        }
    }
}
