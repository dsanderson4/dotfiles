-- Pull in the wezterm API
local wezterm = require 'wezterm'
local act = wezterm.action

-- This will hold the configuration.
local config = wezterm.config_builder()
config.launch_menu = {}

config.leader = {
  key = ',',
  mods = 'CTRL',
  timeout_milliseconds = 2000,
}

config.font = wezterm.font 'Hack Nerd Font Mono'
config.font_size = 9.0

-- This is where you actually apply your config choices

-- config.default_prog = {'powershell'}


if wezterm.target_triple == "x86_64-pc-windows-msvc" then
    config.default_prog = {
        "powershell",
        "-NoExit",
        "vs2022.ps1"
    }

    table.insert(config.launch_menu,
    {
        label = "PowerShell",
        args = { "powershell" }
    })
    table.insert(config.launch_menu,
    {
        label = "VS2022 PowerShell",
        args = {
            "powershell",
            "-NoExit",
            "vs2022.ps1"
        },
        cwd = "~"
    })
    table.insert(config.launch_menu,
    {
        label = "Lazygit",
        args = { "lazygit" }
    })
    table.insert(config.launch_menu,
    {
        label = "Neovim",
        args = { "nvim" },
        set_environment_variables = { NVIM_IDE = "1" } -- see nvim settings/mode.lua
    })
    table.insert(config.launch_menu,
    {
        label = "Vifm",
        args = { "c:\\apps\\vifm\\vifm.exe" }
    })
    table.insert(config.launch_menu,
    {
        label = "WSL Arch",
        args = { "wsl", "-d", "Arch" }
    })
    table.insert(config.launch_menu,
    {
        label = "WSL Ubuntu",
        args = { "wsl", "-d", "Ubuntu" }
    })
    table.insert(config.launch_menu,
    {
        label = "MSYS2",
		args = { "cmd.exe ", "/k", "C:\\msys64\\msys2_shell.cmd -defterm -here -no-start -ucrt64 -shell zsh" },
    })
    table.insert(config.launch_menu,
    {
        label = "Command Prompt",
        args = { "cmd" }
    })
elseif wezterm.target_triple == "x86_64-unknown-linux-gnu" then
    table.insert(config.launch_menu,
    {
        label = "zsh", args = {"zsh"}
    })
    table.insert(config.launch_menu,
    {
        label = "Lazygit",
        args = { "lazygit" }
    })
    table.insert(config.launch_menu,
    {
        label = "Neovim",
        args = { "nvim" },
        set_environment_variables = { NVIM_IDE = "1" } -- see nvim settings/mode.lua
    })
    table.insert(config.launch_menu,
    {
        label = "Yazi",
        args = { "yazi" }
    })
    table.insert(config.launch_menu,
    {
        label = "Sqlit",
        args = { "sqlit" }
    })
    table.insert(config.launch_menu,
    {
        label = "htop",
        args = { "htop" }
    })
    table.insert(config.launch_menu,
    {
        label = "Vifm",
        args = { "vifm" }
    })
    table.insert(config.launch_menu,
    {
        label = "bash", args = {"bash", "-l"}
    })
elseif wezterm.target_triple == "x86_64-apple-darwin" or wezterm.target_triple == "aarch64-apple-darwin"  then
    config.font_size = 12.0

    -- WezTerm started from the Dock/Finder inherits launchd's bare PATH
    -- (/usr/bin:/bin:/usr/sbin:/sbin). Launch-menu programs run directly,
    -- not via a login shell, so add Homebrew (Apple Silicon and Intel
    -- prefixes) for them and anything they spawn, e.g. vifm's
    -- executable('nvim') check and neovim/nvim-remote.sh.
    -- Lazygit on macOS reads ~/Library/Application Support/lazygit rather
    -- than the stowed ~/.config/lazygit, and a Lazygit tab doesn't go
    -- through zsh (which sets this too, in 00-init.zsh), so set it here.
    config.set_environment_variables = {
        PATH = "/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:" .. (os.getenv("PATH") or "/usr/bin:/bin:/usr/sbin:/sbin"),
        LG_CONFIG_FILE = wezterm.home_dir .. "/.config/lazygit/config.yml",
    }

    table.insert(config.launch_menu,
    {
        label = "zsh", args = {"zsh"}
    })
    table.insert(config.launch_menu,
    {
        label = "Lazygit",
        args = { "lazygit" }
    })
    table.insert(config.launch_menu,
    {
        label = "Neovim",
        args = { "nvim" },
        set_environment_variables = { NVIM_IDE = "1" } -- see nvim settings/mode.lua
    })
    table.insert(config.launch_menu,
    {
        label = "Yazi",
        args = { "yazi" }
    })
    table.insert(config.launch_menu,
    {
        label = "Sqlit",
        args = { "sqlit" }
    })
    table.insert(config.launch_menu,
    {
        label = "htop",
        args = { "htop" }
    })
    table.insert(config.launch_menu,
    {
        label = "Vifm",
        args = { "vifm" }
    })
    table.insert(config.launch_menu,
    {
        label = "bash", args = {"bash", "-l"}
    })
