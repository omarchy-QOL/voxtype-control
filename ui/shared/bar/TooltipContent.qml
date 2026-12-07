import QtQuick
import qs.Commons
import qs.Commons as Commons

Row {
  id: root
  property string model: ""
  property string stateLabel: ""
  property color stateColor: Commons.Color.foreground
  property string toolHint: ""
  property string fontFamily: Style.font.family
  spacing: Style.space(24)

  Column {
    Text {
      text: root.model
      textFormat: Text.PlainText
      color: Commons.Color.tooltip.text
      font.family: root.fontFamily
      font.pixelSize: Style.font.body
    }
    Text {
      text: root.stateLabel
      textFormat: Text.PlainText
      color: root.stateColor
      font.family: root.fontFamily
      font.pixelSize: Style.font.body
      font.bold: true
    }
  }

  Text {
    text: "L-click: Menu\n" + root.toolHint
    textFormat: Text.PlainText
    horizontalAlignment: Text.AlignRight
    color: Commons.Color.tooltip.text
    font.family: root.fontFamily
    font.pixelSize: Style.font.body
  }
}
