import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../components"
import Theme 1.0
import Settings 1.0

Item {
    id: root
    property string selectedFolder: ""
    property var previewData: []
    signal showMessage(string message) 
    Timer {
        id: refreshTimer
        interval: 450
        onTriggered: root.generatePreview()
    }
    function refreshWithAnimation() {
        if (!selectedFolder && !selectedPath) return
        root.previewData = []
        refreshTimer.restart()
    }
    function generatePreview() {
        if (!selectedFolder) return
        var numberingType = "auto"
        if (optCustom.checked) numberingType = "custom"
        if (optOriginal.checked) numberingType = "original"
        var result = bridge.generatePreview(
            selectedFolder,
            numberingType,
            txtPrefix.text,
            "",
            txtSuffix.text,
            chkSubfolders.checked,
            chkMoveRoot.checked,
            txtExtensions.text,
            chkPlaceholder.checked
        )
        if (result && result.success) {
            root.previewData = result.data
        } else {
            console.error("Preview failed: " + (result ? result.error : "Unknown error"))
        }
    }
    function execute() {
        var result = bridge.executeOrganize(root.previewData, false, chkPlaceholder.checked, chkDeleteEmpty.checked)
        if (result && result.success > 0) {
            showMessage("✓ Successfully organized " + result.success + (result.success === 1 ? " file" : " files"))
            generatePreview()
        } else if (result && result.failed > 0) {
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20
        ScrollView {
            Layout.preferredWidth: 400
            Layout.fillHeight: true
            clip: true
            ScrollBar.vertical.policy: ScrollBar.AlwaysOff
            ColumnLayout {
                width: 380
                spacing: 20
                ColumnLayout {
                    spacing: 5
                    Text { 
                        text: "Folder Organizer"
                        font.pixelSize: 24; font.bold: true
                        color: Theme.textPrimary
                    }
                    Text { 
                        text: "Automatically organize files in folders with smart numbering"
                        font.pixelSize: 14
                        color: Theme.textMuted
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }
                ConfigSection {
                    title: "Select Folder"
                    icon: "📂"
                    content: ColumnLayout {
                        spacing: 10
                        Layout.fillWidth: true
                        TextField {
                            Layout.fillWidth: true
                            text: {
                                if (!root.selectedFolder) return ""
                                if (root.selectedFolder.indexOf("|") !== -1) {
                                    var count = root.selectedFolder.split("|").length
                                    return "📂 " + count + " folders selected"
                                }
                                return root.selectedFolder
                            }
                            placeholderText: "Choose a folder to organize..."
                            readOnly: true
                            color: Theme.textPrimary
                            background: Rectangle {
                                color: Theme.bgSecondary
                                radius: 8
                                border.color: Theme.border
                            }
                        }
                        RowLayout {
                            StyledButton {
                                text: "Browse"
                                icon: "📂"
                                isPrimary: true
                                onClicked: {
                                    var path = bridge.selectFolder(root.selectedFolder)
                                    if (path) {
                                        root.selectedFolder = path
                                        root.generatePreview()
                                    }
                                }
                            }
                            StyledButton {
                                text: "Clear"
                                icon: "✕"
                                isOutline: true
                                onClicked: {
                                    root.selectedFolder = ""
                                    root.previewData = []
                                }
                            }
                        }
                    }
                }
                ConfigSection {
                    title: "Numbering Method"
                    icon: "🔢"
                    content: ColumnLayout {
                        spacing: 10
                        Layout.fillWidth: true
                        ButtonGroup { id: numberingGroup }
                        OptionItem {
                            id: optAuto
                            title: "Auto-detect"
                            description: "Extract numbers from folder names"
                            iconSymbol: "✨"
                            checked: Settings.organizerGrouping === "auto"
                            ButtonGroup.group: numberingGroup
                            onToggled: {
                                if (checked) {
                                    Settings.organizerGrouping = "auto"
                                    root.generatePreview()
                                }
                            }
                        }
                        OptionItem {
                            id: optCustom
                            title: "Basic Custom Pattern"
                            description: "Custom prefix, sequential number, suffix"
                            iconSymbol: "🧩"
                            checked: Settings.organizerGrouping === "custom"
                            ButtonGroup.group: numberingGroup
                            onToggled: {
                                if (checked) {
                                    Settings.organizerGrouping = "custom"
                                    root.generatePreview()
                                }
                            }
                        }
                        ColumnLayout {
                            visible: optCustom.checked
                            opacity: optCustom.checked ? 1 : 0
                            Layout.fillWidth: true
                            Layout.leftMargin: 10
                            spacing: 10
                            Behavior on opacity { NumberAnimation { duration: 300 } }
                            Behavior on visible { NumberAnimation { duration: 300 } }
                            Text { text: "Pattern Format: [Prefix][Number][Suffix]"; color: Theme.textMuted; font.pixelSize: 12 }
                            GridLayout {
                                columns: 2
                                rowSpacing: 10
                                columnSpacing: 10
                                Layout.fillWidth: true
                                Text { text: "Prefix"; color: Theme.textPrimary }
                                TextField {
                                    id: txtPrefix
                                    placeholderText: "IMG, Photo..."
                                    Layout.fillWidth: true
                                    onTextChanged: root.generatePreview()
                                    color: Theme.textPrimary
                                    background: Rectangle { color: Theme.bgSecondary; radius: 6; border.color: Theme.border }
                                }
                                Text { text: "Suffix"; color: Theme.textPrimary }
                                TextField {
                                    id: txtSuffix
                                    placeholderText: "_v1, .jpg..."
                                    Layout.fillWidth: true
                                    onTextChanged: root.generatePreview()
                                    color: Theme.textPrimary
                                    background: Rectangle { color: Theme.bgSecondary; radius: 6; border.color: Theme.border }
                                }
                            }
                        }
                        OptionItem {
                            id: optOriginal
                            title: "Keep Original"
                            description: "Preserve folder names with numbering"
                            iconSymbol: "🏷️"
                            checked: Settings.organizerGrouping === "original"
                            ButtonGroup.group: numberingGroup
                            onToggled: {
                                if (checked) {
                                    Settings.organizerGrouping = "original"
                                    root.generatePreview()
                                }
                            }
                        }
                    }
                }
                ConfigSection {
                    title: "Options"
                    icon: "⚙️"
                    content: ColumnLayout {
                        spacing: 15
                        Layout.fillWidth: true
                        DesignedCheckBox {
                            id: chkSubfolders
                            text: "Scan Subdirectories Recursively"
                            checked: true
                            onCheckedChanged: root.generatePreview()
                            palette.windowText: Theme.textPrimary
                        }
                        DesignedCheckBox {
                            id: chkMoveRoot
                            text: "Move Files to Root Folder"
                            checked: true
                            onCheckedChanged: root.generatePreview()
                            palette.windowText: Theme.textPrimary
                        }
                        DesignedCheckBox {
                            id: chkPlaceholder
                            text: "Add Placeholder"
                            checked: Settings.organizerAddPlaceholder
                            onCheckedChanged: {
                                Settings.organizerAddPlaceholder = checked
                                root.generatePreview()
                            }
                            palette.windowText: Theme.textPrimary
                        }
                        DesignedCheckBox {
                            id: chkDeleteEmpty
                            text: "Delete Empty Folders (After)"
                            checked: Settings.organizerDeleteEmpty
                            onCheckedChanged: {
                                Settings.organizerDeleteEmpty = checked
                                root.generatePreview()
                            }
                            palette.windowText: Theme.textPrimary
                        }
                    }
                }
                ConfigSection {
                    title: "File Filters"
                    icon: "🔍"
                    content: ColumnLayout {
                        spacing: 10
                        Layout.fillWidth: true
                        Text { text: "Include File Types"; color: Theme.textPrimary; font.weight: Font.DemiBold }
                        TextField {
                            id: txtExtensions
                            Layout.fillWidth: true
                            placeholderText: "jpg, png, pdf... (empty for all)"
                            onEditingFinished: root.generatePreview()
                            color: Theme.textPrimary
                            background: Rectangle { color: Theme.bgSecondary; radius: 6; border.color: Theme.border }
                        }
                    }
                }
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 20
            RowLayout {
                Text {
                    text: "Preview"
                    font.pixelSize: 20
                    font.bold: true
                    color: Theme.textPrimary
                }
                Item { Layout.fillWidth: true }
                StyledButton {
                    text: "Refresh"
                    icon: "🔄"
                    isOutline: true
                    onClicked: root.refreshWithAnimation()
                }
                StyledButton {
                    text: "Undo"
                    icon: "↩"
                    isOutline: true
                    visible: bridge ? bridge.canUndo : false
                    onClicked: {
                        var result = bridge.undoLastOperation()
                        if (result && result.message) {
                            showMessage(result.message)
                        }
                        root.refreshWithAnimation()
                    }
                }
                StyledButton {
                    text: "Execute"
                    icon: "▶"
                    isSuccess: true
                    onClicked: root.execute()
                }
            }
            PreviewList {
                id: previewList
                Layout.fillWidth: true
                Layout.fillHeight: true
                previewData: root.previewData
                statusText: "Select a folder and configure options to see preview"
            }
        }
    }
}
