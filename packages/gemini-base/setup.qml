// SPDX-License-Identifier: MIT
// The first start's pages, for the Gemini's 960x480 desktop: touch or keyboard. The answers
// go to setup, which has setup-apply carry them out.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Rectangle {
    id: root
    width: 960; height: 480
    color: "#15171c"
    property color ink: "#eceef2"
    property color dim: "#b3b8c2"
    property color line: "#4a4f5a"
    property color accent: "#9fc3f5"
    property int page: firstPage
    readonly property var layouts: JSON.parse(setup.layouts)
    readonly property var cities: JSON.parse(setup.cities)
    property string error: ""
    property string busy: ""            // the step that is running, which Continue waits for
    property string layout: "us"
    property var place: null            // the chosen row of setup.cities
    property string user: ""
    property bool keysDone: false
    property bool finishing: false

    readonly property var pages: [
        { icon: "", title: "Welcome", text: "Arch Linux on your Gemini PDA." },
        { icon: "", title: "Keyboard", text: "Choose the layout printed on your keys, then try it." },
        { icon: "", title: "Where you are", text: "This sets the clock, and the Wi-Fi rules of your country. If your city isn't listed, take the nearest one in your country." },
        { icon: "", title: "About you", text: "The password protects changes to your system. The desktop starts without asking for it." },
        { icon: "", title: "All set", text: "Join your Wi-Fi from the bar once the desktop is up. Ctrl+Alt+I shows every shortcut." }
    ]

    function go(to) { error = ""; busy = ""; page = to }
    function next() {
        error = ""
        switch (page) {
        case 0: setup.apply("keys"); go(1); break
        case 1: go(2); break
        case 2:
            if (!place) { error = "Choose a city."; return }
            busy = "zone"; setup.apply("zone", place.zone); break
        case 3:
            if (!/^[a-z_][a-z0-9_-]{0,31}$/.test(name.text)) { error = "Use lower case letters, digits, _ or - for the name."; name.forceActiveFocus(); return }
            if (secret.text === "") { error = "Enter a password."; secret.forceActiveFocus(); return }
            user = name.text; busy = "user"; setup.apply("user", user, secret.text); break
        case 4: finishing = true; finish(); break
        }
    }
    // The package keys are made while the pages are read; the desktop waits for them.
    function finish() { if (finishing && keysDone && busy === "") { busy = "finish"; setup.apply("finish", user) } }

    function settle() {
        if (page === 0 || page === 4) onward.forceActiveFocus()
        if (page === 1) tryKeys.forceActiveFocus()
        if (page === 2) search.forceActiveFocus()
        if (page === 3) name.forceActiveFocus()
    }
    onPageChanged: settle()
    Component.onCompleted: settle()

    Connections {
        target: setup
        function onApplied(step, worked, text) {
            if (step === "keys") { root.keysDone = true; if (!worked) console.warn(text); root.finish(); return }
            if (step === "keyboard") { if (!worked) root.error = text; return }
            if (step !== root.busy) return
            root.busy = ""
            if (step === "finish" && worked) { setup.leave(); return }
            if (step === "finish") root.finishing = false
            if (!worked) { root.error = text || "That didn't work. Try again."; return }
            if (step === "zone") { setup.apply("country", root.place.code); root.go(3) }
            if (step === "user") root.go(4)
        }
    }

    component Push: AbstractButton {
        id: push
        property bool primary: false
        implicitHeight: 44
        implicitWidth: Math.max(96, label.implicitWidth + 36)
        opacity: enabled ? 1 : 0.5
        background: Rectangle {
            radius: 8
            color: push.primary ? root.accent : push.pressed ? "#2b2e35" : "transparent"
            border.color: push.activeFocus ? "#ffffff" : push.primary ? root.accent : root.line
            border.width: push.activeFocus ? 2 : 1
        }
        contentItem: Text {
            id: label
            text: push.text; color: push.primary ? "#10233c" : root.ink
            font.pixelSize: 16; font.bold: push.primary
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        Keys.onReturnPressed: click()
    }
    component Field: TextField {
        id: field
        implicitHeight: 44
        Layout.fillWidth: true
        font.pixelSize: 16; color: root.ink; placeholderTextColor: "#8a909c"
        leftPadding: 14; rightPadding: 14; selectByMouse: true
        inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
        background: Rectangle { radius: 8; color: "#0f1115"; border.color: field.activeFocus ? root.accent : root.line; border.width: field.activeFocus ? 2 : 1 }
        onTextEdited: root.error = ""
        property bool goesOn: true
        onAccepted: if (goesOn && root.busy === "") root.next()
    }
    component Choice: ItemDelegate {
        id: choice
        property string icon_: ""
        property string note: ""
        property bool chosen: false
        width: ListView.view ? ListView.view.width - 14 : implicitWidth
        height: 46
        background: Rectangle {
            radius: 8
            color: choice.chosen ? "#24344a" : choice.pressed ? "#2b2e35" : "transparent"
            border.color: choice.ListView.isCurrentItem && choice.ListView.view.activeFocus ? "#ffffff" : choice.chosen ? root.accent : "#2b2e35"
        }
        contentItem: RowLayout {
            spacing: 12
            Text { text: choice.icon_; font.family: "noctalia-tabler"; font.pixelSize: 20; color: root.accent }
            Text { text: choice.text; color: root.ink; font.pixelSize: 16; elide: Text.ElideRight; Layout.fillWidth: true }
            Text { text: choice.note; color: root.dim; font.pixelSize: 14 }
        }
        onClicked: root.error = ""
    }
    component Choices: ListView {
        Layout.fillWidth: true; Layout.fillHeight: true
        clip: true; spacing: 6; boundsBehavior: Flickable.StopAtBounds
        activeFocusOnTab: true
        Keys.onReturnPressed: if (currentItem) currentItem.click()
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
    }

    Rectangle {
        id: side
        width: 330; height: parent.height; color: "#1c1f26"
        ColumnLayout {
            anchors { fill: parent; margins: 28 }
            spacing: 10
            Text { text: root.pages[root.page].icon; font.family: "noctalia-tabler"; font.pixelSize: 40; color: root.accent }
            Text { text: root.pages[root.page].title; font.pixelSize: 28; font.bold: true; color: root.ink; Layout.topMargin: 8 }
            Text { text: root.pages[root.page].text; font.pixelSize: 16; lineHeight: 1.35; color: root.dim; wrapMode: Text.WordWrap; Layout.fillWidth: true }
            Item { Layout.fillHeight: true }
            Row {
                spacing: 7
                Repeater {
                    model: root.pages.length
                    Rectangle { width: index === root.page ? 22 : 8; height: 8; radius: 4; color: index === root.page ? root.accent : root.line }
                }
            }
        }
    }

    ColumnLayout {
        anchors { left: side.right; right: parent.right; top: parent.top; bottom: parent.bottom; margins: 24 }
        spacing: 10

        StackLayout {
            currentIndex: root.page
            Layout.fillWidth: true; Layout.fillHeight: true

            ColumnLayout {
                spacing: 18
                Item { Layout.fillHeight: true }
                Text {
                    Layout.fillWidth: true; wrapMode: Text.WordWrap; color: root.ink; font.pixelSize: 18; lineHeight: 1.45
                    text: "This is unfinished software, and you use it at your own risk. It has been tested on one Gemini. It can lose your data, stop working or damage your device. It comes with no warranty and no promise of support."
                }
                Text {
                    Layout.fillWidth: true; wrapMode: Text.WordWrap; color: root.dim; font.pixelSize: 18; lineHeight: 1.45
                    text: "Don't rely on it for calls, alarms or anything important."
                }
                Item { Layout.fillHeight: true }
            }

            ColumnLayout {
                spacing: 12
                Choices {
                    id: layoutList
                    model: root.layouts
                    delegate: Choice {
                        required property var modelData
                        icon_: ""; text: modelData.name; chosen: root.layout === modelData.code
                        onClicked: { root.layout = modelData.code; setup.apply("keyboard", modelData.code); tryKeys.clear(); tryKeys.forceActiveFocus() }
                    }
                }
                Field { id: tryKeys; placeholderText: "Try your keys here" }
            }

            ColumnLayout {
                spacing: 12
                Field {
                    id: search
                    placeholderText: "Search for a city or a country"
                    Keys.onDownPressed: { cityList.currentIndex = 0; cityList.forceActiveFocus() }
                    // Enter takes the first match, and once more goes on.
                    goesOn: false
                    onAccepted: {
                        if (root.place && cityList.model.some(c => c.zone === root.place.zone)) root.next()
                        else if (cityList.count > 0) root.place = cityList.model[0]
                    }
                    onTextChanged: {
                        const wanted = text.trim().toLowerCase()
                        cityList.model = root.cities.filter(c => c.city.toLowerCase().startsWith(wanted) || c.country.toLowerCase().startsWith(wanted))
                        if (root.place && !cityList.model.some(c => c.zone === root.place.zone)) root.place = null
                    }
                }
                Choices {
                    id: cityList
                    model: root.cities
                    delegate: Choice {
                        required property var modelData
                        icon_: ""; text: modelData.city; note: modelData.country
                        chosen: root.place !== null && root.place.zone === modelData.zone
                        onClicked: root.place = modelData
                    }
                    Text { visible: cityList.count === 0; anchors.centerIn: parent; color: root.dim; font.pixelSize: 16; text: "No match. Try your country's name." }
                }
            }

            ColumnLayout {
                spacing: 8
                Item { Layout.fillHeight: true }
                Text { text: "User name"; color: root.dim; font.pixelSize: 15 }
                Field { id: name; goesOn: false; maximumLength: 32; onAccepted: secret.forceActiveFocus() }
                Text { text: "Password"; color: root.dim; font.pixelSize: 15; Layout.topMargin: 10 }
                RowLayout {
                    spacing: 8
                    Field { id: secret; echoMode: showSecret.checked ? TextInput.Normal : TextInput.Password }
                    Push { id: showSecret; checkable: true; text: checked ? "Hide" : "Show" }
                }
                Item { Layout.fillHeight: true }
            }

            ColumnLayout {
                spacing: 0
                Item { Layout.fillHeight: true }
                Repeater {
                    model: [["Open an app", "Side key, or Ctrl+Alt+Space"], ["Terminal", "Ctrl+Alt+T"], ["Close a window", "Ctrl+Alt+Q"],
                            ["Choose a Wi-Fi network", "Ctrl+Alt+N"], ["Type the symbols on the keys", "Fn"], ["Start Gemian instead", "Switch on without the side key"]]
                    Item {
                        required property var modelData
                        Layout.fillWidth: true; implicitHeight: 46
                        Text { anchors.verticalCenter: parent.verticalCenter; text: modelData[0]; color: root.ink; font.pixelSize: 16 }
                        Text { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: modelData[1]; color: root.accent; font.pixelSize: 16 }
                        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#2b2e35" }
                    }
                }
                Item { Layout.fillHeight: true }
            }
        }

        Text { text: root.error; visible: text !== ""; color: "#ffb4ab"; font.pixelSize: 15; wrapMode: Text.WordWrap; Layout.fillWidth: true }

        RowLayout {
            spacing: 10
            Push {
                text: root.page === 0 ? "Switch off" : "Back"
                visible: root.page < 4
                enabled: root.busy === ""
                onClicked: root.page === 0 ? setup.switch_off() : root.go(root.page - 1)
            }
            Item { Layout.fillWidth: true }
            Push {
                id: onward
                primary: true
                enabled: root.busy === "" && !root.finishing
                text: root.finishing ? "Starting" : root.busy !== "" ? "One moment"
                    : ["Accept and continue", "Continue", "Continue", "Continue", "Start the desktop"][root.page]
                onClicked: root.next()
            }
        }
    }
}
