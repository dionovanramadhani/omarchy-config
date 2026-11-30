import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Item {
  id: root

  property var shell: null
  property var manifest: null

  property bool opened: false
  property int selectedIndex: 0
  property int activeWorkspaceId: 1
  property var mruAddresses: []
  property var windowList: []
  property double lastStepTime: 0
  property double lastCommitTime: 0

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  property color background: Commons.Color.menu.background
  property color foreground: Commons.Color.menu.text
  property color border: Commons.Color.menu.border
  property var borderSpec: Border.surfaceSpec("menu", "border", border, Math.max(1, Style.space(2)))
  property color scrim: Commons.Color.menu.scrim
  property color selectedBackground: Commons.Color.menu.selectedBackground
  property color selectedText: Commons.Color.menu.selectedText
  readonly property int cornerRadius: Style.cornerRadius
  property string fontFamily: Style.font.menuFamily

  readonly property int itemCount: windowList.length
  readonly property int columns: {
    if (itemCount <= 1) return 1
    if (itemCount <= 5) return itemCount
    var r = Math.ceil(itemCount / 4)
    return Math.min(5, Math.ceil(itemCount / r))
  }
  readonly property int rows: Math.max(1, Math.ceil(Math.max(1, itemCount) / columns))

  readonly property int cellWidth: {
    if (columns >= 5) return Math.round(Style.space(236))
    return Math.round(Style.space(268))
  }
  readonly property int headerHeight: Math.max(Style.space(28), Style.font.body + Style.space(12))
  readonly property int previewHeight: Math.round((cellWidth - Style.space(12)) * 9 / 16)
  readonly property int cellHeight: headerHeight + previewHeight + Style.space(10)
  readonly property int cellSpacing: Style.space(12)
  readonly property int headerIconSize: Math.round(18 * Style.fontScale)
  readonly property int fallbackIconSize: Math.round(48 * Style.fontScale)
  readonly property int contentMargin: Style.spacing.panelPadding

  readonly property int gridWidth: columns * cellWidth + Math.max(0, columns - 1) * cellSpacing
  readonly property int gridHeight: rows * cellHeight + Math.max(0, rows - 1) * cellSpacing
  readonly property int cardWidth: Math.max(Style.space(320), gridWidth + contentMargin * 2 + Math.max(1, Style.space(2)) * 2)
  readonly property int cardHeight: gridHeight + contentMargin * 2 + Math.max(1, Style.space(2)) * 2

  readonly property var windowRows: {
    var out = []
    var cols = Math.max(1, root.columns)
    for (var i = 0; i < root.windowList.length; i += cols) {
      out.push(root.windowList.slice(i, i + cols))
    }
    return out
  }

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

  function iconForAppId(appId, entry) {
    var iconName = entry && entry.icon ? entry.icon : appId
    if (!iconName) return ""
    return Quickshell.iconPath(iconName, true)
  }

  function normalizeAddress(addr) {
    var s = String(addr || "").trim().toLowerCase()
    if (!s || s === "0x0" || s === "0") return ""
    return s.indexOf("0x") === 0 ? s : "0x" + s
  }

  function recordMru(addr) {
    var norm = normalizeAddress(addr)
    if (!norm) return
    var next = [norm]
    for (var i = 0; i < root.mruAddresses.length; i++) {
      if (root.mruAddresses[i] !== norm) next.push(root.mruAddresses[i])
    }
    if (next.length > 64) next.length = 64
    root.mruAddresses = next
  }

  function seedMruFromToplevels() {
    var list = Hyprland.toplevels ? Hyprland.toplevels.values : []
    var items = []
    for (var i = 0; i < list.length; i++) {
      var t = list[i]
      var ipc = t.lastIpcObject || {}
      var addr = normalizeAddress(t.address || ipc.address)
      if (!addr) continue
      var fh = ipc.focusHistoryID !== undefined ? Number(ipc.focusHistoryID) : 9999
      items.push({ address: addr, focusHistoryID: fh, activated: Boolean(t.wayland && t.wayland.activated) })
    }
    items.sort(function(a, b) {
      if (a.activated !== b.activated) return a.activated ? -1 : 1
      return a.focusHistoryID - b.focusHistoryID
    })
    var seeded = []
    for (var j = 0; j < items.length; j++) seeded.push(items[j].address)
    if (seeded.length > 0) root.mruAddresses = seeded
  }

  Component.onCompleted: {
    Hyprland.refreshToplevels()
    seedMruFromToplevels()
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (!event) return
      var name = String(event.name || "")
      if (name === "activewindowv2") {
        var addr = normalizeAddress(event.data)
        if (addr) root.recordMru(addr)
        Hyprland.refreshToplevels()
      } else if (name === "openwindow" || name === "closewindow" || name === "movewindowv2") {
        Hyprland.refreshToplevels()
        if (root.opened) Qt.callLater(root.rebuildWindows)
      }
    }
  }

  function rebuildWindows() {
    var monitor = Hyprland.focusedMonitor
    var wsId = monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : 1
    root.activeWorkspaceId = wsId

    var toplevels = Hyprland.toplevels ? Hyprland.toplevels.values : []
    var raw = []
    var trustMruFirst = (Date.now() - root.lastCommitTime) < 400

    for (var i = 0; i < toplevels.length; i++) {
      var t = toplevels[i]
      var wayland = t.wayland
      var ipc = t.lastIpcObject || {}
      if (wayland && wayland.parent) continue

      var tWsId = t.workspace ? t.workspace.id : (ipc.workspace ? ipc.workspace.id : -1)
      if (tWsId !== wsId) continue

      var addr = normalizeAddress(t.address || ipc.address)
      if (!addr) continue

      var activated = Boolean(wayland && wayland.activated)
      if (activated && !trustMruFirst && root.mruAddresses[0] !== addr) {
        root.recordMru(addr)
      }

      var appId = String((wayland && wayland.appId) || ipc["class"] || ipc.initialClass || "")
      var entry = entryForAppId(appId)
      var appName = String((entry && entry.name) || appId || "Window")
      var title = String((wayland && wayland.title) || t.title || ipc.title || appName)
      var iconUrl = String(iconForAppId(appId, entry) || "")
      var focusHistoryID = ipc.focusHistoryID !== undefined ? Number(ipc.focusHistoryID) : 9999
      var mruIdx = root.mruAddresses.indexOf(addr)

      raw.push({
        address: addr,
        appId: appId,
        appName: appName,
        title: title,
        iconUrl: iconUrl,
        toplevel: wayland,
        activated: activated,
        focusHistoryID: focusHistoryID,
        mruRank: mruIdx >= 0 ? mruIdx : (1000 + focusHistoryID)
      })
    }

    raw.sort(function(a, b) {
      if (!trustMruFirst && a.activated !== b.activated) return a.activated ? -1 : 1
      if (a.mruRank !== b.mruRank) return a.mruRank - b.mruRank
      return a.focusHistoryID - b.focusHistoryID
    })

    for (var j = 0; j < raw.length; j++) {
      raw[j].index = j
    }
    root.windowList = raw

    if (raw.length === 0) {
      root.selectedIndex = 0
    } else if (root.selectedIndex >= raw.length) {
      root.selectedIndex = raw.length - 1
    }
  }

  function step(delta) {
    var now = Date.now()
    if (now - root.lastStepTime < 40) return
    root.lastStepTime = now

    if (!root.opened) {
      root.rebuildWindows()
      if (root.windowList.length === 0) return
      if (root.windowList.length === 1) {
        root.selectedIndex = 0
      } else {
        root.selectedIndex = delta < 0 ? root.windowList.length - 1 : 1
      }
      root.opened = true
      Qt.callLater(function() {
        keyCatcher.forceActiveFocus()
      })
    } else {
      if (root.windowList.length === 0) return
      root.selectedIndex = (root.selectedIndex + delta + root.windowList.length) % root.windowList.length
    }
  }

  function commit() {
    root.lastStepTime = 0
    if (!root.opened) return
    var targetAddr = ""
    if (root.windowList.length > 0 && root.selectedIndex >= 0 && root.selectedIndex < root.windowList.length) {
      targetAddr = root.windowList[root.selectedIndex].address
    }
    root.opened = false
    if (targetAddr && /^0x[0-9a-f]+$/i.test(targetAddr)) {
      root.lastCommitTime = Date.now()
      root.recordMru(targetAddr)
      Hyprland.dispatch('hl.dsp.focus({ window = "address:' + targetAddr + '" })')
      Hyprland.dispatch('hl.dsp.window.alter_zorder({ mode = "top", window = "address:' + targetAddr + '" })')
      Hyprland.refreshToplevels()
    }
  }

  function open(payloadJson) {
    var dir = 1
    try {
      var parsed = JSON.parse(String(payloadJson || "{}"))
      if (parsed && parsed.direction === "prev") dir = -1
    } catch (e) {}
    root.step(dir)
  }

  function close() {
    root.lastStepTime = 0
    root.opened = false
  }

  function toggle() {
    if (root.opened) root.commit()
    else root.step(1)
  }

  GlobalShortcut {
    appid: "omarchy"
    name: "window-switcher.next"
    description: "Next window in workspace switcher"
    onPressed: root.step(1)
  }

  GlobalShortcut {
    appid: "omarchy"
    name: "window-switcher.prev"
    description: "Previous window in workspace switcher"
    onPressed: root.step(-1)
  }

  GlobalShortcut {
    appid: "omarchy"
    name: "window-switcher.commit"
    description: "Activate selected window in workspace switcher"
    onPressed: root.commit()
  }

  ShellIpc {
    target: "window-switcher"

    function next(): string {
      root.step(1)
      return "ok"
    }

    function prev(): string {
      root.step(-1)
      return "ok"
    }

    function commit(): string {
      root.commit()
      return "ok"
    }

    function cancel(): string {
      root.close()
      return "ok"
    }
  }

  OverlayWindow {
    id: panel
    shown: root.opened
    WlrLayershell.namespace: "omarchy-window-switcher"

    Rectangle {
      anchors.fill: parent
      color: root.scrim
    }

    MouseArea {
      anchors.fill: parent
      onClicked: root.close()
    }

    BorderSurface {
      id: card
      width: root.cardWidth
      height: root.cardHeight
      radius: root.cornerRadius
      anchors.centerIn: parent
      color: Util.alpha(root.background, 0.92)
      borderSpec: root.borderSpec
      padding: root.contentMargin

      MouseArea { anchors.fill: parent; onClicked: {} }

      Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true

        Keys.priority: Keys.BeforeItem
        Keys.onPressed: function(event) {
          if (event.key === Qt.Key_Escape) {
            root.close()
            event.accepted = true
          } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            root.commit()
            event.accepted = true
          } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down) {
            root.step(1)
            event.accepted = true
          } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Up) {
            root.step(-1)
            event.accepted = true
          } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
            var backwards = (event.modifiers & Qt.ShiftModifier) || event.key === Qt.Key_Backtab
            root.step(backwards ? -1 : 1)
            event.accepted = true
          }
        }

        Keys.onReleased: function(event) {
          if (event.key === Qt.Key_Alt || event.key === Qt.Key_Meta) {
            root.commit()
            event.accepted = true
          }
        }
      }

      Column {
        anchors.centerIn: parent
        spacing: root.cellSpacing

        Repeater {
          model: root.windowRows

          delegate: Row {
            id: rowItem
            required property var modelData
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: root.cellSpacing

            Repeater {
              model: rowItem.modelData

              delegate: Rectangle {
                id: tile
                required property var modelData

                readonly property int itemIndex: modelData.index
                readonly property string appName: String(modelData.appName || "Window")
                readonly property string title: String(modelData.title || appName)
                readonly property string iconUrl: String(modelData.iconUrl || "")
                readonly property var toplevel: modelData.toplevel || null
                readonly property bool selected: itemIndex === root.selectedIndex

                width: root.cellWidth
                height: root.cellHeight
                radius: Math.max(4, Math.round(root.cornerRadius * 0.6))
                color: tile.selected ? Util.alpha(root.foreground, 0.10) : "transparent"
                border.width: tile.selected ? Math.max(2, Style.space(2)) : 0
                border.color: tile.selected ? root.foreground : "transparent"

                Column {
                  anchors.fill: parent
                  anchors.margins: Style.space(6)
                  spacing: Style.space(4)

                  // Header: small icon + window title (Windows 10 style)
                  Item {
                    width: parent.width
                    height: root.headerHeight - Style.space(4)

                    Image {
                      id: appIcon
                      width: root.headerIconSize
                      height: root.headerIconSize
                      anchors.left: parent.left
                      anchors.leftMargin: Style.space(2)
                      anchors.verticalCenter: parent.verticalCenter
                      sourceSize: Qt.size(root.headerIconSize * 2, root.headerIconSize * 2)
                      source: tile.iconUrl
                      fillMode: Image.PreserveAspectFit
                      asynchronous: true
                      smooth: true
                      mipmap: true
                      visible: status === Image.Ready && tile.iconUrl.length > 0
                    }

                    Rectangle {
                      width: root.headerIconSize
                      height: root.headerIconSize
                      anchors.left: parent.left
                      anchors.leftMargin: Style.space(2)
                      anchors.verticalCenter: parent.verticalCenter
                      radius: Math.round(root.headerIconSize * 0.22)
                      color: Util.alpha(root.foreground, 0.18)
                      visible: !appIcon.visible

                      Text {
                        textFormat: Text.PlainText
                        anchors.centerIn: parent
                        text: tile.appName.slice(0, 1).toUpperCase()
                        color: root.foreground
                        font.family: root.fontFamily
                        font.pixelSize: Style.font.caption
                        font.bold: true
                      }
                    }

                    Text {
                      textFormat: Text.PlainText
                      anchors.left: parent.left
                      anchors.leftMargin: root.headerIconSize + Style.space(8)
                      anchors.right: parent.right
                      anchors.rightMargin: Style.space(4)
                      anchors.verticalCenter: parent.verticalCenter
                      text: tile.title
                      color: root.foreground
                      opacity: tile.selected ? 1.0 : 0.85
                      font.family: root.fontFamily
                      font.pixelSize: Style.font.bodySmall
                      font.bold: tile.selected
                      elide: Text.ElideRight
                      wrapMode: Text.NoWrap
                    }
                  }

                  // Live Window Thumbnail Preview
                  Rectangle {
                    id: previewBox
                    width: parent.width
                    height: root.previewHeight
                    radius: Math.max(2, Math.round(root.cornerRadius * 0.4))
                    color: Util.alpha(root.foreground, 0.05)
                    border.width: tile.selected ? 0 : 1
                    border.color: Util.alpha(root.foreground, 0.14)
                    clip: true

                    ScreencopyView {
                      id: previewView
                      anchors.centerIn: parent
                      captureSource: tile.toplevel
                      live: root.opened
                      paintCursor: false
                      constraintSize: Qt.size(previewBox.width, previewBox.height)

                      readonly property real srcW: sourceSize.width > 0 ? sourceSize.width : previewBox.width
                      readonly property real srcH: sourceSize.height > 0 ? sourceSize.height : previewBox.height
                      readonly property real fitScale: Math.min(previewBox.width / srcW, previewBox.height / srcH)

                      width: Math.max(1, Math.round(srcW * fitScale))
                      height: Math.max(1, Math.round(srcH * fitScale))
                      visible: hasContent
                    }

                    // Fallback icon if window has no screencopy buffer yet
                    Item {
                      anchors.centerIn: parent
                      width: root.fallbackIconSize
                      height: root.fallbackIconSize
                      visible: !previewView.hasContent

                      Image {
                        anchors.fill: parent
                        sourceSize: Qt.size(root.fallbackIconSize * 2, root.fallbackIconSize * 2)
                        source: tile.iconUrl
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        smooth: true
                        mipmap: true
                        visible: status === Image.Ready && tile.iconUrl.length > 0
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
