pragma Singleton

import QtQuick
import Quickshell

Singleton {
  
  property GruvboxThemeSettings get: GruvboxThemeSettings {
    
    fontFamily: "JetBrainsMono Nerd Font"
    barFontSize: 11       
    barSymbolRatio: 1.0   

    // Popups
    accent: "#af3a03"
    textColor: "#ebdbb2"
    textMuted: "#a89984"
    error: "#fb4934"
    titleSize: 16
    bodySize: 14
    captionSize: 12
    popupPadding: 12
    popupGap: 8
    cardRadius: 12

    // Icons
    iconTheme: "Gruvbox-Plus-Dark"

    // rounding * power / 2 + gaps_out
    barCornerRadius: 28
    barCornerPower: 4

    buttonBorderShadow: false

    onTop: true

    iconColor: "orange"
    iconPressedColor: "orange"

    popupBgColor: "#d01b1814"
    popupItemBgOnColor: "#a0262321"

    // Bar block under the pointer
    barHoverColor: "transparent"

    progressBarBg: "#504238"
    
    
    buttonInactiveGradientV: Gradient {
      GradientStop { position: 0.0; color: "transparent" }
      GradientStop { position: 0.8; color: "transparent" }  
    }
    
    buttonInactiveGradientH: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0.0; color: "transparent" }
    }
    
    buttonActiveGradient: Gradient {
      GradientStop { position: 0.0; color: "#504238" }  
    }
  }

  component GruvboxThemeSettings: Item {
    property string fontFamily
    property int barFontSize
    property real barSymbolRatio

    // Scale from 12pt
    function scaled(size: real): int { return Math.round(size * barFontSize / 12) }

    property color accent
    property color textColor
    property color textMuted
    property color error
    property int titleSize
    property int bodySize
    property int captionSize
    property int popupPadding
    property int popupGap
    property int cardRadius

    property string iconTheme
    readonly property string iconRoot: `file://${Quickshell.env("HOME")}/.local/share/icons/${iconTheme}`

    function icon(category: string, name: string): string {
      return `${iconRoot}/${category}/${name}.svg`
    }
    property real barCornerRadius
    property real barCornerPower
    property bool buttonBorderShadow
    property bool onTop
    property string iconColor
    property string iconPressedColor
    property string popupBgColor
    property string popupItemBgOnColor
    property color barHoverColor
    property string progressBarBg
    property Gradient buttonInactiveGradientV
    property Gradient buttonInactiveGradientH
    property Gradient buttonActiveGradient
  }
}
