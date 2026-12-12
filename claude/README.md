# Claude Code

User-level Claude Code settings (`~/.claude/settings.json`, same path on all
platforms). This is distinct from the repo-root `.claude/` directory, which is
project-level config for working *on* this repo.

Only `settings.json` is tracked: `~/.claude/` also holds sessions, history,
credentials and other machine-specific runtime state.

- **Windows**: `install.ps1` symlinks just `settings.json`, first renaming any
  existing real file to `settings.json.bak`.
- **Linux/Mac/WSL**: run Claude Code once before stowing so `~/.claude/` exists,
  or use `stow --no-folding claude`. Otherwise stow will link the whole
  `~/.claude` directory into this repo and Claude's runtime state will land
  here. Stow also refuses to overwrite an existing `settings.json`, so move
  that aside first.
