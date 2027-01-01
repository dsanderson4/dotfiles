# dotfiles

This repository contains configuration files, and tries to be cross-platform
where possible:

| Software                      | Windows | Linux | Mac | WSL | MSYS2  |
|-------------------------------|---------|-------|-----|-----|--------|
| Backup (rclone)               | X       | X     | X   | X   |        |
| Claude Code                   | X       | X     | X   | X   |        |
| Emacs                         | X       | X     | X   | X   |        |
| Vim                           | X       | X     | X   | X   | X      |
| Neovim                        | X       | X     | X   | X   |        |
| i3 Window Manager             |         | X     |     |     |        |
| Hyprland                      |         | X     |     |     |        |
| Waybar                        |         | X     |     |     |        |
| Noctalia                      |         | X     |     |     |        |
| Dux Shell                     |         | X     |     |     |        |
| Rofi                          |         | X     |     |     |        |
| Kitty Terminal                |         | X     | X   | X   |        |
| Lazygit                       | X       | X     | X   | X   | X      |
| Sqlit                         | X       | X     | X   |     |        |
| Powershell                    | X       |       |     |     |        |
| Visual Studio Code            | X       | X     | X   | X   |        |
| Vsvim Visual Studio Extension | X       |       |     |     |        |
| Windows Terminal              | X       |       |     |     |        |
| Yazi                          | X       | X     | X   | X   |        |
| Z Shell                       |         | X     | X   | X   | X      |

The fonts directory contains support files.

For platforms other than Windows, GNU Stow (package name "stow") can be used to
create the necessary symbolic links for emacs, vim, neovim, kitty, lazygit, i3,
hyprland, waybar, noctalia, dux, rofi, yazi, sqlit, backup, and claude (see `lazygit/README.md` for a Mac-specific caveat and
`claude/README.md` before stowing claude). In Windows, run the
"install.ps1" script in each tool's directory (emacs, vim, neovim, vifm, vsvim,
wezterm, powershell, vscode, lazygit, yazi, sqlit, backup, claude). These scripts assume that this repository
is cloned to ~/dotfiles; also they depend on a Windows "sudo" program that can
be found here: <https://github.com/gerardog/gsudo>.

See README files in subfolders for further details.
