# Restore my Omarchy session

For an **already installed native Omarchy** desktop with Lua Hyprland config. None of this is run by `install.sh`. Do not run the [older COSMIC-Greeter integration](../scripts/linux/omarchy-desktop/README.md) or its `configure-user.py` here: it installs a different desktop setup and reseeds user directories. These steps neither install a desktop nor require restoring `~/.local/state/omarchy`.

## Terminal and fullscreen guard

Install the [Linux Tern build](https://build.stencil.so/tern) for your architecture and Foot as a fallback. Tern's `so.stencil.tern.desktop` entry must be on the XDG applications path, with `Categories=System;TerminalEmulator;` and `X-TerminalArgExec=-e` for command launches. A standalone binary alone is not a terminal desktop entry.

If your build shipped only the binary, put `tern` on the graphical session's `PATH` and create `~/.local/share/applications/so.stencil.tern.desktop` with the following contents. Skip this if the vendor entry already works.

```ini
[Desktop Entry]
Type=Application
Name=Tern
TryExec=tern
Exec=tern
Icon=so.stencil.tern
Terminal=false
Categories=System;TerminalEmulator;
X-TerminalArgExec=-e
```

From the standard `~/dotfiles` checkout, as your normal user:

```sh
stow --no-folding --simulate --verbose --dir="$HOME/dotfiles" --target="$HOME" omarchy-session
stow --no-folding --dir="$HOME/dotfiles" --target="$HOME" omarchy-session
XDG_CURRENT_DESKTOP=Hyprland xdg-terminal-exec --print-id  # so.stencil.tern.desktop (or foot.desktop if Tern is absent)
```

Stow links a **Hyprland-specific** `xdg-terminals.list` preference (`~/.config/hyprland-xdg-terminals.list`), an inactive [fullscreen guard](../omarchy-session/.config/hypr/cutout-fullscreen.lua), and a [low battery hook](../omarchy-session/.config/omarchy/hooks/battery-low.d/reminder-overlay). It leaves the global terminal order, shell layout and `hyprland.lua` alone. If Stow reports a conflict, compare the named file with the one in `omarchy-session/`, back up any local copy outside the checkout, then reconcile it before rerunning. Don't force adoption. Use the XDG selection above rather than `omarchy default terminal tern`: Tern is not one of that setter's choices.

Omarchy sends its usual notification at 10% or below while discharging. On this MacBook, the hook also opens the full-screen reminder when `macsmc-ac/online` reads zero. It requires `~/.local/bin/reminderctl` and the running calendar reminder overlay service. Omarchy resets the warning once the charge rises above 10%.

Tern's own appearance is separate from its desktop selection. The ordinary [`tern-linux` profile](../tern-linux/.config/tern/settings.json) is not the large-type laptop setup. For that look, set these values in Tern Settings or merge these keys into your *local* `~/.config/tern/settings.json` (if Stowed, unlink the managed file/directory first, preserving a local copy). Do not sync Tern's account, host keys, sessions or other state.

```json
{
  "theme": "System", "font_size": 22, "ui_font_size": 22,
  "scroll_speed": 300, "scrollbar": "always", "wheel_tabs": true, "prompt_style": "tern",
  "sqlite": { "structure_font": 11, "browse_font_size": 12 }
}
```

**Notched MacBook only:** use the top bar provided by Omarchy with `omarchy-mac`'s `/usr/share/omarchy-platform/display-cutouts.json`. After Omarchy's defaults/toggles in `~/.config/hypr/hyprland.lua`, but **before** hyprmoncfg's final include, add this line once:

```lua
require("hypr.cutout-fullscreen")
```

The guard handles application fullscreen requests and replaces the normal `Super+F` fullscreen binding. Only `eDP-1` in the full **3024×1964** mode uses maximized geometry under the reserved camera strip while reporting fullscreen to the app. External displays and the cropped panel mode keep normal fullscreen. It does not add a global gap or choose a display mode. After making this edit on the restored laptop, run `hyprctl reload && hyprctl configerrors`; test app fullscreen and `Super+F`, including moving the window to an external display and back. To undo, remove the `require` first, then `stow --delete --dir="$HOME/dotfiles" --target="$HOME" omarchy-session`.

## Monitors: recreate, don't transplant

Use [hyprmoncfg](https://github.com/crmne/hyprmoncfg) as the monitor manager. The existing [vendor installer](linux-app-updates.md) accepts `bash ~/dotfiles/scripts/linux/vendor-apps.sh hyprmoncfg` on Arch. From the new Omarchy session:

1. Run `hyprmoncfg` and choose the built-in panel's supported full native mode. The reference 14-inch panel uses **3024×1964, 120 Hz, scale 1**, not the 3024×1890 cropped mode in the older desktop recipe. Pick supported settings for your own display.
2. Save a named profile with `s` in the TUI, then `hyprmoncfg apply NAME` (substitute your saved name). If management was handed back to Omarchy, use `hyprmoncfg manage`.
3. Run `hyprmoncfg doctor` to check its generated include loads last, and `hyprmoncfg status` to see the active profile. Don't configure the same display a second time via the Omarchy panel. The reference uses manual selection, not an enabled `hyprmoncfgd` service. `hyprmoncfg unmanage` hands control back.

Profiles and generated monitor rules belong to the local hardware: do not copy EDIDs, connector descriptions, generated `hyprmoncfg-monitors.lua`, or Omarchy's saved monitor state to a new machine.

## Bar, tray and appearance

Start with the built-in bar and dock; there is no need to restore a full `shell.json`. From the new Omarchy session, apply the preferences you want:

```sh
omarchy bar position top
omarchy bar background none
omarchy bar set omarchy.clock format HH:mm
omarchy bar set omarchy.elsewhen cities '[{"name":"Eastern","zone":"US/Eastern"},{"name":"Dubai","zone":"Asia/Dubai"},{"name":"Los Angeles","zone":"America/Los_Angeles"}]' --json
omarchy bar put omarchy.tailscale --after omarchy.tray  # if Tailscale is installed
omarchy toggle animations off
```

For USB permissions, automatic imports and Speakr delivery, see [HiDock auto-import](call-memory-hidock.md).

Once Call Memory is running, click the tray chevron and **Pin** `call-memory`. This keeps existing pins and changes no app accounts. No work-specific widgets are included. The built-in dock is at the bottom, with `first-app` visibility and `auto` background; don't install the optional dock-switcher recipe for this setup.

The reference uses **Tokyo Night**, **JetBrainsMono Nerd Font**, **Papercraft** icons, and **16 px** Omarchy text. Select those via Omarchy's theme/font/icon menus; `omarchy display text size 16` also changes GTK and terminal sizing, so skip it on a shared desktop profile unless you want that. The screensaver is disabled (`omarchy toggle screensaver` only if currently enabled); keep idle **lock** enabled at 300 seconds. The default agent is selected with `omarchy default agent codex`; authorize it separately rather than copying account files.
