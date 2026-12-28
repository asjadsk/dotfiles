# dotfiles

My Mac setup: zsh (oh-my-zsh + Powerlevel10k), Neovim, WezTerm + herdr, yabai + skhd, VS Code keybindings.
The real files live here; `install.sh` links them into place, so editing the usual
paths (`~/.zshrc`, `~/.config/nvim`, ...) edits this repo.

## New Mac

    xcode-select --install
    git clone https://github.com/asjadsk/dotfiles ~/dotfiles
    ~/dotfiles/install.sh

Then:
- give Accessibility permission to yabai and skhd (the script prints how)
- create `~/.gitconfig.local` with your git identity (kept out of this repo):

      git config --file ~/.gitconfig.local user.name  "your name"
      git config --file ~/.gitconfig.local user.email "you@example.com"

## Save changes

    cd ~/dotfiles && git add -A && git commit -m "update" && git push

## Pull changes on another Mac

    cd ~/dotfiles && git pull        # new files? run ./install.sh links

## What is where

| Repo | Linked to |
|---|---|
| zsh/ | ~/.zshrc, ~/.zprofile, ~/.p10k.zsh |
| git/ | ~/.gitconfig, ~/.gitignore_global (identity in ~/.gitconfig.local) |
| vscode/ | VS Code keybindings.json, settings.json; extensions.txt is installed by install.sh |
| nvim/ | ~/.config/nvim |
| wezterm/ | ~/.config/wezterm/wezterm.lua |
| herdr/ | ~/.config/herdr/config.toml |
| yabai/, skhd/ | ~/.yabairc, ~/.skhdrc |
| bin/skhd-refresh | ~/.local/bin/skhd-refresh (run after `brew upgrade skhd`) |
| Brewfile | the apps `install.sh` installs |

## Window keys (skhd)

| Keys | Action |
|---|---|
| Option + H / L / I / J | focus left / right / up / down |
| Option + Shift + H / L / I / J | swap window |
| Ctrl + Option + H / L / I / J | move the border |
| Option + F | fullscreen toggle |
| Option + E / R | flip split / rotate layout |
| Option + Shift + Space / 0 / R | float / balance / restart yabai |

## Shell keys (fzf)

| Keys | Action |
|---|---|
| Ctrl + R | search command history |
| Ctrl + T | insert a file path |
| Option + C / `cf [dir]` | jump into a folder |
| → | accept the grey autosuggestion |
