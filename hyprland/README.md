# Hyprland

Noctalia (`noctalia --daemon`, started from `hyprland.lua`) supplies the bar,
launcher, notifications, tray, polkit agent, lock screen and session menu.
Bindings live in `.config/hypr/keybinds.lua`.

## Noctalia shortcuts

| Key | Action |
|---|---|
| SUPER+A / CTRL+Escape | Noctalia launcher (rofi's app launcher is still CTRL+ALT+A) |
| SUPER+. | Emoji picker (launcher in `/emo` mode) |
| SUPER+C / CTRL+ALT+C | Control center |
| SUPER+N / CTRL+ALT+N | Notifications (control center) |
| SUPER+, / CTRL+ALT+, | Noctalia settings |
| ALT+Tab / ALT+SHIFT+Tab | Window switcher (forward / backward) |
| SUPER+M / ALT+SHIFT+B | Show/hide the bar |
| SUPER+SHIFT+S | Lock screen |
| SHIFT+Print | Region screenshot |
| SUPER+Escape | Session menu (mouse-driven) |
| SUPER+SHIFT+Escape / CTRL+ALT+S, then a key | Power submap: **L** lock, **S** sleep (lock, then suspend), **R** reboot, **P** shut down, **E** log out, **Esc** cancel |

Entering the power submap shows a Noctalia notification listing its keys.
