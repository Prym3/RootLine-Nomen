import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Theme 1.0
import Settings 1.0
import "../components"

Item {
    id: root
    property var initialFiles: []
    property var previewData: []
    Timer {
        id: refreshTimer
        interval: 450
        onTriggered: root.generatePreview()
    }
    function refreshWithAnimation() {
        if (!initialFiles || initialFiles.length === 0) return
        previewData = []
        refreshTimer.restart()
    }
    property string selectedPath: ""
    signal showMessage(string message)
    signal close()
    signal filesRenamed(var files)
    onInitialFilesChanged: {
        if (initialFiles && initialFiles.length > 0) {
            selectedPath = initialFiles.length + " file(s) selected"
            Qt.callLater(generatePreview)
        }
    }
    Component.onCompleted: {
        if (initialFiles && initialFiles.length > 0) {
            selectedPath = initialFiles.length + " file(s) selected"
            Qt.callLater(generatePreview)
        }
    }
    function generatePreview() {
        if (!initialFiles || initialFiles.length === 0) return
        var renamingType = "original"
        if (optNormal.checked) renamingType = "normal"
        if (optDecimal.checked) renamingType = "decimal"
        var inputArg = ""
        if (initialFiles && initialFiles.length > 0) {
            inputArg = initialFiles.join("|")
        } else {
             return
        }
        var casing = "original"
        if (cmbCasing.currentIndex === 1) casing = "lowercase"
        if (cmbCasing.currentIndex === 2) casing = "uppercase"
        if (cmbCasing.currentIndex === 3) casing = "title"
        var dateOption = "none"
        if (cmbDateOption.currentIndex === 1) dateOption = "start"
        if (cmbDateOption.currentIndex === 2) dateOption = "end"
        var result = bridge.generateRenamerPreview(
            inputArg,
            "",
            1,
            2,
            renamingType,
            txtFirstNumber.text,
            chkPlaceholder.checked,
            casing,
            dateOption,
            "YYYY-MM-DD",
            txtExtension.text
        )
        if (result && result.success) {
            previewData = result.data
        } else {
            showMessage("✗ Preview failed: " + (result ? result.error : "Unknown error"))
        }
    }
    function execute() {
        var result = bridge.executeRename(previewData, false, chkPlaceholder.checked)
        if (result && result.success > 0) {
            if (optDecimal.checked && chkIncremental.checked) {
                var currentVal = txtFirstNumber.text
                var nextVal = bridge.incrementValue(currentVal)
                txtFirstNumber.text = nextVal
                bridge.lastIncrementalValue = nextVal
            }
            if (result.new_paths && result.new_paths.length > 0) {
                root.filesRenamed(result.new_paths)
            }
            showMessage("✓ Successfully renamed " + result.success + (result.success === 1 ? " file" : " files"))
            generatePreview()
            close()
        } else if (result && result.failed > 0) {
            showMessage("✗ Failed to rename " + result.failed + (result.failed === 1 ? " file" : " files"))
        } else {
            showMessage("✗ Rename failed")
        }
    }
    RowLayout {
        anchors.fill: parent
        spacing: 15
        Flickable {
            Layout.preferredWidth: parent.width * 0.40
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
                        text: "📄 Selected Files"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.textPrimary
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        height: 70
                        color: Theme.bgSecondary
                        radius: 8
                        border.width: 2
                        border.color: Theme.primary
                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 4
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: "📂"
                                font.pixelSize: 24
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: initialFiles.length + " file(s) ready to rename"
                                font.pixelSize: 13
                                font.bold: true
                                color: Theme.primary
                            }
                        }
                    }
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.border }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "✏️ Rename Settings"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.textPrimary
                    }
                    ButtonGroup { id: namingGroup }
                    DesignedRadioButton {
                        id: optOriginal
                        text: "Keep original names"
                        checked: Settings.renamerMode === "original"
                        ButtonGroup.group: namingGroup
                        onToggled: {
                            if (checked) {
                                Settings.renamerMode = "original"
                                generatePreview()
                            }
                        }
                        palette.windowText: Theme.textPrimary
                    }
                    DesignedRadioButton {
                        id: optNormal
                        text: "Normal numbering (1, 2, 3...)"
                        checked: Settings.renamerMode === "normal"
                        ButtonGroup.group: namingGroup
                        onToggled: {
                            if (checked) {
                                Settings.renamerMode = "normal"
                                generatePreview()
                            }
                        }
                        palette.windowText: Theme.textPrimary
                    }
                    DesignedRadioButton {
                        id: optDecimal
                        text: "Decimal numbering"
                        checked: Settings.renamerMode === "decimal"
                        ButtonGroup.group: namingGroup
                        onToggled: {
                            if (checked) {
                                Settings.renamerMode = "decimal"
                                generatePreview()
                            }
                        }
                        palette.windowText: Theme.textPrimary
                    }
                    ColumnLayout {
                        visible: optDecimal.checked
                        opacity: optDecimal.checked ? 1 : 0
                        Layout.fillWidth: true
                        Layout.leftMargin: 25
                        spacing: 8
                        Behavior on opacity { NumberAnimation { duration: 300 } }
                        Text {
                            text: "First Number/Letter"
                            color: Theme.textPrimary
                            font.pixelSize: 11
                        }
                        TextField {
                            id: txtFirstNumber
                            text: Settings.renamerFirstNumber
                            placeholderText: "1, 2, A, B..."
                            Layout.fillWidth: true
                            onTextChanged: {
                                Settings.renamerFirstNumber = text
                                if (optDecimal.checked) generatePreview()
                            }
                            color: Theme.textPrimary
                            background: Rectangle {
                                color: Theme.bgSecondary
                                radius: 6
                                border.color: Theme.border
                                implicitHeight: 32
                            }
                        }
                        DesignedCheckBox {
                            id: chkIncremental
                            text: "Incremental (auto-advance after rename)"
                            checked: true
                            palette.windowText: Theme.textPrimary
                            font.pixelSize: 11
                        }
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "🔠 Casing"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.textPrimary
                    }
                    ComboBox {
                        id: cmbCasing
                        Layout.fillWidth: true
                        model: ["Keep Original", "Lowercase", "Uppercase", "Title Case"]
                        currentIndex: 0
                        onActivated: generatePreview()
                        background: Rectangle {
                            color: Theme.bgSecondary
                            border.color: Theme.border
                            radius: 6
                        }
                        contentItem: Text {
                            leftPadding: 10
                            rightPadding: 30
                            text: cmbCasing.displayText
                            color: Theme.textPrimary
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.border }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "📅 Date"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.textPrimary
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        ComboBox {
                            id: cmbDateOption
                            Layout.fillWidth: true
                            model: ["No Date", "Date at Start", "Date at End"]
                            currentIndex: 0
                            onActivated: generatePreview()
                            background: Rectangle {
                                color: Theme.bgSecondary
                                border.color: Theme.border
                                radius: 6
                            }
                            contentItem: Text {
                                leftPadding: 10
                                rightPadding: 30
                                text: cmbDateOption.displayText
                                color: Theme.textPrimary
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
                        text: "🧩 Extension"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.textPrimary
                    }
                    TextField {
                        id: txtExtension
                        Layout.fillWidth: true
                        placeholderText: "New extension (e.g. jpg) - empty to keep"
                        onEditingFinished: generatePreview()
                        color: Theme.textPrimary
                        background: Rectangle {
                            color: Theme.bgSecondary
                            radius: 6
                            border.color: Theme.border
                            implicitHeight: 32
                        }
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
                        id: chkPlaceholder
                        text: "Add placeholder files"
                        checked: Settings.renamerAddPlaceholder
                        onCheckedChanged: {
                            Settings.renamerAddPlaceholder = checked
                            generatePreview()
                        }
                        palette.windowText: Theme.textPrimary
                    }
                }
                Item { Layout.fillHeight: true }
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
                        if (result) {
                            if (result.restored_paths && result.restored_paths.length > 0) {
                                root.initialFiles = result.restored_paths
                            }
                            if (result.message) {
                                showMessage(result.message)
                            }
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
                isRenamer: true
                statusText: "Configure settings to see preview"
            }
        }
    }
}
