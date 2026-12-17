import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Qt5Compat.GraphicalEffects
import "../../"

Text {
  property string mainFont: Theme.get.fontFamily
  property string symbolFont: mainFont
  property int pointSize: Theme.get.barFontSize
  property real symbolSize: pointSize * Theme.get.barSymbolRatio  // pt
  property string symbolText
  property bool dim
  verticalAlignment: Text.AlignVCenter
  text: wrapSymbols(symbolText)
  color: dim ? "#a89984" : "#ebdbb2"
  textFormat: Text.RichText
  font {
    family: mainFont
    pointSize: pointSize
  }

  Text {
    visible: false
    id: textcopy
    text: parent.text
    textFormat: parent.textFormat
    color: parent.color
    font: parent.font
  }

  DropShadow {
    anchors.fill: parent
    horizontalOffset: 1
    verticalOffset: 1
    color: "#282828"
    source: textcopy
  }

  function wrapSymbols(text) {
    if (!text)
      return ""

    const isSymbol = (codePoint) =>
        (codePoint >= 0xE000   && codePoint <= 0xF8FF)  // Nerd Font ranges
     || (codePoint >= 0xF0000  && codePoint <= 0xFFFFF)
     || (codePoint >= 0x100000 && codePoint <= 0x10FFFF);

    return text.replace(/./gu, (c) => isSymbol(c.codePointAt(0))
      ? `<span style='font-family: ${symbolFont}; letter-spacing: 5px; font-size: ${symbolSize}pt'>${c}</span>`
      // ? c
      : c);
  }
}

