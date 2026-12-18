//@ pragma UseQApplication

import Quickshell
import "bar"
import "bar/blocks/osd"
import Quickshell.Io
import QtQml

ShellRoot {
  Bar {}

  // Called from Hyprland binds
  IpcHandler {
    target: "brightness"
    function up(): void { Brightness.change(1) }
    function down(): void { Brightness.change(-1) }
  }
  IpcHandler {
    target: "osd"
    function capsLock(): void { Osd.capsLock() }
  }
   Connections {
        target: Quickshell

        function onReloadCompleted() {
            Quickshell.inhibitReloadPopup()
            NotificationManager.send({
                icon:     "apps/scalable/quickshell.svg",
                title:    "Quickshell",
                message:  "Config reload",
                type:     "success",
                duration: 2000
            })
        }
    }
}
