import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Theme 1.0
import "../components"

Item {
    id: root
    property var filePaths: []
    property string selectedFolder: ""
    property var previewData: []
    property bool keepOpenAfterExecution: false
    property int currentTabIndex: 0
    signal fileCountChanged(int count)
    signal showToast(string message)
    signal requestClose()
    signal tabIndexChanged(int index)
    function updateAfterUndo(restoredPaths) {
        if (currentTabIndex === 0) {
            organizerTab.refreshWithAnimation()
        } else {
            if (restoredPaths && restoredPaths.length > 0) {
                filePaths = restoredPaths
                fileCountChanged(filePaths.length)
            }
            renamerTab.initialFiles = filePaths
            renamerTab.refreshWithAnimation()
        }
    }
    function setFiles(files) {
        filePaths = files
        fileCountChanged(files.length)
        if (files.length === 1) {
            var isDir = bridge.isDirectory(files[0])
            if (isDir) {
                selectedFolder = files[0]
                tabIndexChanged(0)
                organizerTab.initialFolder = files[0]
                showToast("📂 1 Folder selected")
            } else {
                var lastSlash = files[0].lastIndexOf("/")
                if (lastSlash === -1) lastSlash = files[0].lastIndexOf("\\")
                selectedFolder = files[0].substring(0, lastSlash)
                tabIndexChanged(1)
                showToast("📄 1 File selected")
            }
        } else if (files.length > 1) {
            var allDirs = true
            for (var i = 0; i < files.length; i++) {
                if (!bridge.isDirectory(files[i])) {
                    allDirs = false
                    break
                }
            }
            if (allDirs) {
                selectedFolder = files.join("|")
                tabIndexChanged(0)
                organizerTab.initialFolder = selectedFolder
                showToast("📂 " + files.length + " Folders selected")
            } else {
                var lastSlash = files[0].lastIndexOf("/")
                if (lastSlash === -1) lastSlash = files[0].lastIndexOf("\\")
                selectedFolder = files[0].substring(0, lastSlash)
                tabIndexChanged(1)
                showToast("📄 " + files.length + " files selected")
            }
        }
    }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 16
        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: currentTabIndex
            OrganizerTab {
                id: organizerTab
                visible: true
                enabled: currentTabIndex === 0
                initialFolder: selectedFolder
                onShowMessage: function(msg) { showToast(msg) }
                onClose: {
                    if (!keepOpenAfterExecution) {
                        requestClose()
                    }
                }
            }
            RenamerTab {
                id: renamerTab
                visible: true
                enabled: currentTabIndex === 1
                initialFiles: filePaths
                onShowMessage: function(msg) { showToast(msg) }
                onClose: {
                    if (!keepOpenAfterExecution) {
                        requestClose()
                    }
                }
                onFilesRenamed: function(files) {
                    filePaths = files
                    fileCountChanged(files.length)
                }
            }

            states: [
                State {
                    name: "organizer"
                    when: currentTabIndex === 0
                    PropertyChanges { target: organizerTab; opacity: 1 }
                    PropertyChanges { target: renamerTab; opacity: 0 }
                },
                State {
                    name: "renamer"
                    when: currentTabIndex === 1
                    PropertyChanges { target: organizerTab; opacity: 0 }
                    PropertyChanges { target: renamerTab; opacity: 1 }
                }
            ]

            transitions: [
                Transition {
                    from: "organizer"
                    to: "renamer"
                    SequentialAnimation {
                        NumberAnimation { target: organizerTab; property: "opacity"; duration: 150 }
                        PauseAnimation { duration: 75 }
                        NumberAnimation { target: renamerTab; property: "opacity"; duration: 375 }
                    }
                },
                Transition {
                    from: "renamer"
                    to: "organizer"
                    SequentialAnimation {
                        NumberAnimation { target: renamerTab; property: "opacity"; duration: 150 }
                        PauseAnimation { duration: 75 }
                        NumberAnimation { target: organizerTab; property: "opacity"; duration: 375 }
                    }
                }
            ]
        }
        DesignedCheckBox {
            Layout.alignment: Qt.AlignRight
            text: "Keep open after renaming"
            checked: keepOpenAfterExecution
            onCheckedChanged: keepOpenAfterExecution = checked
            palette.windowText: Theme.textPrimary
            font.pixelSize: 11
        }
    }
}
