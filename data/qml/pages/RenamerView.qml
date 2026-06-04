import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../components"
import Theme 1.0
import Settings 1.0

Item {
    id: root
    property string selectedPath: ""
    property var previewData: []
    signal showMessage(string message)
    Timer {
        id: refreshTimer
        interval: 450
        onTriggered: root.generatePreview()
    }
    function refreshWithAnimation() {
        if (!selectedPath) return
        root.previewData = []
        refreshTimer.restart()
    }
    function generatePreview() {
        if (!selectedPath) return
        var renamingType = "original"
        if (optNormal.checked) renamingType = "normal"
        if (optDecimal.checked) renamingType = "decimal"
        var result = bridge.generateRenamerPreview(
            selectedPath,
            "",
            1,
            2,
            renamingType,
            txtFirstNumber.text,
            chkPlaceholder.checked,
            "original",
            "none",
            "YYYY-MM-DD",
            ""
        )
        if (result && result.success) {
            root.previewData = result.data
        } else {
            console.error("Renamer preview failed: " + (result ? result.error : "Unknown error"))
        }
    }
    onVisibleChanged: if (visible) generatePreview()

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
                        text: "File Renamer"
                        font.pixelSize: 24; font.bold: true
                        color: Theme.textPrimary
                    }
                    Text { 
                        text: "Rename individual files with simple numbering patterns"
                        font.pixelSize: 14
                        color: Theme.textMuted
                        wrapMode: Text.WordWrap
                    }
                }
                ConfigSection {
                    title: "Select Files"
                    icon: "📄"
                    content: ColumnLayout {
                        spacing: 10
                        Layout.fillWidth: true
                        TextField {
                            Layout.fillWidth: true
                            text: {
                                if (!root.selectedPath) return ""
                                var count = root.selectedPath.split("|").length
                                return count + (count === 1 ? " file selected" : " files selected")
                            }
                            placeholderText: "No files selected"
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
                                text: "Browse Files"
                                icon: "📂"
                                isPrimary: true
                                onClicked: {
                                    var path = bridge.selectFiles(root.selectedPath)
                                    if (path) {
                                        root.selectedPath = path
                                        root.generatePreview()
                                    }
                                }
                            }
                            StyledButton {
                                text: "Clear"
                                icon: "✕"
                                isOutline: true
                                onClicked: {
                                    root.selectedPath = ""
                                    root.previewData = []
                                }
                            }
                        }
                    }
                }
                ConfigSection {
                    title: "Rename Settings"
                    icon: "✏️"
                    content: ColumnLayout {
                        spacing: 10
                        Layout.fillWidth: true
                        ButtonGroup { id: namingGroup }
                        OptionItem {
                            id: optOriginal
                            title: "Keep Original Names"
                            description: "Preserve original file names"
                            iconSymbol: "📄"
                            checked: Settings.renamerMode === "original"
                            ButtonGroup.group: namingGroup
                            onToggled: {
                                if (checked) {
                                    Settings.renamerMode = "original"
                                    root.generatePreview()
                                }
                            }
                        }
                        OptionItem {
                            id: optNormal
                            title: "Normal Numbering"
                            description: "1, 2, 3, 4..."
                            iconSymbol: "🔢"
                            checked: Settings.renamerMode === "normal"
                            ButtonGroup.group: namingGroup
                            onToggled: {
                                if (checked) {
                                    Settings.renamerMode = "normal"
                                    root.generatePreview()
                                }
                            }
                        }
                        OptionItem {
                            id: optDecimal
                            title: "Custom Decimal Numbering"
                            description: "First number/letter + auto-generated second"
                            iconSymbol: "🔤"
                            checked: Settings.renamerMode === "decimal"
                            ButtonGroup.group: namingGroup
                            onToggled: {
                                if (checked) {
                                    Settings.renamerMode = "decimal"
                                    root.generatePreview()
                                }
                            }
                        }
                        ColumnLayout {
                            visible: optDecimal.checked
                            opacity: optDecimal.checked ? 1 : 0
                            Layout.fillWidth: true
                            Layout.leftMargin: 10
                            spacing: 10
                            Behavior on opacity { NumberAnimation { duration: 300 } }
                            Text { text: "First Number/Letter"; color: Theme.textPrimary }
                            TextField {
                                id: txtFirstNumber
                                text: Settings.renamerFirstNumber
                                placeholderText: "1, 2, A, B..."
                                Layout.fillWidth: true
                                onTextChanged: {
                                    Settings.renamerFirstNumber = text
                                    root.generatePreview()
                                }
                                color: Theme.textPrimary
                                background: Rectangle { color: Theme.bgSecondary; radius: 6; border.color: Theme.border }
                            }
                            DesignedCheckBox {
                                id: chkAutoIncrement
                                text: "Auto Incremental"
                                checked: Settings.renamerUseGlobalCounter
                                onCheckedChanged: {
                                    Settings.renamerUseGlobalCounter = checked
                                }
                                palette.windowText: Theme.textPrimary
                            }
                        }
                        DesignedCheckBox {
                            id: chkPlaceholder
                            text: "Add Placeholder"
                            checked: Settings.renamerAddPlaceholder
                            onCheckedChanged: {
                                Settings.renamerAddPlaceholder = checked
                                root.generatePreview()
                            }
                            palette.windowText: Theme.textPrimary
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
                        if (result) {
                            if (result.restored_paths && result.restored_paths.length > 0) {
                                root.selectedPath = result.restored_paths.join("|")
                            }
                            if (result.message) {
                                showMessage(result.message)
                            }
                        }
                        root.refreshWithAnimation()
                    }
                }
                StyledButton {
                    text: "Execute"
                    icon: "▶"
                    isSuccess: true
                    onClicked: {
                        var result = bridge.executeRename(root.previewData, false, chkPlaceholder.checked)
                        if (result && result.success > 0) {
                            if (result.new_paths && result.new_paths.length > 0) {
                                root.selectedPath = result.new_paths.join("|")
                            }
                            showMessage("✓ Successfully renamed " + result.success + (result.success === 1 ? " file" : " files"))
                            if (chkAutoIncrement.checked) {
                                var currentVal = txtFirstNumber.text
                                var nextVal = bridge.incrementValue(currentVal)
                                txtFirstNumber.text = nextVal
                                bridge.lastIncrementalValue = nextVal
                            }
                            generatePreview()
                        }
                    }
                }
            }
            PreviewList {
                id: previewList
                Layout.fillWidth: true
                Layout.fillHeight: true
                previewData: root.previewData
                isRenamer: true
                statusText: "Select files to rename"
            }
        }
    }
}
