import QtQuick
import Quickshell.Io
import qs.Ui
import qs.Commons

BarWidget {
  id: root
  moduleName: "dionovan.cpu-usage"

  property int cpuPercent: 0
  property double prevTotal: 0
  property double prevIdle: 0

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Process {
    id: cpuProc
    command: ["sh", "-c", "head -n1 /proc/stat"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var line = String(text || "").trim()
        var parts = line.split(/\s+/)
        if (parts.length < 5) return
        var total = 0
        for (var i = 1; i < parts.length; i++) {
          var v = Number(parts[i])
          if (!isNaN(v)) total += v
        }
        var idle = Number(parts[4]) + (parts.length > 5 ? Number(parts[5]) : 0)
        if (root.prevTotal > 0 && total > root.prevTotal) {
          var totalDelta = total - root.prevTotal
          var idleDelta = idle - root.prevIdle
          var pct = Math.round(((totalDelta - idleDelta) / totalDelta) * 100)
          root.cpuPercent = Math.max(0, Math.min(100, pct))
        }
        root.prevTotal = total
        root.prevIdle = idle
      }
    }
  }

  Timer {
    interval: 2000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      if (!cpuProc.running) cpuProc.running = true
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    horizontalMargin: 6
    text: "󰻠 " + root.cpuPercent + "%"
    onPressed: {
      if (root.bar) root.bar.run("omarchy-launch-or-focus-tui btop")
    }
  }
}
