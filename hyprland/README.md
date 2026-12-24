# Hyprland

A desktop shell supplies the bar, launcher, notifications, tray, polkit agent,
lock screen and session menu. The `local shell` line in `hyprland.lua` picks Dux
Shell (`dux`) or Noctalia (`noctalia`) for both autostart and keybinds; log out
and back in after changing it. Each shell's commands are in
`.config/hypr/shells.lua`.
Bindings live in `.config/hypr/keybinds.lua`.

## Shell shortcuts

| Key | Action |
|---|---|
| SUPER+A / CTRL+Escape | Shell launcher (rofi's app launcher is still CTRL+ALT+A) |
| SUPER+. | Emoji picker (Noctalia only) |
| SUPER+C / CTRL+ALT+C | Control center |
| SUPER+N / CTRL+ALT+N | Notifications |
| SUPER+, / CTRL+ALT+, | Shell settings |
| ALT+Tab / ALT+SHIFT+Tab | Window switcher, forward / backward (Dux: Hyprland's own window cycling) |
| SUPER+M / ALT+SHIFT+B | Show/hide the bar |
| SUPER+SHIFT+S | Lock screen |
| SHIFT+Print | Region screenshot |
| SUPER+Escape | Session menu (mouse-driven) |
| SUPER+SHIFT+Escape / CTRL+ALT+S, then a key | Power submap: **L** lock, **S** sleep (lock, then suspend), **R** reboot, **P** shut down, **E** log out, **Esc** cancel |

Entering the power submap shows a notification listing its keys.
