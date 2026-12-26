import QtQuick
import Quickshell.Hyprland
import qs.plugins.bar as Omarchy

Omarchy.Bar {
  readonly property var panel: Hyprland.monitors.values.find(m => m.name === "eDP-1")
  readonly property int renderWidth: panel ? panel.width : 0
  readonly property int renderHeight: panel ? panel.height : 0

  // Hyprland reports the render buffer, but omarchy-mac describes the panel.
  // Only extend full-panel modes; the cropped mode has no camera strip.
  function updateCutout() {
    const native = displayCutouts.find(p => p.connector === "eDP" && p.width === 3024 && p.height === 1964)
    if (!native || renderWidth <= native.width) return
    const ratio = renderWidth / native.width
    if (Math.abs(renderHeight - native.height * ratio) > 2) return
    if (displayCutouts.some(p => panel.name.startsWith(p.connector) && p.width === renderWidth && p.height === renderHeight)) return
    displayCutouts = displayCutouts.filter(p => !p.supersampled).concat({
      connector: panel.name, width: renderWidth, height: renderHeight,
      top: native.top * ratio, supersampled: true
    })
  }

  // Coalesce mode changes and reapply after the platform table reloads.
  Component.onCompleted: Qt.callLater(updateCutout)
  onRenderWidthChanged: Qt.callLater(updateCutout)
  onRenderHeightChanged: Qt.callLater(updateCutout)
  onDisplayCutoutsChanged: Qt.callLater(updateCutout)
}
