# WezTerm + herdr cheat sheet        (open anytime: Ctrl+a  then  ?)

Two "prefix" keys — press it, let go, then press the next key:
  WezTerm leader = Ctrl+a   (1 second to press the next key)
  herdr prefix   = Ctrl+b   (works inside a herdr tab)
"⌘" = Cmd, "⌥" = Option, "⇧" = Shift, "⌃" = Ctrl

## WezTerm — your custom keys

| Key                | What it does                                              |
|--------------------|-----------------------------------------------------------|
| ⌘ D                | Split pane right (side by side)                           |
| ⌘ ⇧ D              | Split pane down (top / bottom)                            |
| Ctrl+a  \|         | Split right (leader version, Shift+\)                     |
| Ctrl+a  -          | Split down                                                |
| Ctrl+a  h j k l    | Move to pane left / down / up / right                     |
| Ctrl+a  z          | Zoom current pane (fill window) / unzoom                  |
| Ctrl+a  x  or ⌘ W  | Close current pane                                        |
| Ctrl+a  ,          | Rename current tab                                        |
| Ctrl+a  u          | Claude usage dashboard in a right-side split              |
| Ctrl+a  ⇧U         | Claude usage dashboard in its own tab                     |
| Ctrl+a  ⇧H         | Open herdr in a new tab                                   |
| Ctrl+a  ?          | Open this cheat sheet in a side pane (q to close)         |
| ⌘ ⇧ B  or Ctrl+a o | Cycle background: Glass → Clear → Solid                   |
| ⌘ + right-click    | Also cycles the background                                |
| ⌘ Enter / ⌃⌘ F     | Glass full screen (keeps blur + wallpaper), again = back  |
| Ctrl+a  f          | True macOS full screen (hides menu bar, loses blur)       |
| ⌥ ← / ⌥ →          | Jump one word left / right                                |
| ⌘ ← / ⌘ →          | Jump to start / end of line                               |
| ⌘ Backspace        | Delete whole line                                         |

## WezTerm — built-in keys worth knowing

| Key                | What it does                                              |
|--------------------|-----------------------------------------------------------|
| ⌘ T / ⌘ N          | New tab / new window                                      |
| ⌘ 1 … ⌘ 9          | Go to tab 1…9                                             |
| ⌘ ⇧ [  /  ⌘ ⇧ ]    | Previous / next tab                                       |
| ⌘ ⇧ P              | Command palette (search any action, "Background: …")      |
| ⌘ F                | Search the scrollback                                     |
| ⌘ K                | Clear scrollback                                          |
| ⌘ + / ⌘ - / ⌘ 0    | Font bigger / smaller / reset                             |
| ⌃⇧ X               | Copy mode (vim keys to select, y to copy, Esc to exit)    |
| ⌃⇧ Space           | Quick select (hint letters to copy URLs, hashes, paths)   |
| ⌘ C / ⌘ V          | Copy / paste                                              |
| ⌘ Q                | Quit WezTerm                                              |

## herdr — keys (prefix = Ctrl+b, then the key)

| Key           | What it does                                     |
|---------------|--------------------------------------------------|
| ?             | herdr's own help (shows every binding)           |
| s             | Settings                                         |
| q             | Detach (herdr keeps running; `herdr` reattaches) |
| ⇧R            | Reload config                                    |
| w             | Workspace picker                                 |
| g             | Go to…                                           |
| ⇧N            | New workspace                                    |
| ⇧W / ⇧D       | Rename / close workspace                         |
| ⇧G            | New git worktree                                 |
| c             | New tab                                          |
| n / p         | Next / previous tab                              |
| 1 … 9         | Go to tab 1…9                                    |
| ⇧T / ⇧X       | Rename / close tab                               |
| v             | Split pane vertically (side by side)             |
| -             | Split pane horizontally (top / bottom)           |
| h j k l       | Move to pane left / down / up / right            |
| Tab / ⇧Tab    | Next / previous pane                             |
| z             | Zoom pane / unzoom                               |
| x             | Close pane                                       |
| r             | Resize mode (arrows or h j k l, Esc to finish)   |
| ⇧P            | Rename pane                                      |
| e             | Open scrollback in your editor                   |
| b             | Show / hide sidebar                              |
| o             | Jump to the pane a notification came from        |

herdr commands (in a normal shell):
  herdr                     start or reattach your saved session
  herdr status              is it running?
  herdr server stop         stop it completely
  herdr update              update herdr
  herdr config reset-keys   undo custom key changes (backs up config)

## Status bar (bottom)

| Part                        | Meaning                                            |
|-----------------------------|----------------------------------------------------|
| Left pill (Glass/Clear/Solid) | Current background mode                          |
| ◔ 5h NN% ▰▰▱▱ ⌛ XhYYm       | Real % of your 5-hour Claude limit used + time to reset. Green <50, yellow <75, peach <90, red ≥90 (🔥 flashes) |
| block $ · $/h · left · today $ | ccusage cost estimate (local logs, not the limit) |
| workspace name · clock      | WezTerm workspace and time                         |

## Good to know

- The 5h % only updates while a Claude Code session is open (its status line
  saves it). Between sessions the bar keeps the last value until the window resets.
- Don't use the green window button or ⌥ Enter for full screen — they use macOS
  full screen, which goes black. Use ⌘ Enter.
- For a truly edge-to-edge glass full screen: System Settings → Control Center →
  "Automatically hide and show the menu bar", and auto-hide the Dock.
- Ctrl+a goes to WezTerm, Ctrl+b goes to herdr — they never clash.
  Inside herdr, prefer herdr's splits (Ctrl+b v / -) so herdr remembers the layout.
- Background mode resets to Glass when WezTerm restarts.
- Config edits apply as soon as you save (WezTerm auto-reloads).

## Files

| File                                   | Purpose                                  |
|----------------------------------------|------------------------------------------|
| ~/.config/wezterm/wezterm.lua          | WezTerm config (backups: wezterm.lua.bak-*) |
| ~/.config/wezterm/CHEATSHEET.md        | This file                                |
| ~/.config/herdr/config.toml            | herdr config (keys section = rebinding)  |
| ~/.claude/statusline-usage.sh          | Claude Code status line, saves the 5h %  |
| ~/.local/bin/claude-usage-cache        | Builds the usage text for the bar        |
| ~/.local/bin/claude-usage-live         | The live usage dashboard (Ctrl+a u)      |
| ~/.cache/claude-ratelimits.json        | Saved 5h / weekly % (auto-written)       |
