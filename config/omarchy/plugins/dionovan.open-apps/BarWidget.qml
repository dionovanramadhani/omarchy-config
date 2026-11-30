import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.Ui
import qs.Commons

BarWidget {
  id: root
  moduleName: "dionovan.open-apps"

  property string activeAppName: ""
  property string activeAddress: ""

  readonly property var terminalEntries: {
    var values = DesktopEntries.applications.values
    var out = []
    for (var i = 0; i < values.length; i++) {
      var entry = values[i]
      if (entry.runInTerminal || String(entry.execString || "").indexOf("--app-id=") >= 0) {
        out.push({
          id: entry.id,
          execString: entry.execString,
          command: entry.command,
          runInTerminal: entry.runInTerminal
        })
      }
    }
    return out
  }

  function claimingEntryId(appId, entries) {
    var id = String(appId || "")
    if (!id) return ""
    var list = entries || []
    var flag = "--app-id=" + id
    for (var i = 0; i < list.length; i++) {
      var words = String(list[i].execString || "").split(/\s+/)
      if (words.indexOf(flag) >= 0) return list[i].id
    }
    if (id.indexOf("org.omarchy.") !== 0) return ""
    var command = id.slice("org.omarchy.".length)
    for (var j = 0; j < list.length; j++) {
      var program = String((list[j].command || [])[0] || "")
      if (list[j].runInTerminal && program.slice(program.lastIndexOf("/") + 1) === command) return list[j].id
    }
    return ""
  }

  function entryForAppId(appId) {
    if (!appId) return null
    var entry = DesktopEntries.heuristicLookup(appId)
    if (entry) return entry
    var id = claimingEntryId(appId, root.terminalEntries)
    return id ? DesktopEntries.byId(id) : null
  }

  function normalizeAddress(addr) {
    var s = String(addr || "").trim().toLowerCase()
    if (!s || s === "0x0" || s === "0") return ""
    return s.indexOf("0x") === 0 ? s : "0x" + s
  }

  function rebuild() {
    var monitor = Hyprland.focusedMonitor
    var wsId = monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : 1
    var toplevels = Hyprland.toplevels ? Hyprland.toplevels.values : []
    var foundName = ""
    var foundAddr = ""

    for (var i = 0; i < toplevels.length; i++) {
      var t = toplevels[i]
      var wayland = t.wayland
      var ipc = t.lastIpcObject || {}
      if (wayland && wayland.parent) continue

      var tWsId = t.workspace ? t.workspace.id : (ipc.workspace ? ipc.workspace.id : -1)
      if (tWsId !== wsId) continue

      var activated = Boolean(wayland && wayland.activated)
      if (!activated) continue

      var addr = normalizeAddress(t.address || ipc.address)
      var appId = String((wayland && wayland.appId) || ipc["class"] || ipc.initialClass || "")
      var entry = entryForAppId(appId)
      foundName = String((entry && entry.name) || appId || "")
      foundAddr = addr
      break
    }

    root.activeAppName = foundName
    root.activeAddress = foundAddr
  }

  Component.onCompleted: {
    Hyprland.refreshToplevels()
    Qt.callLater(root.rebuild)
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (!event) return
      var name = String(event.name || "")
      if (name === "activewindow" || name === "activewindowv2" || name === "openwindow" || name === "closewindow" || name === "movewindow" || name === "movewindowv2" || name === "workspace" || name === "workspacev2" || name === "focusedmon" || name === "windowtitle" || name === "windowtitlev2") {
        Hyprland.refreshToplevels()
        rebuildTimer.restart()
      }
    }
  }

  Timer {
    id: rebuildTimer
    interval: 40
    repeat: false
    onTriggered: root.rebuild()
  }

  Timer {
    interval: 1000
    running: true
    repeat: true
    onTriggered: root.rebuild()
  }

  implicitWidth: root.activeAppName !== "" ? button.implicitWidth : 0
  implicitHeight: button.implicitHeight

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.activeAppName
    horizontalMargin: 12
    pressFeedbackButtons: Qt.MiddleButton
    onPressed: function(b) {
      if (b === Qt.MiddleButton && root.activeAddress !== "") {
        Hyprland.dispatch("closewindow address:" + root.activeAddress)
      }
    }
  }
}
