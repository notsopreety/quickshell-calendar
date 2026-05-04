import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick.Layouts
import QtQuick.Controls
import Qt5Compat.GraphicalEffects

import "NepaliDate.js" as NepaliDate

PanelWindow {
    id: root
    
    WlrLayershell.layer: WlrLayershell.Background
    WlrLayershell.namespace: "nepali-calendar"
    
    anchors {
        top: true
        left: true
    }
    
    FileView {
        id: settingsFile
        path: Quickshell.env("HOME") + "/.config/quickshell/calendar/settings.json"
        JsonAdapter {
            id: settings
            property int winX: 100
            property int winY: 100
            property int winW: 320
            property int winH: 540
            property int collapsedH: 240
            property bool expanded: false
        }
    }
    
    property int winX: settings.winX
    property int winY: settings.winY
    property int winW: settings.winW
    property int winH: settings.winH
    property int collapsedH: settings.collapsedH
    property bool isExpanded: settings.expanded
    
    margins {
        top: winY
        left: winX
    }
    
    implicitWidth: Math.max(320, winW)
    implicitHeight: isExpanded ? Math.max(580, winH) : collapsedH

    
    color: "transparent"
    
    function saveSettings() {
        settings.winX = winX
        settings.winY = winY
        settings.winW = winW
        settings.winH = isExpanded ? winH : settings.winH
        settings.collapsedH = collapsedH
        settings.expanded = isExpanded
    }
    
    property var today: new Date()
    property var nepaliToday: null
    
    // View State
    property int viewedYear: 2080
    property int viewedMonth: 1
    property var viewedFirstDayAD: new Date()

    // API State
    property string apiTithi: ""
    property string apiEvent: ""
    property bool apiIsHoliday: false
    property string lastFetchedDate: ""

    Component.onCompleted: {
        updateToday();
        resetView();
    }

    Timer {
        interval: 60000 // Update every minute
        running: true
        repeat: true
        onTriggered: updateToday()
    }
    
    function fetchApiData() {
        var xhr = new XMLHttpRequest();
        xhr.open("GET", "https://nepali-calender-ten.vercel.app/detailed", true);
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE && xhr.status === 200) {
                try {
                    var response = JSON.parse(xhr.responseText);
                    apiTithi = response.tithi || "";
                    apiEvent = response.event || "";
                    apiIsHoliday = response.isHoliday || false;
                } catch(e) {
                    console.log("Error parsing Nepali Calendar API", e);
                }
            }
        }
        xhr.send();
    }

    function updateToday() {
        today = new Date();
        nepaliToday = NepaliDate.getNepaliDate(today);
        
        var currentDateStr = today.toDateString();
        if (lastFetchedDate !== currentDateStr) {
            lastFetchedDate = currentDateStr;
            fetchApiData();
        }
    }

    function resetView() {
        if (!nepaliToday) return;
        viewedYear = nepaliToday.year;
        viewedMonth = nepaliToday.month;
        let d = new Date(today.getTime());
        d.setDate(d.getDate() - nepaliToday.day + 1);
        viewedFirstDayAD = d;
    }

    function nextMonth() {
        let daysInCurrentMonth = NepaliDate.getMonthDays(viewedYear, viewedMonth);
        let d = new Date(viewedFirstDayAD.getTime());
        d.setDate(d.getDate() + daysInCurrentMonth);
        viewedFirstDayAD = d;
        
        viewedMonth++;
        if (viewedMonth > 12) {
            viewedMonth = 1;
            viewedYear++;
        }
    }

    function prevMonth() {
        let prevMonthNum = viewedMonth - 1;
        let prevYearNum = viewedYear;
        if (prevMonthNum < 1) {
            prevMonthNum = 12;
            prevYearNum--;
        }
        
        let daysInPrevMonth = NepaliDate.getMonthDays(prevYearNum, prevMonthNum);
        let d = new Date(viewedFirstDayAD.getTime());
        d.setDate(d.getDate() - daysInPrevMonth);
        viewedFirstDayAD = d;
        
        viewedMonth = prevMonthNum;
        viewedYear = prevYearNum;
    }

    Rectangle {
        id: container
        anchors.fill: parent
        anchors.margins: 10
        radius: 28
        color: apiIsHoliday ? Qt.rgba(0.25, 0.05, 0.08, 0.6) : Qt.rgba(0.08, 0.08, 0.08, 0.5)

        
        border.color: Qt.rgba(1, 1, 1, 0.12)
        border.width: 1

        // Right-Click Drag Handler
        DragHandler {
            acceptedButtons: Qt.RightButton
            target: null
            cursorShape: Qt.ClosedHandCursor
            onTranslationChanged: {
                winX += translation.x
                winY += translation.y
                translation = Qt.vector2d(0,0)
            }
            onActiveChanged: if (!active) saveSettings()
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 16

            // Header: Year and AD Date
            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    spacing: 0
                    Label {
                        text: nepaliToday ? nepaliToday.yearNum : ""
                        color: "#ff2d55"
                        font.pixelSize: 20
                        font.weight: Font.Black
                    }
                    Label {
                        text: "BIKRAM SAMBAT"
                        color: Qt.rgba(1,1,1,0.3)
                        font.pixelSize: 8
                        font.weight: Font.Black
                        font.letterSpacing: 2.5
                    }
                }
                Item { Layout.fillWidth: true }
                
                RowLayout {
                    spacing: 8
                    Rectangle {
                        width: adLabel.width + 16; height: 24; radius: 12; color: Qt.rgba(1,1,1,0.05)
                        Label { id: adLabel; anchors.centerIn: parent; text: today.toLocaleDateString('en-US', { day: 'numeric', month: 'short' }); color: Qt.rgba(1,1,1,0.6); font.pixelSize: 10; font.weight: Font.Bold }
                    }
                    AbstractButton {
                        implicitWidth: 32; implicitHeight: 32
                        background: Rectangle { color: parent.hovered ? Qt.rgba(1,1,1,0.1) : "transparent"; radius: 16 }
                        contentItem: Label { text: isExpanded ? "▲" : "▼"; color: "white"; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        onClicked: {
                            isExpanded = !isExpanded
                            saveSettings()
                        }
                    }
                }
            }

            // Big Date
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Label {
                    text: nepaliToday ? nepaliToday.dayNum : ""
                    color: "white"
                    font.pixelSize: 84
                    font.weight: Font.Black
                    Layout.alignment: Qt.AlignLeft
                    topPadding: -10; bottomPadding: -10
                }
                Label {
                    text: nepaliToday ? nepaliToday.monthNameUnicode : ""
                    color: "white"
                    font.pixelSize: 20
                    font.weight: Font.Bold
                }
                RowLayout {
                    spacing: 8
                    Label {
                        text: nepaliToday ? nepaliToday.monthName : ""
                        color: Qt.rgba(1,1,1,0.4)
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                    Rectangle { width: 4; height: 4; radius: 2; color: Qt.rgba(1,1,1,0.2) }
                    Label {
                        text: nepaliToday ? nepaliToday.dayNameUnicode : ""
                        color: Qt.rgba(1,1,1,0.6)
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }
                }
                RowLayout {
                    visible: apiTithi !== "" || apiEvent !== ""
                    spacing: 8
                    Layout.topMargin: 8
                    
                    Rectangle {
                        visible: apiTithi !== ""
                        color: Qt.rgba(1, 1, 1, 0.06)
                        radius: 6
                        implicitWidth: tithiLabel.width + 16
                        implicitHeight: 22
                        border.color: Qt.rgba(1, 1, 1, 0.1)
                        border.width: 1
                        Label {
                            id: tithiLabel
                            anchors.centerIn: parent
                            text: apiTithi
                            color: Qt.rgba(1, 1, 1, 0.7)
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            font.letterSpacing: 0.5
                        }
                    }

                    Rectangle {
                        visible: apiEvent !== ""
                        color: apiIsHoliday ? Qt.rgba(1, 0.17, 0.33, 0.15) : Qt.rgba(0.2, 0.6, 1.0, 0.15)
                        radius: 6
                        implicitWidth: eventLabel.width + 16
                        implicitHeight: 22
                        border.color: apiIsHoliday ? Qt.rgba(1, 0.17, 0.33, 0.4) : Qt.rgba(0.2, 0.6, 1.0, 0.4)
                        border.width: 1
                        Label {
                            id: eventLabel
                            anchors.centerIn: parent
                            text: apiEvent
                            color: apiIsHoliday ? "#ff2d55" : "#66b3ff"
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            font.letterSpacing: 0.5
                        }
                    }
                }
            }

            Item { 
                Layout.preferredHeight: 4
                visible: opacity > 0
                opacity: isExpanded ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 200 } }
            }
            Rectangle { 
                Layout.fillWidth: true; height: 1; color: Qt.rgba(1,1,1,0.06)
                visible: opacity > 0
                opacity: isExpanded ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 200 } }
            }
            
            // Navigation Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 0
                visible: opacity > 0
                opacity: isExpanded ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 200 } }
                
                AbstractButton {
                    implicitWidth: 32; implicitHeight: 32
                    background: Rectangle { color: parent.hovered ? Qt.rgba(1,1,1,0.1) : "transparent"; radius: 16 }
                    contentItem: Label { text: "◀"; color: "white"; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: prevMonth()
                }
                
                Item { Layout.fillWidth: true }
                
                AbstractButton {
                    implicitHeight: 32
                    background: Rectangle { color: parent.hovered ? Qt.rgba(1,1,1,0.05) : "transparent"; radius: 6 }
                    contentItem: RowLayout {
                        spacing: 8
                        Label {
                            text: NepaliDate.bsMonthsDevanagari[viewedMonth - 1] || ""
                            color: "white"
                            font.pixelSize: 16
                            font.weight: Font.Bold
                        }
                        Label {
                            text: NepaliDate.toDevanagariDigit(viewedYear)
                            color: Qt.rgba(1,1,1,0.6)
                            font.pixelSize: 16
                            font.weight: Font.Medium
                        }
                    }
                    onClicked: resetView()
                }
                
                Item { Layout.fillWidth: true }
                
                AbstractButton {
                    implicitWidth: 32; implicitHeight: 32
                    background: Rectangle { color: parent.hovered ? Qt.rgba(1,1,1,0.1) : "transparent"; radius: 16 }
                    contentItem: Label { text: "▶"; color: "white"; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: nextMonth()
                }
            }

            // Calendar Grid
            GridLayout {
                id: calGrid
                visible: opacity > 0
                opacity: isExpanded ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 200 } }
                columns: 7
                Layout.fillWidth: true
                Layout.fillHeight: true
                rowSpacing: 12
                columnSpacing: 0
                
                property int startOffset: viewedFirstDayAD.getDay()
                
                property int totalDays: NepaliDate.getMonthDays(viewedYear, viewedMonth)
                
                // Days Header
                Repeater {
                    model: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
                    Label {
                        text: modelData
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        color: index === 0 ? "#ff2d55" : Qt.rgba(1,1,1,0.25)
                        font.pixelSize: 10
                        font.weight: Font.Black
                        font.letterSpacing: 0.5
                    }
                }

                // Days Logic
                Repeater {
                    model: calGrid.startOffset + calGrid.totalDays
                    
                    delegate: Item {
                        Layout.fillWidth: true
                        implicitHeight: 24
                        
                        property int dayNum: index - calGrid.startOffset + 1
                        property bool isToday: nepaliToday && dayNum === nepaliToday.day && viewedMonth === nepaliToday.month && viewedYear === nepaliToday.year
                        property bool isVisible: dayNum > 0

                        Rectangle {
                            anchors.centerIn: parent
                            width: 24; height: 24
                            radius: 12
                            color: isToday ? "#ff2d55" : "transparent"
                            visible: isVisible && isToday
                        }

                        Label {
                            anchors.centerIn: parent
                            text: isVisible ? NepaliDate.toDevanagariDigit(dayNum) : ""
                            color: isToday ? "white" : (isVisible ? (index % 7 === 0 ? "#ff2d55" : "white") : "transparent")
                            font.pixelSize: 12
                            font.weight: isToday ? Font.Bold : Font.Normal
                            opacity: isToday ? 1.0 : 0.6
                        }
                    }
                }
            }
        }
        
        // Resize Grip
        Item {
            width: 24; height: 24
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            visible: isExpanded
            
            Rectangle {
                anchors.centerIn: parent
                width: 8; height: 8
                radius: 4
                color: maResize.containsMouse || dragResize.active ? Qt.rgba(1,1,1,0.5) : "transparent"
            }
            
            MouseArea {
                id: maResize
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.SizeFDiagCursor
            }
            
            DragHandler {
                id: dragResize
                target: null
                onTranslationChanged: {
                    winW += translation.x
                    winH += translation.y
                    translation = Qt.vector2d(0,0)
                }
                onActiveChanged: if (!active) saveSettings()
            }
        }
    }
}
