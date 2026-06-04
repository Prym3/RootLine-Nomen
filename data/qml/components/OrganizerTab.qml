import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Theme 1.0
import Settings 1.0
import "../components"

Item {
    id: root
    property string initialFolder: ""
    property var previewData: []
    Timer {
        id: refreshTimer
        interval: 450
        onTriggered: root.generatePreview()
    }
    function refreshWithAnimation() {
        if (!selectedFolder) return
        previewData = []
        refreshTimer.restart()
    }
    signal showMessage(string message)
    signal close()
    onInitialFolderChanged: {
        if (initialFolder) {
            selectedFolder = initialFolder
            Qt.callLater(generatePreview)
        }
    }

    Component.onCompleted: {
        if (initialFolder) {
            selectedFolder = initialFolder
            Qt.callLater(generatePreview)
        }
    }
    property string selectedFolder: ""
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
            previewData = result.data
        } else {
            showMessage("✗ Preview failed: " + (result ? result.error : "Unknown error"))
        }
    }
    function execute() {
        var result = bridge.executeOrganize(previewData, false, chkPlaceholder.checked, chkDeleteEmpty.checked)
        if (result && result.success > 0) {
            showMessage("✓ Successfully organized " + result.success + " file(s)")
            close()
        } else {
            showMessage("✗ Organization failed")
        }
    }
    RowLayout {
        anchors.fill: parent
        spacing: 15
        Flickable {
            Layout.preferredWidth: parent.width * 0.45
            Layout.fillHeight: true
            contentHeight: configColumn.height
            clip: true
            ScrollBar.vertical: ScrollBar { visible: false }
            ColumnLayout {
                id: configColumn
                width: parent.width - 20
                spacing: 15
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "📂 Select Folder"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.textPrimary
                    }
                    TextField {
                        Layout.fillWidth: true
                        text: {
                            if (!selectedFolder) return ""
                            if (selectedFolder.indexOf("|") !== -1) {
                                var count = selectedFolder.split("|").length
                                return "📂 " + count + " folders selected"
                            }
                            return selectedFolder
                        }
                        placeholderText: "Choose a folder..."
                        readOnly: true
                        color: Theme.textPrimary
                        background: Rectangle {
                            color: Theme.bgSecondary
                            radius: 6
                            border.color: Theme.border
                            implicitHeight: 36
                        }
                    }
                    RowLayout {
                        spacing: 8
                        Button {
                            text: "Browse"
                            onClicked: {
                                var currentDir = selectedFolder
                                if (currentDir.indexOf("|") !== -1) {
                                    currentDir = currentDir.split("|")[0]
                                }
                                var path = bridge.selectFolder(currentDir)
                                if (path) {
                                    selectedFolder = path
                                    generatePreview()
                                }
                            }
                            background: Rectangle {
                                color: Theme.primary
                                radius: 6
                                implicitHeight: 36
                                implicitWidth: 80
                            }
                            contentItem: Text {
                                text: parent.text
                                color: "white"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.bold: true
                            }
                        }
                        Button {
                            text: "+ Add Folder"
                            onClicked: {
                                var currentDir = selectedFolder
                                if (currentDir.indexOf("|") !== -1) {
                                    currentDir = currentDir.split("|")[0]
                                }
                                var path = bridge.selectFolder(currentDir)
                                if (path) {
                                    if (!selectedFolder) {
                                        selectedFolder = path
                                    } else {
                                        var existingPaths = selectedFolder.split("|")
                                        if (existingPaths.indexOf(path) === -1) {
                                            existingPaths.push(path)
                                            selectedFolder = existingPaths.join("|")
                                        }
                                    }
                                    generatePreview()
                                }
                            }
                            background: Rectangle {
                                color: "transparent"
                                border.width: 1
                                border.color: Theme.primary
                                radius: 6
                                implicitHeight: 36
                                implicitWidth: 90
                            }
                            contentItem: Text {
                                text: parent.text
                                color: Theme.primary
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.bold: true
                            }
                        }
                        Button {
                            text: "Clear"
                            onClicked: {
                                selectedFolder = ""
                                previewData = []
                            }
                            background: Rectangle {
                                color: "transparent"
                                border.width: 1
                                border.color: Theme.border
                                radius: 6
                                implicitHeight: 36
                                implicitWidth: 70
                            }
                            contentItem: Text {
                                text: parent.text
                                color: Theme.textPrimary
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.border }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "🔢 Numbering Method"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.textPrimary
                    }
                    ButtonGroup { id: numberingGroup }
                    DesignedRadioButton {
                        id: optAuto
                        text: "Auto-detect from folder names"
                        checked: Settings.organizerGrouping === "auto"
                        ButtonGroup.group: numberingGroup
                        onToggled: {
                            if (checked) {
                                Settings.organizerGrouping = "auto"
                                generatePreview()
                            }
                        }
                        palette.windowText: Theme.textPrimary
                    }
                    DesignedRadioButton {
                        id: optCustom
                        text: "Custom pattern"
                        checked: Settings.organizerGrouping === "custom"
                        ButtonGroup.group: numberingGroup
                        onToggled: {
                            if (checked) {
                                Settings.organizerGrouping = "custom"
                                generatePreview()
                            }
                        }
                        palette.windowText: Theme.textPrimary
                    }
                    ColumnLayout {
                        visible: optCustom.checked
                        opacity: optCustom.checked ? 1 : 0
                        Layout.fillWidth: true
                        Layout.leftMargin: 25
                        spacing: 8
                        Behavior on opacity { NumberAnimation { duration: 300 } }
                        GridLayout {
                            columns: 2
                            rowSpacing: 8
                            columnSpacing: 8
                            Layout.fillWidth: true
                            Text { text: "Prefix:"; color: Theme.textPrimary; font.pixelSize: 11 }
                            TextField {
                                id: txtPrefix
                                Layout.fillWidth: true
                                placeholderText: "IMG, Photo..."
                                onTextChanged: if (optCustom.checked) generatePreview()
                                color: Theme.textPrimary
                                background: Rectangle {
                                    color: Theme.bgSecondary
                                    radius: 6
                                    border.color: Theme.border
                                    implicitHeight: 32
                                }
                            }
                            Text { text: "Suffix:"; color: Theme.textPrimary; font.pixelSize: 11 }
                            TextField {
                                id: txtSuffix
                                Layout.fillWidth: true
                                placeholderText: "_v1..."
                                onTextChanged: if (optCustom.checked) generatePreview()
                                color: Theme.textPrimary
                                background: Rectangle {
                                    color: Theme.bgSecondary
                                    radius: 6
                                    border.color: Theme.border
                                    implicitHeight: 32
                                }
                            }
                        }
                    }
                    DesignedRadioButton {
                        id: optOriginal
                        text: "Keep original names"
                        checked: Settings.organizerGrouping === "original"
                        ButtonGroup.group: numberingGroup
                        onToggled: {
                            if (checked) {
                                Settings.organizerGrouping = "original"
                                generatePreview()
                            }
                        }
                        palette.windowText: Theme.textPrimary
                    }
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.border }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "⚙️ Options"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.textPrimary
                    }
                    DesignedCheckBox {
                        id: chkSubfolders
                        text: "Include subdirectories"
                        checked: true
                        onCheckedChanged: generatePreview()
                        palette.windowText: Theme.textPrimary
                    }
                    DesignedCheckBox {
                        id: chkMoveRoot
                        text: "Move files to root folder"
                        checked: true
                        onCheckedChanged: generatePreview()
                        palette.windowText: Theme.textPrimary
                    }
                    DesignedCheckBox {
                        id: chkPlaceholder
                        text: "Add placeholder files"
                        checked: Settings.organizerAddPlaceholder
                        onCheckedChanged: {
                             Settings.organizerAddPlaceholder = checked
                             generatePreview()
                        }
                        palette.windowText: Theme.textPrimary
                    }
                    DesignedCheckBox {
                        id: chkDeleteEmpty
                        text: "Delete empty folders (after)"
                        checked: Settings.organizerDeleteEmpty
                        onCheckedChanged: {
                             Settings.organizerDeleteEmpty = checked
                             generatePreview()
                        }
                        palette.windowText: Theme.textPrimary
                    }
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.border }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "🔍 File Filters"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.textPrimary
                    }
                    Text {
                        text: "Extensions (comma-separated)"
                        color: Theme.textMuted
                        font.pixelSize: 11
                    }
                    TextField {
                        id: txtExtensions
                        Layout.fillWidth: true
                        placeholderText: "jpg, png, pdf... (empty for all)"
                        onEditingFinished: generatePreview()
                        color: Theme.textPrimary
                        background: Rectangle {
                            color: Theme.bgSecondary
                            radius: 6
                            border.color: Theme.border
                            implicitHeight: 36
                        }
                    }
                }
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Preview"
                    font.pixelSize: 16
                    font.bold: true
                    color: Theme.textPrimary
                }
                Item { Layout.fillWidth: true }
                Button {
                    text: "🔄 Refresh"
                    onClicked: refreshWithAnimation()
                    background: Rectangle {
                        color: "transparent"
                        border.width: 1
                        border.color: Theme.border
                        radius: 6
                        implicitHeight: 32
                    }
                    contentItem: Text {
                        text: parent.text
                        color: Theme.textPrimary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 12
                    }
                }
                Button {
                    text: "↩ Undo"
                    visible: bridge.canUndo
                    onClicked: {
                        var result = bridge.undoLastOperation()
                        if (result && result.message) {
                            showMessage(result.message)
                        }
                        refreshWithAnimation()
                    }
                    background: Rectangle {
                        color: "transparent"
                        border.width: 1
                        border.color: Theme.border
                        radius: 6
                        implicitHeight: 32
                    }
                    contentItem: Text {
                        text: parent.text
                        color: Theme.textPrimary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 12
                    }
                }
                Button {
                    text: "▶ Execute"
                    onClicked: execute()
                    background: Rectangle {
                        color: "#10b981"
                        radius: 6
                        implicitHeight: 32
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.bold: true
                        font.pixelSize: 12
                    }
                }
            }
            PreviewList {
                Layout.fillWidth: true
                Layout.fillHeight: true
                previewData: root.previewData
                statusText: "Select a folder to see preview"
            }
        }
    }
}
