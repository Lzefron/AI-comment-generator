import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: root
    width: 420; height: 800
    minimumWidth: 360
    visible: true
    title: "FacebookAI"
    color: c_bg

    property int    expandedNote:   -1
    property int    generatingFor:  -1
    property string generatingMode: ""

    // ── Theme ─────────────────────────────────────────────────────
    readonly property color c_bg:      "#0F172A"
    readonly property color c_surface: "#1E293B"
    readonly property color c_card:    "#1E293B"
    readonly property color c_deep:    "#141E2D"
    readonly property color c_border:  "#334155"
    readonly property color c_accent:  "#6366F1"
    readonly property color c_text:    "#F1F5F9"
    readonly property color c_muted:   "#64748B"
    readonly property color c_green:   "#10B981"
    readonly property color c_red:     "#EF4444"

    // ── Global API listener ───────────────────────────────────────
    Connections {
        target: api
        function onLastResultChanged() {
            generatingFor  = -1
            generatingMode = ""
            if (addTextOverlay.visible) {
                addTextOverlay.isGenerating  = false
                addTextOverlay.generatedText = api.lastResult
            }
        }
    }

    // ══════════════════════════════════════════════════════════════
    // MAIN PAGES
    // ══════════════════════════════════════════════════════════════
    StackLayout {
        id: mainStack
        anchors {
            top: parent.top; left: parent.left
            right: parent.right; bottom: bottomNav.top
        }
        currentIndex: bottomNav.currentIndex

        // ╔══════════════════════════════════════════════════════╗
        // ║  NOTES PAGE                                          ║
        // ╚══════════════════════════════════════════════════════╝
        Item {
            Rectangle {
                id: notesHeader
                width: parent.width; height: 66; color: c_surface; z: 2
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width; height: 1; color: c_border
                }
                Text {
                    text: "My Texts"
                    anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 20 }
                    color: c_text; font.bold: true; font.pixelSize: 22
                }
                Rectangle {
                    width: 42; height: 42; radius: 21; color: c_accent
                    anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                    Text { text: "+"; anchors.centerIn: parent; color: "white"; font.pixelSize: 28; font.bold: true }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: { addTextOverlay.reset(); addTextOverlay.visible = true }
                    }
                }
            }

            // Empty state
            Column {
                anchors.centerIn: parent
                visible: api.textEntries.length === 0
                spacing: 12
                Text { text: "📝"; font.pixelSize: 52; anchors.horizontalCenter: parent.horizontalCenter }
                Text { text: "No texts saved yet"; color: c_muted; font.pixelSize: 17; anchors.horizontalCenter: parent.horizontalCenter }
                Text { text: "Tap + to add your first text"; color: c_muted; font.pixelSize: 13; anchors.horizontalCenter: parent.horizontalCenter }
            }

            ListView {
                id: notesList
                anchors {
                    top: notesHeader.bottom; left: parent.left
                    right: parent.right; bottom: parent.bottom
                }
                topMargin: 12; bottomMargin: 80
                leftMargin: 12; rightMargin: 12
                spacing: 10; clip: true
                model: api.textEntries

                delegate: Rectangle {
                    id: noteCard
                    property int     noteIndex:  index
                    property var     entry:      modelData
                    property var     variations: modelData.variations || []
                    property bool    expanded:   expandedNote === index

                    width: notesList.width - 24
                    color: c_card; radius: 14
                    border.color: expanded ? c_accent : c_border
                    border.width: expanded ? 1.5 : 1
                    height: cardCol.implicitHeight + 24
                    Behavior on height {
                        NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                    }

                    Column {
                        id: cardCol
                        anchors {
                            left: parent.left; right: parent.right
                            top: parent.top; margins: 14
                        }
                        spacing: 0

                        // ── Top summary row ───────────────────
                        Row {
                            width: parent.width; spacing: 8

                            Column {
                                width: parent.width - 92; spacing: 6

                                Text {
                                    text: entry.name !== "" ? entry.name : "Untitled"
                                    color: c_text; font.bold: true; font.pixelSize: 15
                                    width: parent.width; elide: Text.ElideRight
                                }
                                Text {
                                    text: entry.seedText
                                    color: c_muted; font.pixelSize: 13
                                    wrapMode: Text.WordWrap; width: parent.width
                                    maximumLineCount: expanded ? 999 : 2
                                    elide: Text.ElideRight
                                }

                                // ✅ Copy SEED text button
                                Row {
                                    spacing: 8
                                    Rectangle {
                                        height: 26; width: copySeedTxt.width + 18; radius: 13
                                        color: "#1B3530"; border.color: c_green
                                        Text {
                                            id: copySeedTxt
                                            text: "Copy Original"
                                            color: c_green; font.pixelSize: 11
                                            anchors.centerIn: parent
                                        }
                                        MouseArea {
                                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                            onClicked: api.copyToClipboard(entry.seedText)
                                        }
                                    }
                                    Rectangle {
                                        height: 26; width: varBadge.width + 14; radius: 13
                                        color: "#6366F118"; border.color: "#6366F160"
                                        Text {
                                            id: varBadge
                                            text: variations.length + " variation" + (variations.length !== 1 ? "s" : "")
                                            color: c_accent; font.pixelSize: 11
                                            anchors.centerIn: parent
                                        }
                                    }
                                }
                            }

                            Column {
                                spacing: 6; anchors.verticalCenter: parent.verticalCenter

                                Rectangle {
                                    width: 36; height: 36; radius: 18
                                    color: expanded ? c_accent : "#283548"
                                    Text { text: expanded ? "▲" : "▼"; anchors.centerIn: parent; color: "white"; font.pixelSize: 13 }
                                    MouseArea {
                                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                        onClicked: expandedNote = expanded ? -1 : index
                                    }
                                }
                                Rectangle {
                                    width: 36; height: 36; radius: 18; color: "#3D1515"
                                    Text { text: "✕"; anchors.centerIn: parent; color: c_red; font.pixelSize: 14 }
                                    MouseArea {
                                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (expandedNote === index) expandedNote = -1
                                            api.deleteTextEntry(index)
                                        }
                                    }
                                }
                            }
                        }

                        // ── Expanded section ──────────────────
                        Column {
                            width: parent.width
                            visible: expanded
                            spacing: 10; topPadding: 14

                            Rectangle { width: parent.width; height: 1; color: c_border }

                            // Variations
                            Repeater {
                                model: noteCard.variations

                                Rectangle {
                                    id: varCard
                                    property int varIndex: index
                                    width: parent.width
                                    height: varCol.implicitHeight + 18
                                    color: c_deep; radius: 10; border.color: c_border

                                    Column {
                                        id: varCol
                                        anchors {
                                            left: parent.left; right: parent.right
                                            top: parent.top; margins: 12
                                        }
                                        spacing: 8

                                        Row {
                                            spacing: 8
                                            Rectangle {
                                                height: 22; width: bdg.width + 14; radius: 11
                                                color: "#6366F118"; border.color: c_accent
                                                Text { id: bdg; text: modelData.mode; color: c_accent; font.pixelSize: 11; anchors.centerIn: parent }
                                            }
                                            Text { text: modelData.timestamp; color: c_muted; font.pixelSize: 11; anchors.verticalCenter: parent.verticalCenter }
                                        }

                                        Text {
                                            text: modelData.text; color: c_text
                                            font.pixelSize: 13; wrapMode: Text.WordWrap
                                            width: parent.width
                                        }

                                        Row {
                                            spacing: 8
                                            Rectangle {
                                                height: 30; width: 78; radius: 8
                                                color: "#1B3530"; border.color: c_green
                                                Text { text: "Copy"; anchors.centerIn: parent; color: c_green; font.pixelSize: 12 }
                                                MouseArea {
                                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                    onClicked: api.copyToClipboard(modelData.text)
                                                }
                                            }
                                            Rectangle {
                                                height: 30; width: 78; radius: 8
                                                color: "#3D1515"; border.color: c_red
                                                Text { text: "Delete"; anchors.centerIn: parent; color: c_red; font.pixelSize: 12 }
                                                MouseArea {
                                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                    onClicked: api.deleteVariation(noteCard.noteIndex, varCard.varIndex)
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            // Generate more
                            Column {
                                width: parent.width; spacing: 8
                                Text { text: "Generate More"; color: c_muted; font.pixelSize: 12; font.bold: true }

                                Row {
                                    width: parent.width; spacing: 8
                                    Repeater {
                                        model: ["Banglish", "Bangla", "English"]

                                        Rectangle {
                                            property string btnMode: modelData
                                            property bool   busy:    generatingFor === noteCard.noteIndex && generatingMode === btnMode
                                            height: 38
                                            width: Math.floor((noteCard.width - 28 - 16) / 3)
                                            radius: 8
                                            color: busy ? c_accent : "#283548"
                                            border.color: c_accent

                                            Text { text: btnMode; anchors.centerIn: parent; color: "white"; font.pixelSize: 12; visible: !busy }
                                            BusyIndicator { anchors.centerIn: parent; running: busy; visible: busy; width: 22; height: 22 }

                                            MouseArea {
                                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                enabled: !api.isLoading
                                                onClicked: {
                                                    generatingFor  = noteCard.noteIndex
                                                    generatingMode = btnMode
                                                    api.generate(noteCard.entry.seedText, btnMode, noteCard.noteIndex)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ╔══════════════════════════════════════════════════════╗
        // ║  YOUTUBE PAGE                                        ║
        // ╚══════════════════════════════════════════════════════╝
        Item {
            Rectangle {
                id: ytHeader
                width: parent.width; height: 66; color: c_surface; z: 2
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: c_border }
                Text {
                    text: "YouTube Links"
                    anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 20 }
                    color: c_text; font.bold: true; font.pixelSize: 22
                }
                Rectangle {
                    width: 42; height: 42; radius: 21; color: c_red
                    anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                    Text { text: "+"; anchors.centerIn: parent; color: "white"; font.pixelSize: 28; font.bold: true }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: { addYtOverlay.reset(); addYtOverlay.visible = true }
                    }
                }
            }

            Column {
                anchors.centerIn: parent
                visible: api.youtubeEntries.length === 0; spacing: 12
                Text { text: "▶"; font.pixelSize: 52; color: c_red; anchors.horizontalCenter: parent.horizontalCenter }
                Text { text: "No YouTube links saved"; color: c_muted; font.pixelSize: 17; anchors.horizontalCenter: parent.horizontalCenter }
                Text { text: "Tap + to save a video"; color: c_muted; font.pixelSize: 13; anchors.horizontalCenter: parent.horizontalCenter }
            }

            ListView {
                id: ytList
                anchors {
                    top: ytHeader.bottom; left: parent.left
                    right: parent.right; bottom: parent.bottom
                }
                topMargin: 12; bottomMargin: 80
                leftMargin: 12; rightMargin: 12
                spacing: 10; clip: true
                model: api.youtubeEntries

                delegate: Rectangle {
                    width: ytList.width - 24
                    color: c_card; radius: 14; border.color: c_border
                    height: ytInner.implicitHeight + 20

                    Column {
                        id: ytInner
                        anchors {
                            left: parent.left; right: parent.right
                            top: parent.top; margins: 14
                        }
                        spacing: 10

                        Row {
                            width: parent.width; spacing: 12

                            Rectangle {
                                width: 116; height: 66; radius: 8
                                color: "#0D1117"; clip: true

                                Image {
                                    id: thumb
                                    anchors.fill: parent
                                    fillMode: Image.PreserveAspectCrop
                                    source: modelData.videoId !== ""
                                        ? "https://img.youtube.com/vi/" + modelData.videoId + "/hqdefault.jpg"
                                        : ""
                                }
                                Rectangle {
                                    anchors.fill: parent; color: "#00000055"
                                    visible: thumb.status === Image.Ready
                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 30; height: 30; radius: 15; color: c_red
                                        Text { text: "▶"; anchors.centerIn: parent; color: "white"; font.pixelSize: 12 }
                                    }
                                }
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 38; height: 38; radius: 19; color: c_red
                                    visible: thumb.status !== Image.Ready
                                    Text { text: "▶"; anchors.centerIn: parent; color: "white"; font.pixelSize: 16 }
                                }
                            }

                            Column {
                                width: parent.width - 128; spacing: 4
                                anchors.verticalCenter: parent.verticalCenter
                                Text { text: modelData.name !== "" ? modelData.name : "Untitled"; color: c_text; font.bold: true; font.pixelSize: 14; width: parent.width; elide: Text.ElideRight }
                                Text { text: modelData.url; color: c_accent; font.pixelSize: 11; width: parent.width; elide: Text.ElideRight }
                                Text { text: modelData.timestamp; color: c_muted; font.pixelSize: 11 }
                            }
                        }

                        Rectangle {
                            width: parent.width; radius: 8; color: c_deep; border.color: c_border
                            height: prevTxt.implicitHeight + 18
                            Text {
                                id: prevTxt
                                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
                                text: modelData.copyText; color: c_muted
                                font.pixelSize: 12; wrapMode: Text.WordWrap
                                maximumLineCount: 3; elide: Text.ElideRight
                            }
                        }

                        Row {
                            width: parent.width; spacing: 8
                            Rectangle {
                                height: 38; width: parent.width * 0.62; radius: 8
                                color: "#1B3530"; border.color: c_green
                                Text { text: "Copy Text + Link"; anchors.centerIn: parent; color: c_green; font.pixelSize: 12 }
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: api.copyToClipboard(modelData.copyText)
                                }
                            }
                            Rectangle {
                                height: 38; width: parent.width - parent.width * 0.62 - 8; radius: 8
                                color: "#3D1515"; border.color: c_red
                                Text { text: "Delete"; anchors.centerIn: parent; color: c_red; font.pixelSize: 12 }
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: api.deleteYoutubeEntry(index)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ══════════════════════════════════════════════════════════════
    // BOTTOM NAV
    // ══════════════════════════════════════════════════════════════
    Rectangle {
        id: bottomNav
        anchors { bottom: parent.bottom; left: parent.left; right: parent.right }
        height: 64; color: c_surface
        property int currentIndex: 0
        Rectangle { anchors.top: parent.top; width: parent.width; height: 1; color: c_border }

        Row {
            anchors.fill: parent
            Repeater {
                model: [{ icon: "📝", label: "Notes" }, { icon: "▶", label: "YouTube" }]
                Item {
                    width: bottomNav.width / 2; height: 64
                    Rectangle {
                        anchors.top: parent.top; anchors.horizontalCenter: parent.horizontalCenter
                        width: 36; height: 3; radius: 2; color: c_accent
                        visible: bottomNav.currentIndex === index
                    }
                    Column {
                        anchors.centerIn: parent; spacing: 3
                        Text {
                            text: modelData.icon; font.pixelSize: 22
                            anchors.horizontalCenter: parent.horizontalCenter
                            opacity: bottomNav.currentIndex === index ? 1 : 0.4
                        }
                        Text {
                            text: modelData.label
                            color: bottomNav.currentIndex === index ? c_accent : c_muted
                            font.pixelSize: 11
                            font.bold: bottomNav.currentIndex === index
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }
                    MouseArea { anchors.fill: parent; onClicked: bottomNav.currentIndex = index }
                }
            }
        }
    }

    // ══════════════════════════════════════════════════════════════
    // ADD TEXT OVERLAY
    // ══════════════════════════════════════════════════════════════
    Rectangle {
        id: addTextOverlay
        anchors.fill: parent; color: c_bg; visible: false; z: 10

        property bool   isGenerating:  false
        property string generatedText: ""
        property string generatedMode: ""

        function reset() {
            addName.text      = ""
            addSeed.text      = ""
            generatedText     = ""
            generatedMode     = ""
            isGenerating      = false
        }

        Column {
            anchors.fill: parent

            Rectangle {
                width: parent.width; height: 66; color: c_surface
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: c_border }
                Text {
                    text: "Add New Text"
                    anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 20 }
                    color: c_text; font.bold: true; font.pixelSize: 20
                }
                Rectangle {
                    width: 40; height: 40; radius: 20; color: "#283548"
                    anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                    Text { text: "✕"; anchors.centerIn: parent; color: c_text; font.pixelSize: 16 }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: addTextOverlay.visible = false
                    }
                }
            }

            ScrollView {
                width: parent.width; height: parent.height - 66
                clip: true; contentWidth: parent.width

                Column {
                    width: addTextOverlay.width; padding: 18; spacing: 20

                    Column {
                        width: parent.width - 36; spacing: 7
                        Text { text: "Name / Purpose (optional)"; color: c_muted; font.pixelSize: 13 }
                        Rectangle {
                            width: parent.width; height: 48; color: c_surface; radius: 10
                            border.color: addName.activeFocus ? c_accent : c_border
                            TextInput {
                                id: addName
                                anchors { fill: parent; margins: 14 }
                                color: c_text; font.pixelSize: 14; clip: true
                                Text { text: "e.g. Business promo, Morning greeting..."; color: c_muted; font.pixelSize: 14; visible: addName.text === "" }
                            }
                        }
                    }

                    Column {
                        width: parent.width - 36; spacing: 7
                        Text { text: "Your Text"; color: c_muted; font.pixelSize: 13 }
                        Rectangle {
                            width: parent.width; height: 130; color: c_surface; radius: 10
                            border.color: addSeed.activeFocus ? c_accent : c_border
                            TextEdit {
                                id: addSeed
                                anchors { fill: parent; margins: 14 }
                                color: c_text; font.pixelSize: 14; wrapMode: TextEdit.Wrap
                                Text { text: "Type or paste your text here..."; color: c_muted; font.pixelSize: 14; visible: addSeed.text === "" }
                                MouseArea { anchors.fill: parent; onClicked: addSeed.forceActiveFocus() }
                            }
                        }
                    }

                    Column {
                        width: parent.width - 36; spacing: 8
                        Text { text: "Generate in Language (optional)"; color: c_muted; font.pixelSize: 13 }
                        Row {
                            width: parent.width; spacing: 8
                            Repeater {
                                model: ["Banglish", "Bangla", "English"]
                                Rectangle {
                                    property string bMode: modelData
                                    property bool   busy:  addTextOverlay.isGenerating && addTextOverlay.generatedMode === bMode
                                    height: 42; width: Math.floor((parent.width - 16) / 3)
                                    radius: 10
                                    color: busy ? c_accent : c_surface
                                    border.color: c_accent
                                    Text { text: bMode; anchors.centerIn: parent; color: "white"; font.pixelSize: 13; visible: !busy }
                                    BusyIndicator { anchors.centerIn: parent; running: busy; visible: busy; width: 24; height: 24 }
                                    MouseArea {
                                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                        enabled: !api.isLoading && addSeed.text !== ""
                                        onClicked: {
                                            addTextOverlay.isGenerating  = true
                                            addTextOverlay.generatedMode = bMode
                                            api.generate(addSeed.text, bMode)
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            width: parent.width; radius: 10; color: c_surface; border.color: c_border
                            visible: addTextOverlay.generatedText !== ""
                            height: genResultTxt.implicitHeight + 20
                            Text {
                                id: genResultTxt
                                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                                text: addTextOverlay.generatedText
                                color: c_text; font.pixelSize: 14; wrapMode: Text.WordWrap
                            }
                        }
                    }

                    Row {
                        width: parent.width - 36; spacing: 8

                        Rectangle {
                            height: 48; width: Math.floor((parent.width - 16) / 3); radius: 10; color: "#283548"
                            Text { text: "Cancel"; anchors.centerIn: parent; color: c_text; font.pixelSize: 14 }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: addTextOverlay.visible = false
                            }
                        }
                        Rectangle {
                            height: 48; width: Math.floor((parent.width - 16) / 3); radius: 10
                            color: addSeed.text !== "" ? "#1B3530" : "#141E1C"
                            border.color: addSeed.text !== "" ? c_green : "#1B3530"
                            Text { text: "Copy"; anchors.centerIn: parent; color: c_green; font.pixelSize: 14; opacity: addSeed.text !== "" ? 1 : 0.35 }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                enabled: addSeed.text !== ""
                                onClicked: {
                                    api.copyToClipboard(addTextOverlay.generatedText !== "" ? addTextOverlay.generatedText : addSeed.text)
                                    addTextOverlay.visible = false
                                }
                            }
                        }
                        Rectangle {
                            height: 48; width: Math.floor((parent.width - 16) / 3); radius: 10
                            color: addSeed.text !== "" ? c_accent : "#283548"
                            Text { text: "Save"; anchors.centerIn: parent; color: "white"; font.bold: true; font.pixelSize: 14; opacity: addSeed.text !== "" ? 1 : 0.35 }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                enabled: addSeed.text !== ""
                                onClicked: {
                                    api.saveTextEntry(addName.text, addSeed.text)
                                    if (addTextOverlay.generatedText !== "")
                                        api.saveLastResultAsVariation(0, addTextOverlay.generatedMode)
                                    addTextOverlay.visible = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ══════════════════════════════════════════════════════════════
    // ADD YOUTUBE OVERLAY
    // ══════════════════════════════════════════════════════════════
    Rectangle {
        id: addYtOverlay
        anchors.fill: parent; color: c_bg; visible: false; z: 10

        function reset() { ytName.text = ""; ytUrl.text = ""; ytMsg.text = "" }

        Column {
            anchors.fill: parent

            Rectangle {
                width: parent.width; height: 66; color: c_surface
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: c_border }
                Text {
                    text: "Add YouTube Link"
                    anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 20 }
                    color: c_text; font.bold: true; font.pixelSize: 20
                }
                Rectangle {
                    width: 40; height: 40; radius: 20; color: "#283548"
                    anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                    Text { text: "✕"; anchors.centerIn: parent; color: c_text; font.pixelSize: 16 }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: addYtOverlay.visible = false
                    }
                }
            }

            ScrollView {
                width: parent.width; height: parent.height - 66
                clip: true; contentWidth: parent.width

                Column {
                    width: addYtOverlay.width; padding: 18; spacing: 20

                    Column {
                        width: parent.width - 36; spacing: 7
                        Text { text: "Name / Purpose"; color: c_muted; font.pixelSize: 13 }
                        Rectangle {
                            width: parent.width; height: 48; color: c_surface; radius: 10
                            border.color: ytName.activeFocus ? c_accent : c_border
                            TextInput {
                                id: ytName; anchors { fill: parent; margins: 14 }
                                color: c_text; font.pixelSize: 14; clip: true
                                Text { text: "e.g. Tutorial, Product review..."; color: c_muted; font.pixelSize: 14; visible: ytName.text === "" }
                            }
                        }
                    }

                    Column {
                        width: parent.width - 36; spacing: 7
                        Text { text: "YouTube URL"; color: c_muted; font.pixelSize: 13 }
                        Rectangle {
                            width: parent.width; height: 48; color: c_surface; radius: 10
                            border.color: ytUrl.activeFocus ? c_red : c_border
                            TextInput {
                                id: ytUrl; anchors { fill: parent; margins: 14 }
                                color: c_text; font.pixelSize: 14; clip: true
                                Text { text: "https://youtube.com/watch?v=..."; color: c_muted; font.pixelSize: 14; visible: ytUrl.text === "" }
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width - 36; height: 120
                        color: c_surface; radius: 10; clip: true
                        visible: ytUrl.text.length > 15

                        Image {
                            id: prevThumb; anchors.fill: parent
                            fillMode: Image.PreserveAspectCrop
                            source: {
                                var v = api.extractVideoId(ytUrl.text)
                                return v !== "" ? "https://img.youtube.com/vi/" + v + "/hqdefault.jpg" : ""
                            }
                        }
                        Rectangle {
                            anchors.fill: parent; color: "#00000044"
                            visible: prevThumb.status === Image.Ready
                            Rectangle {
                                anchors.centerIn: parent; width: 48; height: 48; radius: 24; color: c_red
                                Text { text: "▶"; anchors.centerIn: parent; color: "white"; font.pixelSize: 22 }
                            }
                        }
                        Text { anchors.centerIn: parent; text: "Invalid URL"; color: c_muted; visible: prevThumb.status === Image.Error }
                    }

                    Column {
                        width: parent.width - 36; spacing: 7
                        Text { text: "Message (link appended automatically)"; color: c_muted; font.pixelSize: 13 }
                        Rectangle {
                            width: parent.width; height: 100; color: c_surface; radius: 10
                            border.color: ytMsg.activeFocus ? c_accent : c_border
                            TextEdit {
                                id: ytMsg; anchors { fill: parent; margins: 14 }
                                color: c_text; font.pixelSize: 14; wrapMode: TextEdit.Wrap
                                Text { text: "e.g. Watch this for better understanding:"; color: c_muted; font.pixelSize: 14; visible: ytMsg.text === "" }
                                MouseArea { anchors.fill: parent; onClicked: ytMsg.forceActiveFocus() }
                            }
                        }
                        Rectangle {
                            width: parent.width
                            height: msgPrev.implicitHeight + 16
                            color: c_deep; radius: 8; border.color: c_border
                            visible: ytMsg.text !== "" && ytUrl.text !== ""
                            Text {
                                id: msgPrev
                                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
                                text: "Preview: " + ytMsg.text + " " + ytUrl.text
                                color: c_muted; font.pixelSize: 12; wrapMode: Text.WordWrap
                            }
                        }
                    }

                    Row {
                        width: parent.width - 36; spacing: 8
                        Rectangle {
                            height: 48; width: (parent.width - 8) / 2; radius: 10; color: "#283548"
                            Text { text: "Cancel"; anchors.centerIn: parent; color: c_text; font.pixelSize: 14 }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: addYtOverlay.visible = false
                            }
                        }
                        Rectangle {
                            height: 48; width: (parent.width - 8) / 2; radius: 10
                            color: ytUrl.text !== "" ? c_red : "#4A1515"
                            Text { text: "Save"; anchors.centerIn: parent; color: "white"; font.bold: true; font.pixelSize: 14; opacity: ytUrl.text !== "" ? 1 : 0.4 }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                enabled: ytUrl.text !== ""
                                onClicked: {
                                    var full = ytMsg.text !== "" ? ytMsg.text + " " + ytUrl.text : ytUrl.text
                                    api.addYoutubeEntry(ytName.text, ytUrl.text, full)
                                    addYtOverlay.visible = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    // ✅ Overlay permission removed — no Component.onCompleted
}
