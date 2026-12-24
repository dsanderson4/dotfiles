-- Desktop shells: how to start each one, and the command behind each key in
-- keybinds.lua. hyprland.lua picks which one is used.
--
-- Run only one at a time: each supplies the notification service.
-- Leave an entry out if the shell can't do it, and its key stays unbound.

local noctalia = "noctalia msg "
local dux      = "dms ipc call "

return {
    -- Config: ~/.config/noctalia/ (TOML, hot-reloaded).
    noctalia = {
        start             = "noctalia --daemon",
        launcher          = noctalia .. "panel-toggle launcher",
        emoji             = noctalia .. "panel-toggle launcher /emo",
        control_center    = noctalia .. "panel-toggle control-center",
        notifications     = noctalia .. "panel-toggle control-center notifications",
        settings          = noctalia .. "settings-toggle",
        -- "hold" is meant to keep the switcher open while ALT is held;
        -- pressing Tab again should step through windows.
        switcher          = noctalia .. "window-switcher hold",
        switcher_reverse  = noctalia .. "window-switcher hold reverse",
        bar_toggle        = noctalia .. "bar-toggle",
        screenshot_region = noctalia .. "screenshot-region",
        session_menu      = noctalia .. "panel-toggle session",
        lock              = noctalia .. "session lock",
        suspend           = noctalia .. "session lock-and-suspend",
        reboot            = noctalia .. "session reboot",
        shutdown          = noctalia .. "session shutdown",
        logout            = noctalia .. "session logout",
        notify            = noctalia .. "notification-show", -- + title, body
        notify_clear      = noctalia .. "notification-clear-active",
    },

    -- Dux Shell (dux-shell package, "dms" command). It has no emoji picker, and
    -- no window switcher, so ALT+Tab uses Hyprland's own window cycling.
    dux = {
        start             = "dms run",
        launcher          = dux .. "spotlight toggle",
        control_center    = dux .. "control-center toggle",
        notifications     = dux .. "notifications toggle",
        settings          = dux .. "settings focusOrToggle",
        bar_toggle        = dux .. "bar toggle index 0",
        screenshot_region = "dms screenshot region",
        session_menu      = dux .. "powermenu toggle",
        lock              = dux .. "lock lock",
        -- Suspend only once the lock screen is confirmed up (waits up to ~5s).
        suspend           = dux .. "lock lock; for i in $(seq 50); do "
            .. "if [ \"$(" .. dux .. "lock isLocked)\" = true ]; then "
            .. "systemctl suspend; break; fi; sleep 0.1; done",
        reboot            = "systemctl reboot",
        shutdown          = "systemctl poweroff",
        logout            = "hyprshutdown",
        -- Stays up until notify_clear (--expire-time 0 = never expires).
        notify            = "dms notify --transient --expire-time 0 --app-name Hyprland", -- + title, body
        notify_clear      = dux .. "notifications dismissAllPopups",
    },
}
