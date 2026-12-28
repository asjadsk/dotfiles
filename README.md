# dotfiles

My whole Mac workspace in one folder: window manager, terminal, shell, Neovim and VS Code,
all using **the same keys everywhere** (vim-style `h j k l`, `Space` as leader).

The real files live in `~/dotfiles`. `install.sh` links them into the places apps expect
(`~/.zshrc`, `~/.config/nvim`, ...), so editing either path edits this repo.

**Contents**
1. [New Mac setup](#1-new-mac-setup) · [Daily sync](#2-daily-sync)
2. [Windows: yabai + skhd](#3-windows-yabai--skhd)
3. [Terminal: WezTerm](#4-terminal-wezterm) · [herdr](#5-sessions-herdr)
4. [Shell: zsh](#6-shell-zsh) · [Git shortcuts](#7-git-shortcuts)
5. [Neovim](#8-neovim) · [VS Code](#9-vs-code)
6. [Working with Claude Code](#working-with-claude-code-copy-paste-screenshots) · [Claude usage bar](#10-claude-usage-in-the-status-bar) · [Command-line tools](#11-command-line-tools)
7. [Maintenance and fixes](#12-maintenance-and-fixes) · [Where every file goes](#13-where-every-file-goes)

The keys use these symbols: ⌘ Cmd · ⌥ Option · ⌃ Ctrl · ⇧ Shift. "Ctrl+a then x" means press Ctrl+a,
let go, then press x.

---

## 1. New Mac setup

```sh
xcode-select --install                                   # git + compilers
git clone https://github.com/asjadsk/dotfiles ~/dotfiles
~/dotfiles/install.sh
```

`install.sh` does, in order (safe to run again; finished steps are skipped):

1. installs Homebrew if missing, then every app in `Brewfile`
2. installs oh-my-zsh, the Powerlevel10k prompt and the two zsh plugins
3. links every config file (an existing file is kept as `<name>.bak-<time>`)
4. installs the VS Code extensions in `vscode/extensions.txt` (if VS Code is installed)
5. starts yabai and skhd

Then three things by hand:

- **Window manager permission.** System Settings → Privacy & Security → Accessibility → `+` →
  ⌘⇧G and add, then switch on: `/opt/homebrew/bin/yabai` and `~/.local/bin/skhd`. Then run
  `yabai --restart-service; skhd --restart-service`.
- **Git identity** (kept out of this public repo):
  ```sh
  git config --file ~/.gitconfig.local user.name  "your name"
  git config --file ~/.gitconfig.local user.email "you@example.com"
  ```
- **Claude Code status line**: add to `~/.claude/settings.json`:
  `"statusLine": {"type": "command", "command": "~/.claude/statusline-usage.sh", "padding": 0}`

Want only the links (e.g. after adding a new file)? `./install.sh links`

## 2. Daily sync

| Task | Command |
|---|---|
| Save my changes to GitHub | `cd ~/dotfiles && git add -A && git commit -m "what changed" && git push` |
| Same, with shortcuts | `cd ~/dotfiles && gaa && gcam "what changed" && gp` |
| Get changes on another Mac | `cd ~/dotfiles && gl` (new files? `./install.sh links`) |
| See what I changed | `cd ~/dotfiles && gst` or `lazygit` |

> **This repo is public.** Never put passwords, API keys or tokens in these files.
> Keep secrets in a file outside the repo (e.g. `~/.secrets`) and `source` it.

---

## Working with Claude Code (copy, paste, screenshots)

| I want to | Do |
|---|---|
| Copy Claude's last answer | type `/copy` (a picker lets you take one code block; `/copy 2` = the answer before) |
| Copy a few words / one line | hold **Shift** and drag, then ⌘C (Shift skips herdr's and Claude's mouse capture) |
| Copy from a long answer | herdr: **Ctrl+b then e** opens the pane in Neovim → select with `v`, copy with `y` |
| Paste text | ⌘V. Long text shows as `[Pasted text #1 +40 lines]`: it **is** pasted, just folded |
| Paste a screenshot | **⌃⌘⇧4** (screenshot to clipboard), then **Ctrl+V** in Claude (not ⌘V: a terminal can only paste text) |
| Paste an image file | drag it into the terminal, or type its path |
| Write a long prompt | **Ctrl+G** opens it in Neovim; save and quit (`Space w`, `Space q`) to send it back |

## 3. Windows: yabai + skhd

**yabai** tiles windows automatically: open two windows and they split the screen, a third splits
again. **skhd** gives it keyboard shortcuts. Everything uses ⌥ with `H` left, `L` right, `I` up, `J` down.

| Keys | Action |
|---|---|
| ⌥ H / L / I / J | focus the window left / right / up / down |
| ⌥⇧ H / L / I / J | swap the focused window with its neighbour |
| ⌃⌥ H / L / I / J | move the border between windows (50 px per press) |
| ⌥ F | fullscreen toggle (fills the desktop, menu bar stays) |
| ⌥ E | flip a pair: side by side ↔ stacked |
| ⌥ R | rotate the whole layout 90° |
| ⌥⇧ Space | float / unfloat the window (floating = free, not tiled) |
| ⌥⇧ 0 | make all windows equal size again |
| ⌥⇧ R | restart yabai (if tiling looks stuck) |
| ⌥ + drag | move a window (drop on another window to swap) |
| ⌥ + right-drag | resize a window |

**Floats automatically** (never tiled): System Settings, Calculator, Archive Utility, Finder
copy/info windows, Unity Hub, DaVinci Resolve, Unity editor side windows, Blender
Preferences/Render.

**Desktops (Spaces)** use plain macOS: Mission Control (F3) → `+` to add one, ⌃← / ⌃→ to switch,
drag a window to the screen edge (or onto a desktop in Mission Control) to move it.

Change keys: edit `skhd/skhdrc` (applies on save). Change tiling/gaps/rules: edit
`yabai/yabairc`, then ⌥⇧R.

## 4. Terminal: WezTerm

Leader key = **Ctrl+a** (then the next key within 1 s). Full list inside WezTerm: **Ctrl+a then ?**

| Keys | Action |
|---|---|
| ⌘ D / ⌘⇧ D | split pane right / down |
| Ctrl+a then `h j k l` | move between panes |
| Ctrl+a then `z` | zoom pane / unzoom |
| Ctrl+a then `x`, or ⌘ W | close pane |
| Ctrl+a then `,` | rename tab |
| ⌘ T / ⌘ 1…9 | new tab / go to tab |
| ⌘ Enter | glass fullscreen (keeps blur; don't use the green button) |
| ⌘⇧ B | background: Glass → Clear → Solid |
| ⌘ F | search scrollback |
| ⌃⇧ X | copy mode (vim keys, `y` copies) |
| ⌃⇧ Space | quick-select: hint letters to copy URLs, paths, hashes |
| ⌥ ← / → , ⌘ ← / → | jump word / line start-end |
| ⌘ Backspace | delete the whole line |
| ⌘ H/J/K/L | passed to Neovim as split navigation |
| Ctrl+a then `u` | live Claude usage dashboard |
| Ctrl+a then ⇧H | herdr in a new tab |

## 5. Sessions: herdr

herdr keeps your terminal workspaces alive (close WezTerm, run `herdr`, everything is back).
Prefix = **Ctrl+b** (WezTerm uses Ctrl+a, so they never clash). Full list: **Ctrl+b then ?**

| Keys (after Ctrl+b) | Action |
|---|---|
| `w` / ⇧N | workspace picker / new workspace |
| `c` / `n` / `p` / `1…9` | new tab / next / previous / go to tab |
| `v` / `-` | split side by side / top-bottom |
| `h j k l`, Tab | move between panes |
| `z` / `x` / `r` | zoom / close / resize pane (arrows, Esc to finish) |
| ⇧G | new git worktree |
| `e` | open scrollback in Neovim |
| `q` | detach (herdr keeps running) |
| ⇧R | reload config |

Custom: in navigate mode `j`/`k` switch workspaces and ↑/↓ switch stacked panes.
Shell commands: `herdr` (start/attach) · `herdr status` · `herdr server stop` · `herdr update`.

## 6. Shell: zsh

Prompt: Powerlevel10k (restyle with `p10k configure`). Plugins: git shortcuts, grey
autosuggestions, syntax colouring (red = command not found, before you press Enter).

| Keys / command | Action |
|---|---|
| **Ctrl+R** | fuzzy-search every command you've ever run |
| **Ctrl+T** | pick a file, its path is pasted into the command |
| **⌥ C** | pick a folder and jump into it |
| `cf [dir]` | same as ⌥C, starting from `dir` |
| → (right arrow) or Ctrl+E | accept the grey suggestion |
| ⌥ → | accept one word of the suggestion |
| Tab | completion menu (Tab again to move) |
| Shift+Space | types a space (WezTerm sends a special code for Neovim) |

In any fzf list: type to filter, ↑/↓ or Ctrl+J/K to move, Enter to choose, Esc to cancel.
Search syntax: `'exact`, `^start`, `end$`, `!exclude`.

`$EDITOR` is `nvim`, so git commit messages and `herdr e` open Neovim.
`PATH` is set in `zsh/.zprofile` (one entry per line, duplicates removed automatically).

## 7. Git shortcuts

From the oh-my-zsh git plugin. Run `alias | grep git` for all of them.

| Short | Means | Short | Means |
|---|---|---|---|
| `gst` | git status | `gl` | git pull |
| `ga` / `gaa` | git add / add --all | `gp` | git push |
| `gc` | commit (opens Neovim) | `gpf` | safe force push |
| `gcam "msg"` | commit all with message | `gd` / `gds` | diff / staged diff |
| `gco` / `gsw` | checkout / switch | `glog` / `gloga` | graph log / all branches |
| `gcb name` | new branch | `gsta` / `gstp` | stash / pop stash |
| `gcm` | go to main branch | `grbi` | interactive rebase |

Git settings (`git/.gitconfig`): pull rebases instead of merging, first push sets the upstream,
moved lines show in diffs, `rerere` remembers how you solved a conflict.
`lazygit` (or `Space g g` in Neovim) is the visual version of all this.

## 8. Neovim

Leader = **Space** (press it and wait: a menu shows every key). **Shift+Space** returns to normal
mode (Esc and Ctrl+C are off; `:EscOn` turns them back on). Files changed on disk reload
within ~1 s. Full list: `nvim/CHEATSHEET.md`.

| Keys | Action | Keys | Action |
|---|---|---|---|
| `Space Space` | find file | `Space s g` | search text in project |
| `Space e` | file explorer | `Space ,` | open files list |
| `s h` / `s v` | split side / below | `Ctrl` or `⌘ h j k l` | move between splits |
| `s x` / `s e` / `s o` | close / equalize / only this split | `Ctrl ← → ↑ ↓` | resize split |
| ⇧H / ⇧L | previous / next file | `Space b d` / `b o` | close file / others |
| `-` | edit folder as text (Oil), `:w` applies | `Space h a`, `Space 1-4` | pin file, jump to pin |
| `gd` / `Space g r` / `Space g i` | definition / references / implementations | ⇧K | hover docs |
| `Space c a` / `c r` / `c f` | code action / rename / format | `Space c s` / `c d` | symbols / show error |
| `Ctrl n` | multi-cursor on next match | ⇧J / ⇧K (visual) | move lines |
| `gsa iw "` | surround word with `"` | `gsd "` / `gsr " '` | delete / replace surround |
| `Space g g` | lazygit | `Space g v` | diff of all changes |
| `] h` / `[ h` | next / previous change | `Space g p` / `g u` | preview / undo change |
| `Space d b` / `d a` / `d c` | breakpoint / debug / continue | `Space d o` / `d i` / `d t` | step over / into / stop |
| `⌘ ,` | toggle terminal | `Space w` / `q` / `Q` | save / close / quit all |

File explorer: `a` new (end with `/` = folder) · `r` rename · `d` delete · `c` copy · `x` cut ·
`p` paste · `s` / ⇧S open side / below. Plugins: `Space L`. Language servers: `:Mason`.

## 9. VS Code

`vscode/keybindings.json` gives VS Code (with the Vim extension) **the same keys as Neovim**:
`Space Space`, `Space e`, `Space s g`, `s h`/`s v`, `Ctrl h j k l`, `Space g d/r/i`,
`Space c a/r/s`, `Space b d/o`, `Space g g` (source control), `Space d a/b/c/o/e/t` (debug),
`Ctrl n` (multi-cursor), ⇧K hover, ⇧J/⇧K move lines, `⌘ ,` terminal, Shift+Space = Esc, and the
same explorer letters (`a r d c x p s S Enter`). So the Neovim table above works in VS Code too.

Settings: auto-save, no minimap. Extensions: `vscode/extensions.txt` (44). After installing a new
extension, save the list: `code --list-extensions > ~/dotfiles/vscode/extensions.txt`.

## 10. Claude usage in the status bar

The WezTerm status bar shows your real 5-hour Claude limit (green → yellow → red, 🔥 at 90 %+),
time until it resets, and the ccusage cost estimate.

- `claude/statusline-usage.sh` is Claude Code's status line; it also saves the limit % to `~/.cache`.
- `bin/claude-usage-cache` turns that into the text WezTerm shows (WezTerm runs it itself).
- `bin/claude-usage-live` is the dashboard behind Ctrl+a then `u`.

The % only updates while a Claude Code session is open.

## 11. Command-line tools

| Tool | What it is | Try |
|---|---|---|
| `gh` | **GitHub CLI**: GitHub from the terminal | anywhere: `gh repo list`, `gh repo create`, `gh repo clone user/name`. Inside a repo folder: `gh browse` (open in browser), `gh pr create`, `gh pr list`, `gh issue list`. Outside one, name it: `gh browse -R asjadsk/dotfiles`. `gh run watch` only if the repo has GitHub Actions (CI) |
| `lazygit` | visual git in the terminal | `lazygit`; `?` shows keys |
| `fzf` | fuzzy finder | Ctrl+R / Ctrl+T / ⌥C, or `anything \| fzf` |
| `fd` | fast `find` | `fd login` (names), `fd -e lua` (by extension) |
| `rg` (ripgrep) | fast `grep` | `rg "TODO"`, `rg -i word -t go` |
| `tree` | folder tree | `tree -L 2` |
| `ccusage` | Claude Code cost report | `ccusage daily`, `ccusage blocks --live` |
| `go`, `ffmpeg`, `tectonic`, `zbar` | project tools: Go, video, LaTeX → PDF, QR reading | |

## 12. Maintenance and fixes

| Situation | Do |
|---|---|
| ⌥ keys stopped working | `pgrep skhd` empty? Run `skhd --restart-service`. Still nothing: Accessibility permission (below) |
| After `brew upgrade skhd` | run `skhd-refresh`, then switch `~/.local/bin/skhd` on again in Accessibility |
| skhd refused although switched on | macOS kept an old entry: remove it with `−`, add `~/.local/bin/skhd` again. Why: `/usr/bin/log show --last 1m --predicate 'process == "tccd"' \| grep skhd` |
| Tiling looks wrong | ⌥⇧R (restart yabai), ⌥⇧0 (balance) |
| An app shouldn't tile | add `yabai -m rule --add app="^Name$" manage=off` to `yabai/yabairc`, then ⌥⇧R |
| Update everything | `brew update && brew upgrade`, then in Neovim `Space L` → `U` |
| Install all Brewfile apps | `brew bundle --file ~/dotfiles/Brewfile` |
| Add a new config file | put it in the repo, add a `link` line to `install.sh`, run `./install.sh links`, commit |
| Undo a config change | `cd ~/dotfiles && git diff` to see it, `git checkout -- <file>` to undo |

## 13. Where every file goes

| Repo | Linked to |
|---|---|
| `zsh/.zshrc`, `.zprofile`, `.p10k.zsh` | `~/` |
| `git/.gitconfig`, `.gitignore_global` | `~/` (identity: `~/.gitconfig.local`, not in repo) |
| `nvim/` | `~/.config/nvim` |
| `vim/.vimrc` | `~/` (plain vim: `y` copies to the clipboard) |
| `wezterm/wezterm.lua`, `CHEATSHEET.md` | `~/.config/wezterm/` |
| `herdr/config.toml` | `~/.config/herdr/` |
| `yabai/yabairc`, `skhd/skhdrc` | `~/.yabairc`, `~/.skhdrc` |
| `vscode/keybindings.json`, `settings.json` | `~/Library/Application Support/Code/User/` |
| `bin/` (skhd-refresh, claude-usage-*) | `~/.local/bin/` |
| `claude/statusline-usage.sh` | `~/.claude/` |
| `Brewfile` | apps installed by `install.sh` |
