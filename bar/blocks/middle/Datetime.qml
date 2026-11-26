pragma Singleton

import Quickshell
import QtQuick

Singleton {
  // Native clock: ticks exactly on minute boundaries, no `date` process every second
  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }

  readonly property string date: Qt.formatDateTime(clock.date, "ddd d MMM")
  readonly property string time: Qt.formatDateTime(clock.date, "hh:mm")
}
