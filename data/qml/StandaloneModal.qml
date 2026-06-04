import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import Theme 1.0

import "components"

Window {
    id: modalWindow
    width: 700
    height: 800
    visible: true
    title: "⚡ RootLine Nomen v1.0"
    color: Theme.bgPrimary
    flags: Qt.Dialog
    signal windowClosed()
    function bringToFront() {
        modalWindow.show()
        modalWindow.raise_()
        modalWindow.requestActivate()
    }
    onClosing: function(close) {
        close.accepted = true
        windowClosed()
        modalWindow.close()
    }
    Rectangle {
        id: toast
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 30
        width: Math.min(400, parent.width - 40)
        height: toastText.height + 24
        radius: 10
        color: Theme.primary
        opacity: 0
        visible: opacity > 0
        z: 1000
        Behavior on opacity { NumberAnimation { duration: 300 } }
        Text {
            id: toastText
            anchors.centerIn: parent
            text: ""
            color: "white"
            font.pixelSize: 13
            font.bold: true
        }
        Timer {
            id: toastTimer
            interval: 2500
            onTriggered: toast.opacity = 0
        }
        function show(message) {
            toastText.text = message
            toast.opacity = 1
            toastTimer.restart()
        }
    }
    Connections {
        target: bridge
        function onContextMenuFilesReceived(files) {
            contentLoader.item.setFiles(files)
        }
    }
    ColumnLayout{
        anchors.fill: parent
        spacing: 0
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 60
            color: Theme.bgSecondary
            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12
                Text {
                    text: "⚡"
                    font.pixelSize: 28
                }
                ColumnLayout {
                    spacing: 2
                    Text {
                        text: "RootLine Nomen"
                        font.pixelSize: 18
                        font.bold: true
                        color: Theme.textPrimary
                    }
                    Text {
                        id: fileCountText
                        text: "No files selected"
                        font.pixelSize: 11
                        color: Theme.textMuted
                    }
                }
                Item { Layout.preferredWidth: 8 }

                StyledButton {
                    Layout.preferredHeight: 32
                    Layout.minimumWidth: 80
                    text: "Undo"
                    icon: "↩"
                    isOutline: true
                    visible: bridge.canUndo
                    onClicked: {
                        var result = bridge.undoLastOperation()
                        if (result) {
                            if (result.message) {
                                toast.show(result.message)
                            }
                            if (contentLoader.item && typeof contentLoader.item.updateAfterUndo === "function") {
                                contentLoader.item.updateAfterUndo(result.restored_paths)
                            }
                        }
                    }
                }
                Item { Layout.fillWidth: true }
                TabBar {
                    id: tabBar
                    Layout.preferredHeight: 44
                    Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                    Layout.topMargin: -4
                    spacing: 6
                    leftPadding: 6
                    rightPadding: 6
                    topPadding: 6
                    bottomPadding: 6
                    onCurrentIndexChanged: {
                        Theme.setMode(currentIndex === 1)
                    }
                    Component.onCompleted: {
                        Theme.setMode(currentIndex === 1)
                    }
                    TabButton {
                        id: btnOrganizer
                        implicitWidth: 130
                        contentItem: RowLayout {
                            spacing: 8
                            anchors.centerIn: parent
                            anchors.margins: 12
                            Text {
                                text: "📁"
                                font.pixelSize: 16
                            }
                            Text {
                                text: "Organizer"
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                color: "white"
                            }
                        }
                        background: Rectangle {
                            color: btnOrganizer.checked ? "#f97316" : Qt.rgba(255, 255, 255, 0.05)
                            radius: 7
                            Behavior on color {
                                ColorAnimation { duration: 300; easing.type: Easing.OutCubic }
                            }
                        }
                    }
                    TabButton {
                        id: btnRenamer
                        implicitWidth: 120
                        contentItem: RowLayout {
                            spacing: 8
                            anchors.centerIn: parent
                            anchors.margins: 12
                            Text {
                                text: "✏️"
                                font.pixelSize: 16
                            }
                            Text {
                                text: "Renamer"
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                color: "white"
                            }
                        }
                        background: Rectangle {
                            color: btnRenamer.checked ? "#0ea5e9" : Qt.rgba(255, 255, 255, 0.05)
                            radius: 7
                            Behavior on color {
                                ColorAnimation { duration: 300; easing.type: Easing.OutCubic }
                            }
                        }
                    }
                    background: Rectangle {
                        color: Theme.bgCard
                        radius: 10
                        border.width: 1
                        border.color: Qt.rgba(255, 255, 255, 0.1)
                    }
                }
            }
        }
        Loader {
            id: contentLoader
            Layout.fillWidth: true
            Layout.fillHeight: true
            source: "components/ComprehensiveRenameDialog.qml"
            onLoaded: {
                item.currentTabIndex = Qt.binding(function() { return tabBar.currentIndex })
                item.fileCountChanged.connect(function(count) {
                    fileCountText.text = count === 1 ? "1 file selected" : count + " files selected"
                })
                item.showToast.connect(function(message) {
                    toast.show(message)
                })
                item.requestClose.connect(function() {
                    modalWindow.close()
                })
                item.tabIndexChanged.connect(function(index) {
                    tabBar.currentIndex = index
                })
            }
        }
    }
}
