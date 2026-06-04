pragma Singleton
import QtQuick
import QtCore

QtObject {
    id: settings
    property int casingIndex: 0
    property string dateFormat: "dd-MM-yyyy"
    property string extensionFilter: ""
    property string replaceText: ""
    property string withText: ""
    property bool useRegex: false
    property bool caseSensitive: false
    property string numberingMode: "start"
    property int startNumber: 1
    property string renamerMode: "original"
    property string renamerFirstNumber: "1"
    property bool renamerAddPlaceholder: false
    property bool renamerUseGlobalCounter: false
    property string organizerGrouping: "extension" 
    property string organizerCustomFolder: "Organized"
    property bool organizerAddPlaceholder: false
    property bool organizerDeleteEmpty: false
    property Settings _renamerSettings: Settings {
        category: "Renamer"
        property alias casingIndex: settings.casingIndex
        property alias dateFormat: settings.dateFormat
        property alias extensionFilter: settings.extensionFilter
        property alias replaceText: settings.replaceText
        property alias withText: settings.withText
        property alias useRegex: settings.useRegex
        property alias caseSensitive: settings.caseSensitive
        property alias numberingMode: settings.numberingMode
        property alias startNumber: settings.startNumber
        property alias renamerMode: settings.renamerMode
        property alias renamerAddPlaceholder: settings.renamerAddPlaceholder
        property alias renamerUseGlobalCounter: settings.renamerUseGlobalCounter
    }
    property Settings _organizerSettings: Settings {
        category: "Organizer"
        property alias grouping: settings.organizerGrouping
        property alias customFolder: settings.organizerCustomFolder
        property alias addPlaceholder: settings.organizerAddPlaceholder
        property alias deleteEmpty: settings.organizerDeleteEmpty
    }
}
