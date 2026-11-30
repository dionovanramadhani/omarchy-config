import QtQuick
import Quickshell.Io
import Quickshell.Hyprland
import qs.Ui
import qs.Commons

BarWidget {
  id: root
  moduleName: "dionovan.active-layout"

  property string layoutName: "Monocle"
  property int activeWorkspaceId: 1

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Process {
    id: layoutProc
    command: ["hyprctl", "-j", "activeworkspace"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var raw = String(text || "").trim()
        if (!raw) return
        try {
          var obj = JSON.parse(raw)
          if (obj.id !== undefined) root.activeWorkspaceId = Number(obj.id)
          var s = String(obj.tiledLayout || "").toLowerCase()
          root.layoutName = (s === "monocle") ? "Monocle" : "Tiled"
        } catch (e) {}
      }
    }
  }

  function refreshLayout() {
    if (!layoutProc.running) layoutProc.running = true
  }

  Component.onCompleted: refreshLayout()

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (!event) return
      var name = String(event.name || "")
      if (name === "configreloaded" || name === "workspace" || name === "workspacev2" || name === "focusedmon" || name === "focusedmonv2" || name === "activewindowv2") {
        Qt.callLater(root.refreshLayout)
      }
    }
  }

  Timer {
    interval: 500
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refreshLayout()
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    horizontalMargin: 6
    text: (root.layoutName === "Monocle" ? "󰖯 " : "󰙀 ") + root.layoutName
    onPressed: {
      var nextLayout = (root.layoutName === "Monocle") ? "dwindle" : "monocle"
      root.layoutName = (nextLayout === "monocle") ? "Monocle" : "Tiled"
      if (root.bar) root.bar.run("hyprctl keyword workspace " + root.activeWorkspaceId + ",layout:" + nextLayout)
    }
  }
}
