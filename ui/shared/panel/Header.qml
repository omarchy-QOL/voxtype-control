import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Item {
    id: root

    required property var service
    required property var panel
    property alias backendSwitcher: backendSwitcher
    property color foreground: Commons.Color.foreground
    property color dim: Qt.darker(foreground, 1.55)
    // The bar owns the state palette so the icon and panel never disagree.
    required property color statusColor
    required property color stateColor
    property string statusIcon: "󰍬"
    property string fontFamily: Style.font.family
    implicitHeight: Math.max(titleBlock.implicitHeight, modelBox.implicitHeight)

    Row {
        id: titleBlock
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: Style.space(14)

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.statusIcon
            color: root.statusColor
            font.family: root.fontFamily
            font.pixelSize: Style.font.display
        }

        Column {
            spacing: Style.space(2)
            BackendDropdown {
                id: backendSwitcher
                objectName: "backendSwitcher"
                selectedValue: root.service ? root.service.backend : ""
                options: root.service ? root.service.backends : []
                foreground: root.foreground
                fontFamily: root.fontFamily
                enabled: root.service && !root.service.busy && !root.service.dictating
                hasCursor: root.panel.cursorOn(backendSwitcher)
                onHovered: hovered => root.panel.trackHover(backendSwitcher, hovered)
                onChanged: function (value) {
                    root.service.useBackend(value);
                }
                onPopupOpenChanged: if (!popupOpen)
                    Qt.callLater(root.panel.focusControls)
            }
            Text {
                text: root.service ? root.service.stateLabel : "Unavailable"
                textFormat: Text.PlainText
                color: root.stateColor
                font.family: root.fontFamily
                font.pixelSize: Style.font.body
                font.bold: true
            }
        }
    }

    BorderSurface {
        id: modelBox
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: Math.min(root.width * 0.65, Math.max(modelText.implicitWidth, hardwareText.implicitWidth) + Style.space(16))
        implicitHeight: statusColumn.implicitHeight + Style.space(10)
        color: "transparent"
        borderSpec: Border.controlSpec("normal", root.foreground, Commons.Color.accent)
        radius: Style.cornerRadius

        Column {
            id: statusColumn
            anchors.centerIn: parent
            width: parent.width - Style.space(16)
            spacing: Style.space(2)
            Text {
                id: modelText
                width: parent.width
                text: root.service ? root.service.modelLabel : "No model"
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: root.service && root.service.loaded ? root.foreground : root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.body
                font.bold: true
            }
            Text {
                id: hardwareText
                width: parent.width
                text: root.service ? root.service.hardwareLabel : "GPU unavailable"
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: root.foreground
                font.family: root.fontFamily
                font.pixelSize: Style.font.body
            }
        }
    }
}