end

config.default_cwd = "~"

-- For example, changing the color scheme:
config.color_scheme = 'GruvboxDark'

-- Add the rest of the "standard" tabs to the current window, after the shell
-- tab it's run from: Lazygit, Neovim, and Yazi. Then split the shell tab into
-- two side-by-side shells. Everything opens in the shell's current directory
-- if WezTerm knows it. Like Open-StandardTabs for Windows Terminal
-- (powershell/psinit/14-wt-layout.ps1), but without the Claude Code tab.
local function open_standard_tabs(window, pane)
    local mux_window = window:mux_window()
    local first_tab = pane:tab()

    local cwd = nil
    local url = pane:get_current_working_dir()
    if url then
        -- Windows paths come back as /C:/dir; drop the leading slash.
        cwd = url.file_path:gsub("^/(%a:)", "%1")
    end

    mux_window:spawn_tab { args = { "lazygit" }, cwd = cwd }
    mux_window:spawn_tab {
        args = { "nvim" },
        cwd = cwd,
        set_environment_variables = { NVIM_IDE = "1" } -- see nvim settings/mode.lua
    }
    mux_window:spawn_tab { args = { "yazi" }, cwd = cwd }

    pane:split { direction = "Right", cwd = cwd }
    first_tab:activate()
    pane:activate() -- keep the focus in the original shell, not the new one
end

wezterm.on("augment-command-palette", function()
    return {
        {
            brief = "Open standard tabs",
            action = wezterm.action_callback(open_standard_tabs),
        },
    }
end)

config.keys = {
    {
        key = 'd',
        mods = 'CTRL|SHIFT',
        action = act.SplitHorizontal { domain = 'CurrentPaneDomain' },
    },
    {
        key = 'd',
        mods = 'LEADER',
        action = act.SplitHorizontal { domain = 'CurrentPaneDomain' },
    },
    {
        key = "h",
        mods = "CTRL|SHIFT",
        action = act.ActivatePaneDirection 'Left'
    },
    {
        key = "h",
        mods = "LEADER",
        action = act.ActivatePaneDirection 'Left'
    },
    {
        key = "l",
        mods = "CTRL|SHIFT",
        action = act.ActivatePaneDirection 'Right'
    },
    {
        key = "l",
        mods = "LEADER",
        action = act.ActivatePaneDirection 'Right'
    },
    -- Move the current tab left/right, matching Windows Terminal and
    -- Ghostty. Replaces WezTerm's default CTRL|SHIFT+arrow pane focus,
    -- which CTRL|SHIFT+h/l already cover.
    {
        key = "LeftArrow",
        mods = "CTRL|SHIFT",
        action = act.MoveTabRelative(-1)
    },
    {
        key = "LeftArrow",
        mods = "LEADER",
        action = act.MoveTabRelative(-1)
    },
    {
        key = "RightArrow",
        mods = "CTRL|SHIFT",
        action = act.MoveTabRelative(1)
    },
    {
        key = "RightArrow",
        mods = "LEADER",
        action = act.MoveTabRelative(1)
    },
    {
        key = "t",
        mods = "CTRL|SHIFT",
        action = act.ShowLauncher
    },
    {
        key = "t",
        mods = "LEADER",
        action = act.ShowLauncher
    },
    {
        key = "o",
        mods = "LEADER",
        action = wezterm.action_callback(open_standard_tabs)
    },
}

for i = 1, 8 do
  table.insert(config.keys, {
    key = tostring(i),
    mods = 'LEADER',
    action = act.ActivateTab(i - 1),
  })
  end

-- and finally, return the configuration to wezterm
return config
