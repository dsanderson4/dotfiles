# Neovim

## Startup modes

`.config/nvim/lua/settings/mode.lua` sets `vim.g.ide_mode` at startup:

| Launch | Mode |
| --- | --- |
| `NVIM_IDE=1` (Windows Terminal and WezTerm Neovim entries) | IDE |
| `nvim` or `nvim some/dir`, at least 120 columns wide | IDE |
| Anything else: files, piped stdin, a narrower window | Quick edit |

IDE mode opens a vertical split (if there are 120 columns for it) and claims
the server address that `v`/`vr`, Yazi, Vifm and Lazygit send files to. A quick
edit does neither, so those tools can't target it. LSP runs in both modes.

The left half of the split is a scratch buffer (`lua/settings/scratch.lua`),
like Emacs' `*scratch*`: never saved, no prompt on exit. `<Enter>` runs the
current line or selection as Lua. `:Scratch` opens it in the current window, in
either mode.

## LSP key bindings

These apply to every language server, Roslyn included. Buffer-local maps are
set in the `LspAttach` autocmd in `.config/nvim/lua/plugins/lspconfig.lua`,
so they exist only once a server has attached. Several of them replace
Neovim's built-in `gr*` defaults with Telescope pickers.

| Keys | Mode | Action |
| --- | --- | --- |
| `gd` | n | Go to definition (Telescope) |
| `gD` | n | Go to declaration |
| `grr` | n | References (Telescope) |
| `gri` | n | Implementations (Telescope) |
| `grt` | n | Type definition (Telescope) |
| `grn` | n | Rename |
| `gra` | n, x | Code action |
| `grh` | n | Toggle inlay hints (only if the server supports them) |
| `gsd` | n | Document symbols (Telescope) |
| `gsw` | n | Workspace symbols (Telescope, dynamic) |

Global `<leader>l` ("[L]SP" which-key group) maps live in
`.config/nvim/lua/settings/mappings.lua`:

| Keys | Action |
| --- | --- |
| `<leader>lR` | References (Telescope) |
| `<leader>lG` | Workspace symbols (Telescope) |
| `<leader>lD` | Diagnostics (Telescope) |
| `<leader>lS` | Symbols outline (Aerial) |
| `<leader>li` | `:LspInfo` |
| `<leader>lI` | `:Mason` |

Aerial adds `{` / `}` (previous/next symbol) and `[[` / `]]` (previous/next
symbol one level up) in buffers it attaches to.

Neovim's own LSP defaults that aren't overridden still work: `K` (hover),
`[d` / `]d` (previous/next diagnostic), `<C-w>d` (diagnostic float), `gO`
(document symbols), and `<C-s>` in insert mode (signature help).

## Treesitter

`.config/nvim/lua/plugins/treesitter.lua` uses nvim-treesitter's `main`
branch. The old `master` branch is frozen and doesn't support Neovim 0.12+.
On 0.13 its outdated queries break highlighting with `Decoration provider
"start" (ns=nvim.treesitter.highlighter) ... attempt to call method 'range'
(a nil value)`.

`main` only installs parsers and queries. Highlighting is Neovim's built-in
`vim.treesitter.start()`, run from a `FileType` autocmd for any filetype with
a parser. Building parsers needs:

- the `tree-sitter` CLI, 0.26.1 or newer, not from npm. On Windows:
  `winget install tree-sitter.tree-sitter-cli`. Elsewhere use the system
  package manager or `cargo install --locked tree-sitter-cli`. Without it,
  parser installs fail with `ENOENT ... 'tree-sitter'`.
- a C compiler on `PATH` (MSVC `cl` or MSYS2 `gcc` on Windows)
- `tar` and `curl`

Parsers to install are listed at the top of the spec. Run `:TSUpdate` after
updating the plugin so the parsers match its queries.

## C# (roslyn.nvim)

C# uses `roslyn.nvim` (`.config/nvim/lua/plugins/roslyn.lua`), which looks for
the `roslyn-language-server` .NET global tool (`roslyn-language-server.cmd` on
Windows). Install or update it with:

```
dotnet tool install -g roslyn-language-server --prerelease
dotnet tool update -g roslyn-language-server --prerelease
```

Keep the server reasonably current. roslyn.nvim starts it with
`--daemon-mode`, which needs server 5.12 or newer. An older server rejects the
flag (`Unrecognized command or argument '--daemon-mode'` in
`nvim-data/logs/lsp.log`) and exits immediately. In Neovim that looks like a
burst of "Press ENTER" prompts followed by "Roslyn server stopped ... exit
code 1". Updating the tool fixes it (5.8.0 → 5.13.0 did). To keep an old
server instead, override the cmd without the flag, as described in the
roslyn.nvim README:

```lua
vim.lsp.config("roslyn", { cmd = { "roslyn-language-server.cmd", "--stdio" } })
```

### Choosing a solution

If a folder contains more than one solution, roslyn.nvim reports "Multiple
potential target files found". Pick one with `:Roslyn target`. roslyn.nvim
itself only remembers that for the current session, in
`vim.g.roslyn_nvim_selected_solution`. `lock_target` is deliberately off: it
also only lasts for the session, and it applies one solution to C# files from
every repo.

Instead, `roslyn.lua` saves the pick in `roslyn-targets.json` in
`stdpath("data")`. Run `:echo stdpath("data")` to see where that is:

| Platform | `stdpath("data")` |
| --- | --- |
| Windows | `%LOCALAPPDATA%\nvim-data` (the folder that also holds `lazy\` and `mason\`) |
| Linux / macOS / WSL | `$XDG_DATA_HOME/nvim`, usually `~/.local/share/nvim` |

How it works:

- **Saving:** an `LspAttach` autocmd runs whenever the Roslyn client attaches
  to a buffer. It asks roslyn.nvim which solution that client opened
  (`require("roslyn.store").get(client.id)`) and stores it, keyed by the
  solution's folder. The key is normalized to forward slashes and
  lowercased; the value is the path as roslyn.nvim reports it:

  ```json
  {"c:/src/myapp":"C:/src/MyApp/Foo.sln"}
  ```

  There is one entry per folder. Choosing a different solution with
  `:Roslyn target` replaces that entry the next time the client attaches.
- **Reusing:** roslyn.nvim calls `choose_target` only when it finds more than
  one candidate. The function returns the first candidate whose folder has a
  saved entry matching that candidate, compared without regard to case. If
  nothing matches, it returns nil and the usual prompt appears.
- **Resetting:** delete a folder's entry, or the whole file, to be asked
  again.

Things to know:

- Folders with a single solution are saved too, but the entry is never used,
  because `choose_target` only runs when there are several candidates.
- Nothing is saved when Roslyn falls back to plain `.csproj` projects with no
  solution.
- `broad_search = true` can return candidates from several subfolders. If
  solutions were picked in more than one of them, every one of those entries
  matches, and the first candidate in roslyn.nvim's list wins, not
  necessarily the most recent pick. Keying on the opened root folder instead
  would fix that, if it ever matters.

"Roslyn server stopped" right after `:Roslyn target` is expected: changing
the target restarts the server.
