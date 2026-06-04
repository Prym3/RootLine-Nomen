import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Theme 1.0

Dialog {
    id: dialog
    property var filePaths: []
    property int fileCount: filePaths.length
    signal modeSelected(string mode, var files)
    signal quickAction(string action, var files, var params)
    modal: true
    anchors.centerIn: parent
    width: 600
    height: Math.min(700, parent ? parent.height - 100 : 700)
    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 300 }
        NumberAnimation { property: "scale"; from: 0.95; to: 1; duration: 300; easing.type: Easing.OutQuad }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 150 }
    }
    background: Rectangle {
        color: Theme.bgPrimary
        radius: 16
        border.width: 1
        border.color: Theme.border
    }
    header: Item {
        height: 70
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 5
            Text {
                text: "⚡ RootLine Nomen"
                font.pixelSize: 22
                font.bold: true
                color: Theme.textPrimary
            }
            Text {
                text: fileCount === 1 ? "1 file selected" : fileCount + " files selected"
                font.pixelSize: 13
                color: Theme.textMuted
            }
        }
    }
    contentItem: Flickable {
        contentHeight: mainContent.height
        clip: true
        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
        }
        ColumnLayout {
            id: mainContent
            width: parent.width
            spacing: 15
            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                spacing: 10
                Text {
                    text: "⚡ Quick Actions"
                    font.pixelSize: 14
                    font.bold: true
                    color: Theme.textPrimary
                }
                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    rowSpacing: 8
                    columnSpacing: 8
                    QuickActionButton {
                        Layout.fillWidth: true
                        title: "Number 1-2-3"
                        description: "Rename as 1, 2, 3..."
                        iconText: "🔢"
                        onClicked: {
                            dialog.quickAction("number_123", dialog.filePaths, {})
                            dialog.close()
                        }
                    }
                    QuickActionButton {
                        Layout.fillWidth: true
                        title: "Add Prefix"
                        description: "File_OriginalName"
                        iconText: "📝"
                        onClicked: {
                            dialog.quickAction("add_prefix", dialog.filePaths, {})
                            dialog.close()
                        }
                    }
                    QuickActionButton {
                        Layout.fillWidth: true
                        title: "Add Suffix"
                        description: "OriginalName_New"
                        iconText: "✍️"
                        onClicked: {
                            dialog.quickAction("add_suffix", dialog.filePaths, {})
                            dialog.close()
                        }
                    }
                    QuickActionButton {
                        Layout.fillWidth: true
                        title: "Organize"
                        description: "Folder numbering"
                        iconText: "📁"
                        onClicked: {
                            dialog.quickAction("organize_folder", dialog.filePaths, {})
                            dialog.close()
                        }
                    }
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                height: 1
                color: Theme.border
            }
            Text {
                Layout.leftMargin: 20
                text: "Advanced Options"
                font.pixelSize: 12
                color: Theme.textMuted
            }
            ExpandableSection {
                Layout.fillWidth: true
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                title: "🔢 Custom Numbering"
                content: ColumnLayout {
                    spacing: 12
                    RowLayout {
                        spacing: 10
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text {
                                text: "Start Number"
                                font.pixelSize: 11
                                color: Theme.textMuted
                            }
                            TextField {
                                id: startNum
                                Layout.fillWidth: true
                                text: "1"
                                placeholderText: "1"
                                color: Theme.textPrimary
                                background: Rectangle {
                                    color: Theme.bgSecondary
                                    border.color: Theme.border
                                    radius: 6
                                    implicitHeight: 32
                                }
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text {
                                text: "Padding"
                                font.pixelSize: 11
                                color: Theme.textMuted
                            }
                            TextField {
                                id: padding
                                Layout.fillWidth: true
                                text: "2"
                                placeholderText: "2"
                                color: Theme.textPrimary
                                background: Rectangle {
                                    color: Theme.bgSecondary
                                    border.color: Theme.border
                                    radius: 6
                                    implicitHeight: 32
                                }
                            }
                        }
                    }
                    Button {
                        Layout.fillWidth: true
                        text: "Apply Custom Numbering"
                        onClicked: {
                            dialog.quickAction("custom_number", dialog.filePaths, {
                                start: parseInt(startNum.text) || 1,
                                padding: parseInt(padding.text) || 2
                            })
                            dialog.close()
                        }
                        background: Rectangle {
                            color: parent.hovered ? Theme.primary : Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.1)
                            border.color: Theme.primary
                            radius: 8
                            implicitHeight: 36
                        }
                        contentItem: Text {
                            text: parent.text
                            color: parent.hovered ? "white" : Theme.primary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            font.bold: true
                        }
                    }
                }
            }
            ExpandableSection {
                Layout.fillWidth: true
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                title: "✏️ Text Operations"
                content: ColumnLayout {
                    spacing: 12
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Text {
                            text: "Custom Prefix"
                            font.pixelSize: 11
                            color: Theme.textMuted
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            TextField {
                                id: customPrefix
                                Layout.fillWidth: true
                                placeholderText: "Enter prefix..."
                                color: Theme.textPrimary
                                background: Rectangle {
                                    color: Theme.bgSecondary
                                    border.color: Theme.border
                                    radius: 6
                                    implicitHeight: 32
                                }
                            }
                            Button {
                                text: "Apply"
                                onClicked: {
                                    if (customPrefix.text) {
                                        dialog.quickAction("custom_prefix", dialog.filePaths, {prefix: customPrefix.text})
                                        dialog.close()
                                    }
                                }
                                background: Rectangle {
                                    color: Theme.primary
                                    radius: 6
                                    implicitWidth: 60
                                    implicitHeight: 32
                                }
                                contentItem: Text {
                                    text: parent.text
                                    color: "white"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                            }
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Text {
                            text: "Custom Suffix"
                            font.pixelSize: 11
                            color: Theme.textMuted
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            TextField {
                                id: customSuffix
                                Layout.fillWidth: true
                                placeholderText: "Enter suffix..."
                                color: Theme.textPrimary
                                background: Rectangle {
                                    color: Theme.bgSecondary
                                    border.color: Theme.border
                                    radius: 6
                                    implicitHeight: 32
                                }
                            }
                            Button {
                                text: "Apply"
                                onClicked: {
                                    if (customSuffix.text) {
                                        dialog.quickAction("custom_suffix", dialog.filePaths, {suffix: customSuffix.text})
                                        dialog.close()
                                    }
                                }
                                background: Rectangle {
                                    color: Theme.primary
                                    radius: 6
                                    implicitWidth: 60
                                    implicitHeight: 32
                                }
                                contentItem: Text {
                                    text: parent.text
                                    color: "white"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                            }
                        }
                    }
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 8
                        rowSpacing: 8
                        QuickActionButton {
                            Layout.fillWidth: true
                            title: "UPPERCASE"
                            description: "ALL CAPS"
                            iconText: "🔠"
                            onClicked: {
                                dialog.quickAction("uppercase", dialog.filePaths, {})
                                dialog.close()
                            }
                        }
                        QuickActionButton {
                            Layout.fillWidth: true
                            title: "lowercase"
                            description: "all lowercase"
                            iconText: "🔡"
                            onClicked: {
                                dialog.quickAction("lowercase", dialog.filePaths, {})
                                dialog.close()
                            }
                        }
                    }
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                height: 1
                color: Theme.border
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                spacing: 10
                AbstractButton {
                    id: organizerBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: 60
                    hoverEnabled: true
                    background: Rectangle {
                        color: organizerBtn.hovered ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.1) : Theme.bgSecondary
                        border.width: 2
                        border.color: organizerBtn.hovered ? Theme.primary : Theme.border
                        radius: 10
                        Behavior on color { ColorAnimation { duration: 200 } }
                        Behavior on border.color { ColorAnimation { duration: 200 } }
                    }
                    contentItem: RowLayout {
                        anchors.centerIn: parent
                        spacing: 8
                        Text {
                            text: "📂"
                            font.pixelSize: 20
                        }
                        Text {
                            text: "Open Organizer"
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.textPrimary
                        }
                    }
                    onClicked: {
                        dialog.modeSelected("organizer", dialog.filePaths)
                        dialog.close()
                    }
                }
                AbstractButton {
                    id: renamerBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: 60
                    hoverEnabled: true
                    background: Rectangle {
                        color: renamerBtn.hovered ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.1) : Theme.bgSecondary
                        border.width: 2
                        border.color: renamerBtn.hovered ? Theme.primary : Theme.border
                        radius: 10
                        Behavior on color { ColorAnimation { duration: 200 } }
                        Behavior on border.color { ColorAnimation { duration: 200 } }
                    }
                    contentItem: RowLayout {
                        anchors.centerIn: parent
                        spacing: 8
                        Text {
                            text: "✏️"
                            font.pixelSize: 20
                        }
                        Text {
                            text: "Open Renamer"
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.textPrimary
                        }
                    }
                    onClicked: {
                        dialog.modeSelected("renamer", dialog.filePaths)
                        dialog.close()
                    }
                }
            }
            Item { height: 10 }
        }
    }
    footer: Item {
        height: 50
        Button {
            anchors.centerIn: parent
            text: "Cancel"
            onClicked: dialog.close()
            background: Rectangle {
                color: parent.hovered ? Theme.bgSecondary : "transparent"
                border.width: 1
                border.color: Theme.border
                radius: 8
                implicitWidth: 100
                implicitHeight: 36
            }
            contentItem: Text {
                text: parent.text
                color: Theme.textPrimary
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
    component QuickActionButton: AbstractButton {
        id: quickBtn
        property string title: ""
        property string description: ""
        property string iconText: ""
        Layout.preferredHeight: 60
        hoverEnabled: true
        background: Rectangle {
            color: quickBtn.hovered ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.08) : Theme.bgSecondary
            border.width: 1
            border.color: quickBtn.hovered ? Theme.primary : Theme.border
            radius: 8
            Behavior on color { ColorAnimation { duration: 200 } }
            Behavior on border.color { ColorAnimation { duration: 200 } }
        }
        contentItem: RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10
            Text {
                text: quickBtn.iconText
                font.pixelSize: 20
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    text: quickBtn.title
                    font.pixelSize: 12
                    font.bold: true
                    color: Theme.textPrimary
                }
                Text {
                    text: quickBtn.description
                    font.pixelSize: 10
                    color: Theme.textMuted
                }
            }
        }
    }
    component ExpandableSection: ColumnLayout {
        id: section
        property string title: ""
        property alias content: contentLoader.sourceComponent
        property bool expanded: false
        spacing: 0
        AbstractButton {
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            hoverEnabled: true
            onClicked: section.expanded = !section.expanded
            background: Rectangle {
                color: parent.hovered ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.05) : "transparent"
                border.width: 1
                border.color: Theme.border
                radius: 8
                Behavior on color { ColorAnimation { duration: 200 } }
            }
            contentItem: RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 10
                Text {
                    text: section.title
                    font.pixelSize: 13
                    font.bold: true
                    color: Theme.textPrimary
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: section.expanded ? "▼" : "▶"
                    font.pixelSize: 10
                    color: Theme.textMuted
                    Behavior on rotation { NumberAnimation { duration: 200 } }
                    rotation: section.expanded ? 0 : -90
                }
            }
        }
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: section.expanded ? contentLoader.height + 20 : 0
            clip: true
            visible: height > 0
            Behavior on Layout.preferredHeight {
                NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
            }
            Loader {
                id: contentLoader
                anchors.top: parent.top
                anchors.topMargin: 10
                anchors.left: parent.left
                anchors.right: parent.right
                active: section.expanded
            }
        }
    }
}
