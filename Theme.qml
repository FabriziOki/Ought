pragma Singleton

import QtQuick
import Quickshell

Singleton {
  
  property GruvboxThemeSettings get: GruvboxThemeSettings {
    
    fontFamily: "JetBrainsMono Nerd Font"
    barFontSize: 11       
    barSymbolRatio: 1.0   

    barBgColor: "transparent"  
    barBorderColor: "c0504945"  
    barBorderWidth: 0  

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

    buttonBorderColor: "#504238"  
    buttonBorderColorIN: "transparent"  
    buttonBorderShadow: false

    onTop: true

    iconColor: "orange"
    iconPressedColor: "orange"

    popupBgColor: "#d01b1814"
    popupBorderColor: "#504238"    
    popupItemBgOnColor: "#a0262321"
    popupBorderSize: 0
    popupItemHeight: 45

    progressBarBg: "#504238"
    
    barGradient: Gradient {
      GradientStop { position: 0.0; color: "#d01b1814" }  
    }
    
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

    property string barBgColor
    property string barBorderColor
    property int barBorderWidth
    property string iconTheme
    readonly property string iconRoot: `file://${Quickshell.env("HOME")}/.local/share/icons/${iconTheme}`

    function icon(category: string, name: string): string {
      return `${iconRoot}/${category}/${name}.svg`
    }
    property real barCornerRadius
    property real barCornerPower
    property string buttonBorderColor
    property string buttonBorderColorIN
    property bool buttonBorderShadow
    property bool onTop
    property string iconColor
    property string iconPressedColor
    property string popupBgColor
    property string popupBorderColor
    property string popupItemBgOnColor
    property int popupBorderSize
    property int popupItemHeight
    property string progressBarBg
    property Gradient barGradient
    property Gradient buttonInactiveGradientV
    property Gradient buttonInactiveGradientH
    property Gradient buttonActiveGradient
  }
}
