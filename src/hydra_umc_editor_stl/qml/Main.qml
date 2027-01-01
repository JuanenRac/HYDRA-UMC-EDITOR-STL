// =============================================================================
// HYDRA-UMC-EDITOR-STL - Qt Quick visual desktop shell: Main.qml
// Copyright (C) 2026 JuanenRac (Electro Hobby 3D) <electrohobby3d@gmail.com>
// GPL-3.0-or-later - see LICENSE
// =============================================================================
// Same real visual language HYDRA-UMC-UPDATER's own Main.qml established
// for this ecosystem's PC tools (dark canvas, cyan/blue/amber/red accents,
// Bahnschrift type, GameButton/GameCombo/SectionPanel components) - reused
// here verbatim, not restyled, per the project owner's own request that
// this app "use the same UI base as UPDATER". Every list/status value
// below comes straight from qt_gui.py's real EditorBridge - no row here
// is invented in QML.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import QtQuick.VectorImage
import QtQuick3D
import HydraUmcEditorStl

ApplicationWindow {
    id: window
    width: 1500
    height: 900
    minimumWidth: 1100
    minimumHeight: 680
    visible: true
    visibility: Window.Maximized
    title: backend.text("window_title")
    color: "#07111e"

    property string languageTick: backend.language
    property color canvasColor: "#07111e"
    property color panel: "#101d30"
    property color panelAlt: "#14253b"
    property color border: "#294965"
    property color textPrimary: "#edf7ff"
    property color textMuted: "#91a8bd"
    property color cyan: "#38d4e6"
    property color blue: "#397dff"
    property color green: "#43db9b"
    property color amber: "#f3ba55"
    property color red: "#ee6b80"

    // "select" (plain click-to-pick, the default) or "move" (shows the
    // real drag gizmo on the currently selected part) - the floating
    // viewer toolbar's own Mover button toggles this.
    property string toolMode: "select"

    function ui(key) {
        var ignored = languageTick
        return backend.text(key)
    }

    component LabelText: Text {
        color: window.textPrimary
        font.family: "Bahnschrift"
        font.pixelSize: 12
        renderType: Text.QtRendering
    }

    component SectionPanel: Rectangle {
        color: window.panel
        radius: 16
        border.width: 1
        border.color: window.border
    }

    component GameButton: Button {
        id: gameButton
        property color accent: window.blue
        implicitHeight: 40
        hoverEnabled: true
        font.family: "Bahnschrift"
        font.pixelSize: 12
        font.bold: true
        contentItem: Text {
            text: gameButton.text
            color: gameButton.enabled ? "#f5fbff" : "#6d8294"
            font: gameButton.font
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        background: Rectangle {
            radius: 10
            border.width: 1
            border.color: gameButton.enabled ? Qt.lighter(gameButton.accent, gameButton.hovered ? 1.28 : 1.08) : "#25384b"
            color: !gameButton.enabled ? "#122031" : (gameButton.down ? Qt.darker(gameButton.accent, 1.38) : (gameButton.hovered ? Qt.lighter(gameButton.accent, 1.14) : gameButton.accent))
            Behavior on color { ColorAnimation { duration: 130 } }
            Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; height: 1; radius: 1; color: gameButton.enabled ? "#9eeeff" : "#34495c"; opacity: 0.55 }
        }
    }

    component GameCombo: ComboBox {
        id: gameCombo
        implicitHeight: 40
        font.family: "Bahnschrift"
        font.pixelSize: 12
        contentItem: Text {
            leftPadding: 13
            rightPadding: 34
            text: gameCombo.displayText
            color: "#edf7ff"
            font: gameCombo.font
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        indicator: Text {
            x: gameCombo.width - width - 13
            y: (gameCombo.height - height) / 2 - 1
            text: "⌄"
            color: window.cyan
            font.family: "Bahnschrift"
            font.pixelSize: 20
        }
        background: Rectangle {
            radius: 10
            color: gameCombo.pressed ? "#1a3954" : (gameCombo.hovered ? "#19334d" : "#12263a")
            border.width: 1
            border.color: gameCombo.hovered ? "#3dcce0" : "#315773"
            Behavior on color { ColorAnimation { duration: 120 } }
        }
        delegate: ItemDelegate {
            width: gameCombo.width
            height: 39
            contentItem: Text {
                text: modelData.label || modelData
                color: "#edf7ff"
                font.family: "Bahnschrift"
                font.pixelSize: 12
                verticalAlignment: Text.AlignVCenter
                leftPadding: 13
            }
            background: Rectangle { color: highlighted ? "#23516e" : "#10243a" }
        }
        popup: Popup {
            y: gameCombo.height + 5
            width: gameCombo.width
            implicitHeight: contentItem.implicitHeight
            padding: 1
            contentItem: ListView {
                clip: true
                implicitHeight: contentHeight
                model: gameCombo.popup.visible ? gameCombo.delegateModel : null
                currentIndex: gameCombo.highlightedIndex
            }
            background: Rectangle { radius: 10; color: "#10243a"; border.width: 1; border.color: "#3dcce0" }
        }
    }

    // The eye of a password field: it sits inside the field, shows what was typed on a press and hides it again on the next; its label says what the next press does.
    component EyeButton: ToolButton {
        property bool revealed: false
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        text: revealed ? "\uD83D\uDE48" : "\uD83D\uDC41"
        flat: true
        focusPolicy: Qt.TabFocus
        Accessible.name: ui(revealed ? "push_hide_password" : "push_show_password")
        ToolTip.visible: hovered
        ToolTip.text: Accessible.name
        onClicked: revealed = !revealed
    }

    component GameField: TextField {
        id: gameField
        implicitHeight: 38
        font.family: "Bahnschrift"
        font.pixelSize: 12
        color: window.textPrimary
        selectByMouse: true
        background: Rectangle {
            radius: 8
            color: "#0c1b2b"
            border.width: 1
            border.color: gameField.activeFocus ? window.cyan : window.border
        }
    }

    component ListLabel: LabelText {
        color: window.textMuted
        font.pixelSize: 10
        font.bold: true
        font.letterSpacing: 1
        text: text.toUpperCase()
    }

    component AboutInfoRow: Rectangle {
        property string label: ""
        property string value: ""
        property color valueColor: window.textPrimary
        Layout.fillWidth: true
        implicitHeight: 34
        radius: 8
        color: "#07111e"
        border.width: 1
        border.color: window.border
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            LabelText { text: label.toUpperCase(); color: window.textMuted; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
            Item { Layout.fillWidth: true }
            LabelText { text: value; color: valueColor; font.pixelSize: 11 }
        }
    }

    FolderDialog {
        id: rootDialog
        title: ui("browse_button")
        onAccepted: backend.setEcosystemRoot(selectedFolder.toString())
    }

    FileDialog {
        id: replaceDialog
        title: ui("btn_choose_replacement")
        nameFilters: ["STL files (*.stl *.STL)"]
        onAccepted: backend.replaceSelectedPart(selectedFile.toString())
    }

    FileDialog {
        id: addDialog
        title: ui("btn_choose_new_part")
        nameFilters: ["STL files (*.stl *.STL)"]
        onAccepted: {
            addFileField.text = selectedFile.toString()
        }
    }

    Dialog {
        id: aboutDialog
        modal: true
        anchors.centerIn: parent
        width: 440
        padding: 24
        background: Rectangle { color: window.panel; radius: 16; border.color: window.border; border.width: 1 }
        contentItem: ColumnLayout {
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                Rectangle {
                    Layout.preferredWidth: 88; Layout.preferredHeight: 88; radius: 20
                    color: "#0e3045"; border.width: 1; border.color: "#2d7695"
                    VectorImage {
                        anchors.fill: parent; anchors.margins: 10
                        source: "../../../images/HYDRA_UMC_ICON.svg"
                        preferredRendererType: VectorImage.CurveRenderer
                        animations.loops: Animation.Infinite
                        animations.paused: false
                    }
                }
                Item { Layout.fillWidth: true }
            }

            LabelText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: "HYDRA<font color=\"" + window.green + "\">-UM</font><font color=\"" + window.red + "\">C</font> <font color=\"" + window.cyan + "\">EDITOR STL</font>"
                textFormat: Text.RichText
                font.pixelSize: 20
                font.bold: true
                font.letterSpacing: 1
            }
            LabelText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: ui("about_tagline")
                color: window.cyan
                font.pixelSize: 12
                font.bold: true
            }
            LabelText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: ui("about_description")
                color: window.textMuted
                font.pixelSize: 11
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.topMargin: 6
                spacing: 4
                AboutInfoRow { label: ui("about_version_label"); value: backend.appVersion }
                AboutInfoRow { label: ui("about_author_label"); value: "JuanenRac (Electro Hobby 3D)" }
                AboutInfoRow {
                    label: ui("about_email_label")
                    valueColor: window.cyan
                    value: "electrohobby3d@gmail.com"
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.openUrlExternally("mailto:electrohobby3d@gmail.com") }
                }
                AboutInfoRow { label: ui("about_license_label"); value: ui("about_license") }
            }

            RowLayout { Layout.fillWidth: true; Layout.topMargin: 8
                GameButton { text: ui("open_github_button"); Layout.preferredWidth: 230; accent: "#264966"; onClicked: Qt.openUrlExternally("https://github.com/JuanenRac/HYDRA-UMC-EDITOR-STL") }
                Item { Layout.fillWidth: true }
                GameButton { text: ui("about_close_button"); Layout.preferredWidth: 152; accent: window.cyan; onClicked: aboutDialog.close() }
            }
        }
    }

    Dialog {
        id: removeConfirmDialog
        modal: true
        anchors.centerIn: parent
        width: 420
        padding: 22
        background: Rectangle { color: window.panel; radius: 16; border.color: window.border; border.width: 1 }
        contentItem: ColumnLayout {
            spacing: 14
            LabelText { text: ui("msg_remove_confirm").replace("{name}", backend.selectedPart); wrapMode: Text.WordWrap; Layout.fillWidth: true }
            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                GameButton { text: "Cancel"; accent: "#264966"; onClicked: removeConfirmDialog.close() }
                GameButton {
                    text: ui("btn_remove_part")
                    accent: window.red
                    onClicked: { backend.removeSelectedPart(); removeConfirmDialog.close() }
                }
            }
        }
    }

    Dialog {
        id: trashDialog
        property var entries: []
        modal: true
        anchors.centerIn: parent
        width: 480
        padding: 22
        background: Rectangle { color: window.panel; radius: 16; border.color: window.border; border.width: 1 }
        contentItem: ColumnLayout {
            spacing: 10
            LabelText { text: ui("trash_title"); font.bold: true; Layout.fillWidth: true }
            LabelText { text: ui("trash_note"); wrapMode: Text.WordWrap; Layout.fillWidth: true }
            LabelText { visible: trashDialog.entries.length === 0; text: ui("msg_trash_is_empty"); Layout.fillWidth: true }
            ListView {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(240, contentHeight)
                clip: true
                model: trashDialog.entries
                delegate: RowLayout {
                    width: ListView.view.width
                    LabelText { text: modelData.original + "  " + modelData.stamp; elide: Text.ElideMiddle; Layout.fillWidth: true }
                    GameButton {
                        visible: backend.diffOverlayEnabled
                        text: ui("btn_compare")
                        accent: "#e0a030"
                        onClicked: { backend.showTrashOverlay(modelData.entry); trashDialog.close() }
                    }
                    GameButton {
                        text: ui("btn_restore")
                        accent: window.green
                        onClicked: { backend.restoreTrashEntry(modelData.entry); trashDialog.entries = backend.trashEntries() }
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                GameButton {
                    text: ui("btn_empty_trash")
                    accent: window.red
                    enabled: trashDialog.entries.length > 0
                    onClicked: emptyTrashConfirm.open()
                }
                Item { Layout.fillWidth: true }
                GameButton {
                    visible: backend.diffOverlayEnabled && backend.overlayPath !== ""
                    text: ui("btn_clear_compare")
                    accent: "#264966"
                    onClicked: backend.clearOverlay()
                }
                GameButton { text: "OK"; accent: "#264966"; onClicked: trashDialog.close() }
            }
        }
    }

    Dialog {
        id: emptyTrashConfirm
        modal: true
        anchors.centerIn: parent
        width: 420
        padding: 22
        background: Rectangle { color: window.panel; radius: 16; border.color: window.border; border.width: 1 }
        contentItem: ColumnLayout {
            spacing: 14
            LabelText { text: ui("msg_trash_empty_confirm"); wrapMode: Text.WordWrap; Layout.fillWidth: true }
            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                GameButton { text: "Cancel"; accent: "#264966"; onClicked: emptyTrashConfirm.close() }
                GameButton {
                    text: ui("btn_empty_trash")
                    accent: window.red
                    onClicked: { backend.emptyTrash(true); trashDialog.entries = backend.trashEntries(); emptyTrashConfirm.close() }
                }
            }
        }
    }

    Dialog {
        id: pushDialog
        modal: true
        onOpened: pushWarningsLabel.text = backend.pushWarnings(pushCategoryField.text)
        anchors.centerIn: parent
        width: 420
        padding: 22
        background: Rectangle { color: window.panel; radius: 16; border.color: window.border; border.width: 1 }
        contentItem: ColumnLayout {
            spacing: 10
            LabelText { text: ui("push_dialog_title"); font.bold: true; font.pixelSize: 14; color: window.cyan }

            ListLabel { text: ui("push_host_label") }
            RowLayout {
                Layout.fillWidth: true
                GameField { id: pushHostField; text: "192.168.1.100"; Layout.fillWidth: true }
                ListLabel { text: ui("push_port_label") }
                GameField { id: pushPortField; text: "3000"; Layout.preferredWidth: 70 }
            }
            GameField { id: pushUsernameField; Layout.fillWidth: true; placeholderText: ui("push_username_placeholder") }
            GameField { id: pushPasswordField; Layout.fillWidth: true; placeholderText: ui("push_password_placeholder"); echoMode: pwEye1.revealed ? TextInput.Normal : TextInput.Password; rightPadding: 44; EyeButton { id: pwEye1 } }
            ListLabel { text: ui("push_category_label") }
            GameField { id: pushCategoryField; Layout.fillWidth: true; onEditingFinished: pushWarningsLabel.text = backend.pushWarnings(text) }
            RowLayout {
                Layout.fillWidth: true
                CheckBox { id: pushOverwriteCheck; text: ui("push_overwrite_checkbox") }
            }
            RowLayout {
                Layout.fillWidth: true
                CheckBox { id: pushForceCheck; checked: false; text: ui("push_force_checkbox") }
            }
            LabelText {
                id: pushWarningsLabel
                visible: text.length > 0
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
                color: window.amber
                font.pixelSize: 10
            }
            RowLayout {
                Layout.fillWidth: true
                CheckBox { id: pushConfirmCheck; checked: false; text: ui("push_confirm_checkbox") }
            }
            LabelText {
                text: backend.pushStatus
                visible: backend.pushStatus.length > 0
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
                color: window.textMuted
                font.pixelSize: 10
            }
            RowLayout {
                Layout.fillWidth: true
                GameButton { text: ui("push_close_button"); accent: "#264966"; onClicked: pushDialog.close() }
                Item { Layout.fillWidth: true }
                GameButton {
                    text: backend.pushBusy ? "..." : ui("push_button")
                    accent: window.blue
                    enabled: !backend.pushBusy && pushConfirmCheck.checked
                    onClicked: backend.pushToServer(
                        pushHostField.text, parseInt(pushPortField.text) || 3000,
                        pushUsernameField.text, pushPasswordField.text,
                        pushCategoryField.text, pushOverwriteCheck.checked, pushForceCheck.checked, pushConfirmCheck.checked
                    )
                }
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 28
        anchors.rightMargin: 28
        anchors.topMargin: 22
        anchors.bottomMargin: 18
        spacing: 16

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 78
            spacing: 16
            Rectangle {
                width: 54; height: 54; radius: 16
                color: "#0e3045"; border.width: 1; border.color: "#2d7695"
                VectorImage {
                    anchors.fill: parent
                    anchors.margins: 5
                    source: "../../../images/HYDRA_UMC_ICON.svg"
                    preferredRendererType: VectorImage.CurveRenderer
                    animations.loops: Animation.Infinite
                    animations.paused: false
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                LabelText { text: "HYDRA-UMC"; color: window.cyan; font.pixelSize: 13; font.bold: true; font.letterSpacing: 1.2 }
                LabelText { text: "EDITOR STL"; font.pixelSize: 27; font.bold: true; font.letterSpacing: 1.1 }
                LabelText { text: backend.ecosystemRoot ? ui("ecosystem_root_label").replace("{path}", backend.ecosystemRoot) : ui("ecosystem_root_unset"); color: window.textMuted; font.pixelSize: 13 }
            }
            GameButton { text: ui("browse_button"); Layout.preferredWidth: 150; accent: window.cyan; onClicked: rootDialog.open() }
            LabelText { text: ui("lang_label"); color: window.textMuted; font.pixelSize: 12 }
            GameCombo {
                id: languageCombo
                Layout.preferredWidth: 145
                model: backend.availableLanguages
                textRole: "label"
                valueRole: "code"
                Component.onCompleted: {
                    for (var i = 0; i < model.length; ++i) if (model[i].code === backend.language) currentIndex = i
                }
                onActivated: backend.setLanguage(model[currentIndex].code)
            }
            GameButton { text: ui("menu_about"); Layout.preferredWidth: 110; accent: "#264966"; onClicked: aboutDialog.open() }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            // --- left column: library / category / model / parts -------
            SectionPanel {
                Layout.preferredWidth: 420
                Layout.fillHeight: true
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10

                    ListLabel { text: ui("library_label") }
                    GameCombo {
                        Layout.fillWidth: true
                        model: backend.libraries
                        Component.onCompleted: currentIndex = model.indexOf(backend.selectedLibrary)
                        onActivated: backend.selectLibrary(model[currentIndex])
                    }

                    ListLabel { text: ui("category_label") }
                    GameCombo {
                        id: categoryCombo
                        Layout.fillWidth: true
                        model: backend.categories
                        onActivated: backend.selectCategory(model[currentIndex])
                        Connections {
                            target: backend
                            function onCategoriesChanged() { categoryCombo.currentIndex = -1 }
                        }
                    }

                    ListLabel { text: ui("model_label") }
                    GameCombo {
                        id: modelCombo
                        Layout.fillWidth: true
                        model: backend.models
                        onActivated: backend.selectModel(model[currentIndex])
                        Connections {
                            target: backend
                            function onModelsChanged() { modelCombo.currentIndex = -1 }
                        }
                    }

                    Rectangle { Layout.fillWidth: true; height: 1; color: window.border }

                    RowLayout {
                        Layout.fillWidth: true
                        ListLabel { text: ui("col_part"); Layout.fillWidth: true }
                        ListLabel { text: ui("col_size"); Layout.preferredWidth: 80 }
                        ListLabel { text: ui("col_editable"); Layout.preferredWidth: 60 }
                    }

                    ListView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        model: backend.parts
                        delegate: Rectangle {
                            width: ListView.view.width
                            height: 34
                            radius: 6
                            color: modelData.filename === backend.selectedPart ? "#1c3b52" : "transparent"
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 6
                                anchors.rightMargin: 6
                                LabelText { text: modelData.filename; Layout.fillWidth: true; elide: Text.ElideMiddle }
                                LabelText { text: modelData.sizeBytes + " B"; color: window.textMuted; Layout.preferredWidth: 80; font.pixelSize: 10 }
                                LabelText { text: modelData.editable ? "✓" : "—"; color: modelData.editable ? window.green : window.textMuted; Layout.preferredWidth: 60 }
                                Rectangle {
                                    Layout.preferredWidth: 26
                                    Layout.preferredHeight: 26
                                    radius: 6
                                    color: rowDeleteArea.containsMouse ? "#4a2530" : "transparent"
                                    Image {
                                        anchors.centerIn: parent
                                        width: 16
                                        height: 16
                                        source: "icons/delete.svg"
                                        sourceSize: Qt.size(32, 32)
                                    }
                                    MouseArea {
                                        id: rowDeleteArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        ToolTip.visible: containsMouse
                                        ToolTip.delay: 300
                                        ToolTip.text: ui("toolbar_delete")
                                        onClicked: {
                                            backend.selectPart(modelData.filename)
                                            removeConfirmDialog.open()
                                        }
                                    }
                                }
                            }
                            MouseArea { anchors.fill: parent; z: -1; onClicked: backend.selectPart(modelData.filename) }
                        }
                    }
                }
            }

            // --- center: big 3D viewer + right: slim tool panel ---------
            SectionPanel {
                Layout.fillWidth: true
                Layout.fillHeight: true
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    // Real orbit camera state - a mouse-drag orbit around
                    // the currently loaded model's own real combined
                    // bounding-box center (backend.boundsCenter/boundsRadius,
                    // computed from the real parts just loaded, never a
                    // fixed guess that would look broken for a 400mm robot
                    // base and a 5mm screw alike).
                    Item {
                        id: orbitState
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        property real camYaw: 35
                        property real camPitch: -22
                        property real camZoom: 1.0
                        property real dragStartX: 0
                        property real dragStartY: 0
                        property bool dragMoved: false
                        // Right-button drag pans the view through the 3D space;
                        // it moves the orbit pivot and is cleared whenever a
                        // different model is loaded.
                        property vector3d panOffset: Qt.vector3d(0, 0, 0)
                        property bool panning: false
                        Connections {
                            target: backend
                            function onPartsChanged() { orbitState.panOffset = Qt.vector3d(0, 0, 0) }
                        }

                        // Real, live-preview move gizmo state - dragging an
                        // axis handle only ever updates `pendingOffset`
                        // (never touches disk); the floating toolbar's own
                        // "Fijar"/Pin button is what actually calls
                        // backend.applyTransform() to bake it permanently
                        // into the STL's own vertices, same as this app's
                        // pre-existing numeric transform fields already do -
                        // this gizmo is a second, visual way to fill in
                        // those same tx/ty/tz values, not a separate write
                        // path.
                        QtObject {
                            id: gizmoState
                            property vector3d pendingOffset: Qt.vector3d(0, 0, 0)
                            property string dragAxis: ""
                            property real dragStartScreenX: 0
                            property real dragStartScreenY: 0
                            property vector3d dragStartOffset: Qt.vector3d(0, 0, 0)
                            property vector2d axisScreenDir: Qt.vector2d(1, 0)

                            function resetForSelection() {
                                pendingOffset = Qt.vector3d(0, 0, 0)
                                dragAxis = ""
                            }
                        }
                        // Real gizmo geometry size, scaled off the whole
                        // model's own bounding radius so it reads sensibly
                        // for both a 400mm robot base and a 5mm screw,
                        // matching every other "never a fixed guess" camera/
                        // clip constant already in this file.
                        readonly property real gizmoLen: backend.boundsRadius * 0.5
                        readonly property real gizmoThickness: gizmoLen * 0.05

                        Connections {
                            target: backend
                            function onSelectionChanged() { gizmoState.resetForSelection() }
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: 12
                            color: "#050b13"
                            border.width: 1
                            border.color: window.border
                            clip: true

                            View3D {
                                id: view3d
                                anchors.fill: parent
                                camera: orbitCamera
                                environment: SceneEnvironment {
                                    clearColor: "#050b13"
                                    backgroundMode: SceneEnvironment.Color
                                    antialiasingMode: SceneEnvironment.MSAA
                                    antialiasingQuality: SceneEnvironment.High
                                }

                                Node {
                                    id: cameraPivot
                                    position: Qt.vector3d(backend.boundsCenter[0] + orbitState.panOffset.x, backend.boundsCenter[1] + orbitState.panOffset.y, backend.boundsCenter[2] + orbitState.panOffset.z)
                                    eulerRotation: Qt.vector3d(orbitState.camPitch, orbitState.camYaw, 0)
                                    PerspectiveCamera {
                                        id: orbitCamera
                                        position: Qt.vector3d(0, 0, backend.boundsRadius * 2.4 * orbitState.camZoom)
                                        clipNear: backend.boundsRadius * 0.01
                                        clipFar: backend.boundsRadius * 50
                                    }
                                }

                                DirectionalLight { eulerRotation: Qt.vector3d(-45, -35, 0); brightness: 1.1 }
                                DirectionalLight { eulerRotation: Qt.vector3d(35, 135, 0); brightness: 0.35 }

                                Repeater3D {
                                    model: backend.parts
                                    delegate: Model {
                                        readonly property bool isSelected: modelData.filename === backend.selectedPart
                                        // Independent-variant categories (heatedbeds/vacuum-tables/
                                        // racks) show ONLY the operator's own current selection -
                                        // every variant used to render on top of the others at the
                                        // same origin (one giant plate visible, the rest hidden
                                        // inside/behind it) since they are real, separate options,
                                        // never one assembly to view together.
                                        visible: modelData.editable && (!backend.isIndependentPartsCategory || isSelected)
                                        objectName: modelData.filename
                                        pickable: true
                                        // Live gizmo drag preview for the selected part only - the
                                        // underlying STL vertices never move until "Fijar" commits
                                        // this same offset via backend.applyTransform().
                                        readonly property bool useAssembly: backend.hasAssembly && backend.assembledView
                                        // In the assembled view the placement is baked into the
                                        // geometry itself (see StlGeometry.placement), so the model
                                        // keeps an identity transform; only the raw view moves a
                                        // part, by the live gizmo offset.
                                        position: useAssembly
                                            ? Qt.vector3d(0, 0, 0)
                                            : (isSelected ? gizmoState.pendingOffset : Qt.vector3d(0, 0, 0))
                                        geometry: StlGeometry {
                                            source: modelData.editable ? modelData.absolutePath : ""
                                            placement: useAssembly ? modelData.asmMatrix : []
                                        }
                                        materials: PrincipledMaterial {
                                            baseColor: isSelected
                                                ? Qt.lighter(modelData.color, 1.7)
                                                : modelData.color
                                            roughness: 0.55
                                            metalness: 0.05
                                        }
                                    }
                                }

                                // The version a .trash/ entry kept, laid over the current part, semi-transparent
                                // (only with `diff_overlay` true in the saved settings; backend.overlayPath is
                                // empty otherwise).
                                Model {
                                    visible: backend.overlayPath !== ""
                                    pickable: false
                                    geometry: StlGeometry {
                                        source: backend.overlayPath
                                        placement: backend.overlayPlacement
                                    }
                                    materials: PrincipledMaterial {
                                        baseColor: "#e0a030"
                                        opacity: 0.45
                                        roughness: 0.6
                                        alphaMode: PrincipledMaterial.Blend
                                    }
                                }

                                // Real, draggable translate gizmo - 3 axis
                                // rods (X red/Y green/Z blue) centered on the
                                // selected part's own real bounding-box
                                // center (backend.selectedPartCenter), shown
                                // only in "move" tool mode. Deliberately
                                // plain rods rather than arrow+cone heads -
                                // fewer real unknowns about the exact size of
                                // Qt Quick 3D's own built-in "#Cube"/
                                // "#Cone" primitives to get right without a
                                // real display to check against in this
                                // environment - see this project's own
                                // CHANGELOG entry for the honest caveat.
                                Node {
                                    id: gizmoNode
                                    visible: window.toolMode === "move" && !!backend.selectedPart && !(backend.hasAssembly && backend.assembledView)
                                    position: Qt.vector3d(
                                        backend.selectedPartCenter[0] + gizmoState.pendingOffset.x,
                                        backend.selectedPartCenter[1] + gizmoState.pendingOffset.y,
                                        backend.selectedPartCenter[2] + gizmoState.pendingOffset.z
                                    )
                                    Model {
                                        objectName: "gizmo_axis_x"
                                        source: "#Cube"
                                        pickable: true
                                        scale: Qt.vector3d(orbitState.gizmoLen / 100, orbitState.gizmoThickness / 100, orbitState.gizmoThickness / 100)
                                        materials: PrincipledMaterial { baseColor: "#ef4444"; lighting: PrincipledMaterial.NoLighting }
                                    }
                                    Model {
                                        objectName: "gizmo_axis_y"
                                        source: "#Cube"
                                        pickable: true
                                        scale: Qt.vector3d(orbitState.gizmoThickness / 100, orbitState.gizmoLen / 100, orbitState.gizmoThickness / 100)
                                        materials: PrincipledMaterial { baseColor: "#22c55e"; lighting: PrincipledMaterial.NoLighting }
                                    }
                                    Model {
                                        objectName: "gizmo_axis_z"
                                        source: "#Cube"
                                        pickable: true
                                        scale: Qt.vector3d(orbitState.gizmoThickness / 100, orbitState.gizmoThickness / 100, orbitState.gizmoLen / 100)
                                        materials: PrincipledMaterial { baseColor: "#3b82f6"; lighting: PrincipledMaterial.NoLighting }
                                    }
                                }
                            }

                            LabelText {
                                anchors.centerIn: parent
                                visible: backend.parts.length === 0
                                text: ui("viewer_empty_hint")
                                color: window.textMuted
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                                width: parent.width * 0.7
                            }

                            LabelText {
                                anchors.centerIn: parent
                                visible: backend.parts.length > 0 && backend.isIndependentPartsCategory && !backend.selectedPart
                                text: ui("viewer_independent_hint")
                                color: window.textMuted
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                                width: parent.width * 0.7
                            }

                            MouseArea {
                                id: orbitArea
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onPressed: (mouse) => {
                                    if (mouse.button === Qt.RightButton) {
                                        orbitState.panning = true
                                        orbitState.dragStartX = mouse.x
                                        orbitState.dragStartY = mouse.y
                                        orbitState.dragMoved = true
                                        return
                                    }
                                    if (window.toolMode === "move" && !!backend.selectedPart && !(backend.hasAssembly && backend.assembledView)) {
                                        var hit = view3d.pick(mouse.x, mouse.y)
                                        if (hit.objectHit && hit.objectHit.objectName.indexOf("gizmo_axis_") === 0) {
                                            gizmoState.dragAxis = hit.objectHit.objectName.substring("gizmo_axis_".length)
                                            gizmoState.dragStartScreenX = mouse.x
                                            gizmoState.dragStartScreenY = mouse.y
                                            gizmoState.dragStartOffset = gizmoState.pendingOffset
                                            var origin = Qt.vector3d(
                                                backend.selectedPartCenter[0] + gizmoState.pendingOffset.x,
                                                backend.selectedPartCenter[1] + gizmoState.pendingOffset.y,
                                                backend.selectedPartCenter[2] + gizmoState.pendingOffset.z
                                            )
                                            var axisVec = gizmoState.dragAxis === "x" ? Qt.vector3d(1, 0, 0)
                                                : gizmoState.dragAxis === "y" ? Qt.vector3d(0, 1, 0) : Qt.vector3d(0, 0, 1)
                                            var originScreen = view3d.mapFrom3DScene(origin)
                                            var axisScreen = view3d.mapFrom3DScene(Qt.vector3d(origin.x + axisVec.x, origin.y + axisVec.y, origin.z + axisVec.z))
                                            gizmoState.axisScreenDir = Qt.vector2d(axisScreen.x - originScreen.x, axisScreen.y - originScreen.y)
                                            return
                                        }
                                    }
                                    orbitState.dragStartX = mouse.x
                                    orbitState.dragStartY = mouse.y
                                    orbitState.dragMoved = false
                                }
                                onPositionChanged: (mouse) => {
                                    if (gizmoState.dragAxis !== "") {
                                        var dx = mouse.x - gizmoState.dragStartScreenX
                                        var dy = mouse.y - gizmoState.dragStartScreenY
                                        var dirSq = gizmoState.axisScreenDir.x * gizmoState.axisScreenDir.x + gizmoState.axisScreenDir.y * gizmoState.axisScreenDir.y
                                        var worldDelta = dirSq > 0.0001 ? (dx * gizmoState.axisScreenDir.x + dy * gizmoState.axisScreenDir.y) / dirSq : 0
                                        var o = gizmoState.dragStartOffset
                                        if (gizmoState.dragAxis === "x") gizmoState.pendingOffset = Qt.vector3d(o.x + worldDelta, o.y, o.z)
                                        else if (gizmoState.dragAxis === "y") gizmoState.pendingOffset = Qt.vector3d(o.x, o.y + worldDelta, o.z)
                                        else gizmoState.pendingOffset = Qt.vector3d(o.x, o.y, o.z + worldDelta)
                                        return
                                    }
                                    if (orbitState.panning) {
                                        // Slide the pivot along the camera's own right/up axes by the
                                        // world size of one screen pixel at the pivot's distance.
                                        var perPixel = 2 * backend.boundsRadius * 2.4 * orbitState.camZoom * Math.tan(Math.PI / 6) / Math.max(1, view3d.height)
                                        var dxp = (mouse.x - orbitState.dragStartX) * perPixel
                                        var dyp = (mouse.y - orbitState.dragStartY) * perPixel
                                        var r = cameraPivot.right
                                        var u = cameraPivot.up
                                        orbitState.panOffset = Qt.vector3d(
                                            orbitState.panOffset.x - r.x * dxp + u.x * dyp,
                                            orbitState.panOffset.y - r.y * dxp + u.y * dyp,
                                            orbitState.panOffset.z - r.z * dxp + u.z * dyp)
                                        orbitState.dragStartX = mouse.x
                                        orbitState.dragStartY = mouse.y
                                        return
                                    }
                                    if (pressed) {
                                        var ox = mouse.x - orbitState.dragStartX
                                        var oy = mouse.y - orbitState.dragStartY
                                        if (Math.abs(ox) > 3 || Math.abs(oy) > 3) orbitState.dragMoved = true
                                        orbitState.camYaw -= ox * 0.4
                                        orbitState.camPitch = Math.max(-85, Math.min(85, orbitState.camPitch - oy * 0.4))
                                        orbitState.dragStartX = mouse.x
                                        orbitState.dragStartY = mouse.y
                                    }
                                }
                                onReleased: (mouse) => {
                                    orbitState.panning = false
                                    gizmoState.dragAxis = ""
                                }
                                onClicked: (mouse) => {
                                    if (mouse.button !== Qt.LeftButton || orbitState.dragMoved) return
                                    var result = view3d.pick(mouse.x, mouse.y)
                                    if (result.objectHit && result.objectHit.objectName.indexOf("gizmo_") !== 0) {
                                        backend.selectPart(result.objectHit.objectName)
                                    }
                                }
                                onWheel: (wheel) => {
                                    orbitState.camZoom = Math.max(0.15, Math.min(6, orbitState.camZoom - wheel.angleDelta.y / 1000))
                                }
                            }

                            // --- floating viewer toolbar - real select/move/
                            // edit/color/delete/add/pin/copy/paste/cut tools,
                            // the project owner's own explicit request for
                            // an in-viewport panel rather than only the
                            // slim side panel's numeric fields. ---
                            Rectangle {
                                id: viewerToolbar
                                // Freely floating: dragged by its grip handle, kept
                                // inside the 3D view's own bounds.
                                x: 10
                                y: 10
                                width: 46
                                height: toolbarColumn.implicitHeight + 10
                                radius: 12
                                color: "#0c1b2be6"
                                border.width: 1
                                border.color: window.cyan
                                z: 10

                                ColumnLayout {
                                    id: toolbarColumn
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.top: parent.top
                                    anchors.topMargin: 5
                                    spacing: 4

                                    Item {
                                        Layout.alignment: Qt.AlignHCenter
                                        implicitWidth: 34
                                        implicitHeight: 18
                                        Image { anchors.centerIn: parent; source: "icons/grip.svg"; sourceSize.width: 20; sourceSize.height: 20; opacity: 0.7 }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.SizeAllCursor
                                            drag.target: viewerToolbar
                                            drag.axis: Drag.XAndYAxis
                                            drag.minimumX: 0
                                            drag.maximumX: viewerToolbar.parent.width - viewerToolbar.width
                                            drag.minimumY: 0
                                            drag.maximumY: viewerToolbar.parent.height - viewerToolbar.height
                                        }
                                    }

                                    component ToolbarButton: Button {
                                        id: tbButton
                                        property string iconName: ""
                                        property color accent: "#264966"
                                        Layout.alignment: Qt.AlignHCenter
                                        implicitWidth: 34
                                        implicitHeight: 34
                                        hoverEnabled: true
                                        ToolTip.visible: hovered
                                        ToolTip.delay: 300
                                        ToolTip.text: text
                                        contentItem: Image {
                                            source: "icons/" + tbButton.iconName + ".svg"
                                            sourceSize.width: 20
                                            sourceSize.height: 20
                                            fillMode: Image.PreserveAspectFit
                                            opacity: tbButton.enabled ? 1.0 : 0.3
                                        }
                                        background: Rectangle {
                                            radius: 8
                                            border.width: 1
                                            border.color: tbButton.enabled ? Qt.lighter(tbButton.accent, tbButton.hovered ? 1.3 : 1.1) : "#25384b"
                                            color: !tbButton.enabled ? "#122031" : (tbButton.down ? Qt.darker(tbButton.accent, 1.4) : (tbButton.hovered ? Qt.lighter(tbButton.accent, 1.15) : tbButton.accent))
                                        }
                                    }

                                    ToolbarButton {
                                        iconName: "select"; text: ui("toolbar_select")
                                        accent: window.toolMode === "select" ? window.cyan : "#264966"
                                        onClicked: window.toolMode = "select"
                                    }
                                    ToolbarButton {
                                        iconName: "move"; text: ui("toolbar_move")
                                        accent: window.toolMode === "move" ? window.cyan : "#264966"
                                        enabled: !!backend.selectedPart && !(backend.hasAssembly && backend.assembledView)
                                        onClicked: window.toolMode = window.toolMode === "move" ? "select" : "move"
                                    }
                                    ToolbarButton {
                                        iconName: "assemble"; text: ui("toolbar_assembled")
                                        visible: backend.hasAssembly
                                        accent: backend.assembledView ? window.cyan : "#264966"
                                        onClicked: {
                                            window.toolMode = "select"
                                            backend.setAssembledView(!backend.assembledView)
                                        }
                                    }
                                    ToolbarButton {
                                        iconName: "edit"; text: ui("toolbar_edit")
                                        enabled: !!backend.selectedPart
                                        onClicked: editPopup.open()
                                    }
                                    ToolbarButton {
                                        iconName: "color"; text: ui("toolbar_color")
                                        accent: window.blue
                                        enabled: !!backend.selectedPart
                                        onClicked: colorDialog.open()
                                    }
                                    ToolbarButton {
                                        iconName: "add"; text: ui("toolbar_add")
                                        accent: window.green
                                        onClicked: addDialog.open()
                                    }
                                    ToolbarButton {
                                        iconName: "delete"; text: ui("toolbar_delete")
                                        accent: window.red
                                        enabled: !!backend.selectedPart
                                        onClicked: removeConfirmDialog.open()
                                    }
                                    Rectangle { Layout.fillWidth: true; height: 1; color: window.border }
                                    ToolbarButton {
                                        iconName: "pin"; text: ui("toolbar_pin")
                                        accent: window.blue
                                        enabled: !!backend.selectedPart
                                        onClicked: {
                                            // The drag happened in the scene, so it is in the units of the file.
                                            if (backend.applyTransformText(
                                                    String(gizmoState.pendingOffset.x), String(gizmoState.pendingOffset.y), String(gizmoState.pendingOffset.z),
                                                    rxField.text, ryField.text, rzField.text, scaleField.text, "file")) {
                                                gizmoState.resetForSelection()
                                                window.resetTransformFields()
                                            }
                                        }
                                    }
                                    Rectangle { Layout.fillWidth: true; height: 1; color: window.border }
                                    ToolbarButton {
                                        iconName: "copy"; text: ui("toolbar_copy")
                                        enabled: !!backend.selectedPart
                                        onClicked: backend.copySelectedPart()
                                    }
                                    ToolbarButton {
                                        iconName: "paste"; text: ui("toolbar_paste")
                                        enabled: backend.hasClipboard && !!backend.selectedModel
                                        onClicked: backend.pasteClipboard()
                                    }
                                    ToolbarButton {
                                        iconName: "cut"; text: ui("toolbar_cut")
                                        enabled: !!backend.selectedPart
                                        onClicked: backend.cutSelectedPart()
                                    }
                                }
                            }

                            Popup {
                                id: editPopup
                                x: viewerToolbar.x + viewerToolbar.width + 8
                                y: viewerToolbar.y
                                modal: false
                                focus: true
                                background: Rectangle { color: window.panel; radius: 10; border.width: 1; border.color: window.border }
                                contentItem: ColumnLayout {
                                    spacing: 6
                                    LabelText { text: ui("toolbar_edit_popup_title"); font.bold: true }
                                    ListLabel { text: ui("lbl_rotate") }
                                    RowLayout {
                                        spacing: 4
                                        GameField { id: rxField; text: "0"; Layout.preferredWidth: 60 }
                                        GameField { id: ryField; text: "0"; Layout.preferredWidth: 60 }
                                        GameField { id: rzField; text: "0"; Layout.preferredWidth: 60 }
                                    }
                                    ListLabel { text: ui("lbl_scale") }
                                    GameField { id: scaleField; text: "1"; Layout.fillWidth: true }
                                }
                            }
                        }
                    }

                    // --- slim tool panel - the project owner's own
                    // explicit preference over the previous boxed-forms
                    // layout that used to occupy this whole column. ---
                    SectionPanel {
                        Layout.preferredWidth: 230
                        Layout.fillHeight: true
                        color: window.panelAlt
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 10

                            ListLabel { text: ui("selected_part_label") }
                            LabelText {
                                text: backend.selectedPart || ui("no_part_selected")
                                Layout.fillWidth: true
                                elide: Text.ElideMiddle
                                color: backend.selectedPart ? window.textPrimary : window.textMuted
                            }

                            Rectangle { Layout.fillWidth: true; height: 1; color: window.border }

                            GameButton {
                                text: ui("btn_change_color")
                                accent: window.cyan
                                Layout.fillWidth: true
                                enabled: !!backend.selectedPart
                                onClicked: colorDialog.open()
                            }
                            GameButton {
                                text: ui("btn_choose_replacement")
                                accent: window.amber
                                Layout.fillWidth: true
                                enabled: !!backend.selectedPart
                                onClicked: replaceDialog.open()
                            }
                            GameButton {
                                text: ui("btn_remove_part")
                                accent: window.red
                                Layout.fillWidth: true
                                enabled: !!backend.selectedPart
                                onClicked: removeConfirmDialog.open()
                            }
                            GameButton {
                                text: ui("trash_title")
                                accent: "#264966"
                                Layout.fillWidth: true
                                enabled: !!backend.selectedModel
                                onClicked: { trashDialog.entries = backend.trashEntries(); trashDialog.open() }
                            }
                            GameButton {
                                visible: backend.urdfEditorEnabled
                                text: ui("btn_open_urdf_editor")
                                accent: "#264966"
                                Layout.fillWidth: true
                                enabled: !!backend.selectedModel
                                onClicked: backend.openInUrdfEditor()
                            }

                            Rectangle { Layout.fillWidth: true; height: 1; color: window.border }

                            ListLabel { text: ui("panel_transform_title") }
                            ListLabel { text: ui("lbl_translate") }
                            GameCombo {
                                id: unitCombo
                                Layout.fillWidth: true
                                textRole: "label"
                                valueRole: "code"
                                model: [
                                    { code: "file", label: ui("unit_file") },
                                    { code: "mm", label: "mm" },
                                    { code: "m", label: "m" }
                                ]
                            }
                            RowLayout {
                                spacing: 4
                                GameField { id: txField; text: "0"; Layout.fillWidth: true }
                                GameField { id: tyField; text: "0"; Layout.fillWidth: true }
                                GameField { id: tzField; text: "0"; Layout.fillWidth: true }
                            }
                            // Rotate/scale live in the floating toolbar's own
                            // Edit popup (rxField/ryField/rzField/scaleField).
                            GameButton {
                                text: ui("btn_apply_transform")
                                accent: window.blue
                                Layout.fillWidth: true
                                enabled: !!backend.selectedPart
                                onClicked: {
                                    if (backend.applyTransformText(
                                            txField.text, tyField.text, tzField.text, rxField.text, ryField.text, rzField.text,
                                            scaleField.text, unitCombo.currentValue || "file"))
                                        window.resetTransformFields()
                                }
                            }
                            // What the button will also apply from the closed Edit popup.
                            LabelText {
                                visible: rxField.text !== "0" || ryField.text !== "0" || rzField.text !== "0" || scaleField.text !== "1"
                                text: ui("lbl_rotate") + " " + rxField.text + " / " + ryField.text + " / " + rzField.text
                                      + "\n" + ui("lbl_scale") + " " + scaleField.text
                                color: window.amber
                                font.pixelSize: 10
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                            GameButton {
                                text: ui("btn_revert_part")
                                accent: "#264966"
                                Layout.fillWidth: true
                                enabled: !!backend.selectedPart
                                onClicked: backend.revertSelectedPart()
                            }

                            Rectangle { Layout.fillWidth: true; height: 1; color: window.border }

                            ListLabel { text: ui("panel_add_title") }
                            RowLayout {
                                Layout.fillWidth: true
                                GameField { id: addFileField; Layout.fillWidth: true; readOnly: true }
                                GameButton { text: "..."; Layout.preferredWidth: 36; accent: "#264966"; onClicked: addDialog.open() }
                            }
                            GameField { id: addDestField; Layout.fillWidth: true; placeholderText: ui("dest_filename_label") }
                            GameButton {
                                text: ui("btn_add_part")
                                accent: window.green
                                Layout.fillWidth: true
                                onClicked: backend.addPart(addFileField.text, addDestField.text)
                            }

                            Rectangle { Layout.fillWidth: true; height: 1; color: window.border }

                            GameButton {
                                text: ui("btn_push_to_server")
                                accent: window.blue
                                Layout.fillWidth: true
                                enabled: !!backend.selectedModel
                                onClicked: {
                                    pushCategoryField.text = backend.selectedCategory
                                    pushDialog.open()
                                }
                            }

                            Item { Layout.fillHeight: true }

                            LabelText { text: ui("trash_note"); color: window.textMuted; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 36
                                radius: 8
                                color: "#10283a"
                                border.width: 1
                                border.color: "#21516a"
                                LabelText {
                                    anchors.fill: parent
                                    anchors.margins: 6
                                    text: backend.statusText
                                    color: window.textMuted
                                    font.pixelSize: 10
                                    wrapMode: Text.WordWrap
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Values typed for one part are never carried over to the next one.
    property string transformPart: ""

    function resetTransformFields() {
        txField.text = "0"; tyField.text = "0"; tzField.text = "0"
        rxField.text = "0"; ryField.text = "0"; rzField.text = "0"; scaleField.text = "1"
    }

    Connections {
        target: backend
        function onSelectionChanged() {
            if (backend.selectedPart === window.transformPart) return
            window.transformPart = backend.selectedPart
            window.resetTransformFields()
        }
    }

    ColorDialog {
        id: colorDialog
        title: ui("btn_change_color")
        onAccepted: backend.setSelectedPartColor(selectedColor.toString())
    }
}
