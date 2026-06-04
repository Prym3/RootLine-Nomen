import QtQuick
import QtQuick.Controls

TextField {
    id: control
    placeholderTextColor: "#64748b"
    color: "#f8fafc"
    selectionColor: "#4D0EA5E9"
    selectedTextColor: "#ffffff"
    font.pixelSize: 14
    background: Rectangle {
        implicitWidth: 200
        implicitHeight: 45
        color: "#1e293b"
        border.color: control.activeFocus ? "#0ea5e9" : "#334155"
        border.width: control.activeFocus ? 2 : 1
        radius: 8
        Behavior on border.color { ColorAnimation { duration: 100 } }
    }
}
