pragma Singleton
import QtQuick

QtObject {
    id: theme
    readonly property color primary: isRenamerMode ? "#0ea5e9" : "#f97316"
    readonly property color primaryDark: isRenamerMode ? "#0284c7" : "#ea580c"
    readonly property color bgPrimary: isRenamerMode ? "#0f172a" : "#1c1917"
    readonly property color bgSecondary: isRenamerMode ? "#1e293b" : "#292524"
    readonly property color bgCard: isRenamerMode ? "#1e293b" : "#292524"
    readonly property color bgHover: isRenamerMode ? "#475569" : "#57534e"
    readonly property color textPrimary: isRenamerMode ? "#f8fafc" : "#fafaf9"
    readonly property color textSecondary: isRenamerMode ? "#cbd5e1" : "#e7e5e4"
    readonly property color textMuted: isRenamerMode ? "#64748b" : "#a8a29e"
    readonly property color border: isRenamerMode ? "#334155" : "#44403c"
    property bool isRenamerMode: false
    readonly property color success: "#10b981"
    readonly property color warning: "#f59e0b"
    readonly property color danger: "#ef4444"
    readonly property int duration: 600
    function setMode(renamer) {
        isRenamerMode = renamer
    }
}
