import QtQuick
import Quickshell.Io
import qs.Ui
import qs.Commons

BarWidget {
  id: root
  moduleName: "dionovan.ram-usage"

  property string ramText: "0.0G"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Process {
    id: ramProc
    command: ["sh", "-c", "awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2} END {if (t>0) {u=t-a; printf \"%.1fG\", u/1048576}}' /proc/meminfo"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var out = String(text || "").trim()
        if (out) root.ramText = out
      }
    }
  }

  Timer {
    interval: 2000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      if (!ramProc.running) ramProc.running = true
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    horizontalMargin: 6
    text: "󰍛 " + root.ramText
    onPressed: {
      if (root.bar) root.bar.run("omarchy-launch-or-focus-tui btop")
    }
  }
}
