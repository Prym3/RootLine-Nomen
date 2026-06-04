import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import Theme 1.0

import "pages"
import "components" as Components

Window {
    id: window
    width: 1200
    height: 800
    visible: true
    title: "RootLine Nomen v1.0"
    color: Theme.bgPrimary

    Behavior on color { ColorAnimation { duration: Theme.duration } }
    onClosing: function(close) {
        close.accepted = false
        closeConfirmDialog.open()
    }
    Dialog {
        id: closeConfirmDialog
        anchors.centerIn: parent
        width: 420
        height: 250
        modal: true
        title: ""
        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 300 }
            NumberAnimation { property: "scale"; from: 0.95; to: 1; duration: 300; easing.type: Easing.OutQuad }
        }
        exit: Transition {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 225 }
            NumberAnimation { property: "scale"; from: 1; to: 0.8; duration: 250; easing.type: Easing.InQuad }
        }
        background: Rectangle {
            color: Theme.bgCard
            radius: 16
            border.width: 1
            border.color: Theme.border
        }
        header: Item {
            height: 80
            ColumnLayout {
                anchors.centerIn: parent
                width: parent.width - 40
                spacing: 6
                Text {
                    text: "Close RootLine Nomen?"
                    font.pixelSize: 20
                    font.bold: true
                    color: Theme.textPrimary
                    Layout.alignment: Qt.AlignHCenter
                }
                Text {
                    text: "Choose how to close the application"
                    font.pixelSize: 13
                    color: Theme.textMuted
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }
        contentItem: ColumnLayout {
            spacing: 12
            Layout.margins: 24
            Layout.fillWidth: true
            Components.StyledButton {
                Layout.fillWidth: true
                Layout.preferredHeight: 46
                Layout.alignment: Qt.AlignHCenter
                text: "Minimize to Tray"
                icon: "↓"
                isPrimary: true
                onClicked: {
                    closeConfirmDialog.close()
                    window.hide()
                    if (typeof trayManager !== 'undefined') {
                        trayManager.show_message("RootLine Nomen", "App is running in the background")
                    }
                }
            }
            Components.StyledButton {
                Layout.fillWidth: true
                Layout.preferredHeight: 46
                Layout.alignment: Qt.AlignHCenter
                text: "Exit Completely"
                icon: "✕"
                isOutline: true
                hoverColor: Qt.rgba(0.9, 0.3, 0.3, 0.1)
                onClicked: {
                    closeConfirmDialog.close()
                    Qt.quit()
                }
            }
        }
        footer: Item {
            height: 50
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: Theme.textMuted
                font.pixelSize: 13
                font.underline: mouseArea.containsMouse
                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true
                    onClicked: closeConfirmDialog.close()
                }
            }
        }
    }
    Rectangle {
        id: toast
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 50
        width: Math.min(400, parent.width - 40)
        height: toastText.height + 30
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
            font.pixelSize: 14
            font.bold: true
        }
        Timer {
            id: toastTimer
            interval: 3000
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
            var mode = bridge.determineContextMode(files)
            var filePaths = files.join("|")
            if (mode === "organizer") {
                Theme.setMode(false)
                stackLayout.currentIndex = 0
                if (files.length > 0) {
                    organizerView.selectedFolder = files.join("|")
                    organizerView.generatePreview()
                }
            } else {
                Theme.setMode(true)
                stackLayout.currentIndex = 1
                renamerView.selectedPath = filePaths
                renamerView.generatePreview()
            }
            window.raise()
            window.requestActivate()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 70
            color: Theme.bgSecondary
            Behavior on color { ColorAnimation { duration: Theme.duration } }
            RowLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 20

                Rectangle {
                    width: 48
                    height: 48
                    radius: 12
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Theme.primary }
                        GradientStop { position: 1.0; color: Theme.primaryDark }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: "📁"
                        font.pixelSize: 24
                        color: "white"
                    }
                }

                ColumnLayout {
                    spacing: 0
                    Text {
                        text: "RootLine Nomen"
                        font.pixelSize: 20
                        font.bold: true
                        color: Theme.textPrimary
                        Behavior on color { ColorAnimation { duration: Theme.duration } }
                    }
                    Text {
                        text: "Organize & Rename Files"
                        font.pixelSize: 13
                        color: Theme.textMuted
                        Behavior on color { ColorAnimation { duration: Theme.duration } }
                    }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    Layout.preferredHeight: 45
                    Layout.preferredWidth: 260
                    radius: 12
                    color: Qt.darker(Theme.bgSecondary, 1.2)
                    border.width: 1
                    border.color: Theme.border
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 4
                        spacing: 4
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 8
                            color: !Theme.isRenamerMode ? Theme.primary : "transparent"
                            Behavior on color { ColorAnimation { duration: 200 } }
                            RowLayout {
                                anchors.centerIn: parent
                                spacing: 8
                                Text { text: "📂"; font.pixelSize: 14 }
                                Text { 
                                    text: "Organizer"
                                    color: !Theme.isRenamerMode ? "white" : Theme.textSecondary
                                    font.bold: true
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Theme.setMode(false)
                                    stackLayout.currentIndex = 0
                                }
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 8
                            color: Theme.isRenamerMode ? Theme.primary : "transparent"
                            Behavior on color { ColorAnimation { duration: 200 } }
                            RowLayout {
                                anchors.centerIn: parent
                                spacing: 8
                                Text { text: "✏️"; font.pixelSize: 14 }
                                Text { 
                                    text: "Renamer"
                                    color: Theme.isRenamerMode ? "white" : Theme.textSecondary
                                    font.bold: true
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Theme.setMode(true)
                                    stackLayout.currentIndex = 1
                                }
                            }
                        }
                    }
                }
            }
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: Theme.border
            }
        }

        StackLayout {
            id: stackLayout
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: 0
            OrganizerView {
                id: organizerView
                visible: true
                enabled: stackLayout.currentIndex === 0
                onShowMessage: function(msg) { toast.show(msg) }
            }
            RenamerView {
                id: renamerView
                visible: true
                enabled: stackLayout.currentIndex === 1
                onShowMessage: function(msg) { toast.show(msg) }
            }

            states: [
                State {
                    name: "organizer"
                    when: stackLayout.currentIndex === 0
                    PropertyChanges { target: organizerView; opacity: 1 }
                    PropertyChanges { target: renamerView; opacity: 0 }
                },
                State {
                    name: "renamer"
                    when: stackLayout.currentIndex === 1
                    PropertyChanges { target: organizerView; opacity: 0 }
                    PropertyChanges { target: renamerView; opacity: 1 }
                }
            ]

            transitions: [
                Transition {
                    from: "organizer"
                    to: "renamer"
                    SequentialAnimation {
                        NumberAnimation { target: organizerView; property: "opacity"; duration: 150 }
                        PauseAnimation { duration: 75 }
                        NumberAnimation { target: renamerView; property: "opacity"; duration: 375 }
                    }
                },
                Transition {
                    from: "renamer"
                    to: "organizer"
                    SequentialAnimation {
                        NumberAnimation { target: renamerView; property: "opacity"; duration: 150 }
                        PauseAnimation { duration: 75 }
                        NumberAnimation { target: organizerView; property: "opacity"; duration: 375 }
                    }
                }
            ]
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 32
            color: Theme.bgSecondary
            Behavior on color { ColorAnimation { duration: Theme.duration } }
            RowLayout {
                anchors.fill: parent
                anchors.margins: 10
                Text {
                    text: "ℹ️ Ready"
                    color: Theme.textMuted
                    font.pixelSize: 12
                }
            }
        }
    }
}
