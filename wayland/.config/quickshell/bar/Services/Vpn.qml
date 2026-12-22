pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  // "amnezia" | "v2raya" | "off"
  property string current: ""
  property bool switching: false

  function toggle() {
    if (root.switching) return
    root.switching = true
    toggleProc.running = true
  }

  Process {
    id: toggleProc
    command: ["sudo", "-n", "/usr/local/bin/vpn-toggle"]
    onExited: { root.switching = false; statusProc.running = true }
  }

  Process {
    id: statusProc
    command: ["systemctl", "is-active", "awg-quick@fi-pc", "v2raya"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        var s = text.trim().split("\n")
        root.current = s[0] === "active" ? "amnezia"
                     : s[1] === "active" ? "v2raya"
                     :                     "off"
      }
    }
  }

  Timer { interval: 5000; running: true; repeat: true; onTriggered: statusProc.running = true }
}
