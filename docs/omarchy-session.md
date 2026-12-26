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

## Camera cutout

On the 14-inch **J414c**, start in a working Omarchy session with `omarchy-mac` installed, the stock **top** bar and the full `3024×1964` internal panel enabled (see [Monitors](#monitors-recreate-dont-transplant)). Run as the desktop user, with or without the Stow step above:

```sh
~/dotfiles/scripts/linux/install-omarchy-cutout
```

The installer links the [whole bar plugin](../scripts/linux/muness.cutout-bar) and fullscreen guard, inserts `require("hypr.cutout-fullscreen")` after Omarchy's toggles and before hyprmoncfg, selects the bar, and reloads and checks Hyprland. It backs up changed settings and refuses another custom bar or conflicting files. Rerunning is safe. `--files-only` stages links and the Lua include for an offline home; run normally at login to select the bar and validate.

Stock Hyprland works without patching. The plugin extends Omarchy's own cutout table when [optional hardware supersampling](https://github.com/muness/my-laptop-setup/tree/main/hyprland-dcp) changes the reported size. It keeps the widget layout and places the clock beside the tray. Check `hyprctl monitors`: at `4536×2946` and scale 2 the top reservation is 48 logical pixels. Test app fullscreen and `Super+F`: both should clear the camera. External displays and the cropped panel keep normal fullscreen.

To undo, run `omarchy bar use omarchy.bar`, remove the `require("hypr.cutout-fullscreen")` line, then run `hyprctl reload && hyprctl configerrors`. Only then unlink the plugin and guard if no longer needed. Keep the checkout in place while the links are active.

## Monitors: recreate, don't transplant

Use [hyprmoncfg](https://github.com/crmne/hyprmoncfg) as the monitor manager. The existing [vendor installer](linux-app-updates.md) accepts `bash ~/dotfiles/scripts/linux/vendor-apps.sh hyprmoncfg` on Arch. From the new Omarchy session:

1. Run `hyprmoncfg` and choose the built-in panel's supported full native mode. For the J414c hardware scaling setup use **3024×1964, 60 Hz, scale 1.33333**, not the 3024×1890 cropped mode or the supersampled render size. Pick supported settings for your own display.
2. Save a named profile with `s` in the TUI, then `hyprmoncfg apply NAME` (substitute your saved name). If management was handed back to Omarchy, use `hyprmoncfg manage`.
3. Run `hyprmoncfg doctor` to check its generated include loads last, and `hyprmoncfg status` to see the active profile. Don't configure the same display a second time via the Omarchy panel. `hyprmoncfg unmanage` hands control back.

Profiles and generated monitor rules belong to the local hardware: do not copy EDIDs, connector descriptions, generated `hyprmoncfg-monitors.lua`, or Omarchy's saved monitor state to a new machine.

## Bar, tray and appearance

Use the built-in bar or the [cutout bar](#camera-cutout) and the stock dock; there's no need to restore a full `shell.json`. From the new Omarchy session, apply the preferences you want:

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
