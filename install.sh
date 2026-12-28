#!/usr/bin/env bash
# Set up a Mac from these dotfiles. Safe to run again: finished steps are skipped.
#
#   ./install.sh          everything: Homebrew apps, zsh theme, links, window manager
#   ./install.sh links    only (re)create the config links
#
# Existing config files are moved to <name>.bak-<time> before a link replaces them.
set -euo pipefail

DOT="$(cd "$(dirname "$0")" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"

# link <file in repo> <place it should appear>
link() {
  local src="$DOT/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then return; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "$dst.bak-$TS"
    echo "  backed up $dst"
  fi
  ln -s "$src" "$dst"
  echo "  linked $dst"
}

links() {
  echo "==> config links"
  link zsh/.zshrc              ~/.zshrc
  link zsh/.zprofile           ~/.zprofile
  link zsh/.p10k.zsh           ~/.p10k.zsh
  link git/.gitconfig          ~/.gitconfig
  link git/.gitignore_global   ~/.gitignore_global
  link nvim                    ~/.config/nvim
  link vim/.vimrc              ~/.vimrc
  link wezterm/wezterm.lua     ~/.config/wezterm/wezterm.lua
  link wezterm/CHEATSHEET.md   ~/.config/wezterm/CHEATSHEET.md
  link herdr/config.toml       ~/.config/herdr/config.toml
  link yabai/yabairc           ~/.yabairc
  link skhd/skhdrc             ~/.skhdrc
  link bin/skhd-refresh        ~/.local/bin/skhd-refresh
  link bin/claude-usage-cache  ~/.local/bin/claude-usage-cache
  link bin/claude-usage-live   ~/.local/bin/claude-usage-live
  link claude/statusline-usage.sh ~/.claude/statusline-usage.sh
  local vsc="$HOME/Library/Application Support/Code/User"
  link vscode/keybindings.json "$vsc/keybindings.json"
  link vscode/settings.json    "$vsc/settings.json"
  [ -f ~/.gitconfig.local ] || echo "  note: create ~/.gitconfig.local with your git [user] name and email"
}

vscode_extensions() {
  echo "==> VS Code extensions"
  local code="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
  if [ ! -x "$code" ]; then echo "  VS Code not installed, skipped"; return; fi
  local have; have="$("$code" --list-extensions)"
  while read -r ext; do
    if ! grep -qix "$ext" <<<"$have"; then
      "$code" --install-extension "$ext" >/dev/null && echo "  installed $ext"
    fi
  done < "$DOT/vscode/extensions.txt"
}

brew_apps() {
  echo "==> Homebrew apps"
  if ! command -v brew >/dev/null; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
  brew bundle --file "$DOT/Brewfile"
}

zsh_theme() {
  echo "==> oh-my-zsh, Powerlevel10k, plugins"
  [ -d ~/.oh-my-zsh ] || RUNZSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  local c="$HOME/.oh-my-zsh/custom"
  [ -d "$c/themes/powerlevel10k" ] || git clone --depth=1 https://github.com/romkatv/powerlevel10k "$c/themes/powerlevel10k"
  [ -d "$c/plugins/zsh-autosuggestions" ] || git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$c/plugins/zsh-autosuggestions"
  [ -d "$c/plugins/zsh-syntax-highlighting" ] || git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting "$c/plugins/zsh-syntax-highlighting"
}

window_manager() {
  echo "==> yabai + skhd"
  yabai --start-service 2>/dev/null || yabai --restart-service
  "$DOT/bin/skhd-refresh"
  cat <<'EOF'

  Last step, by hand (macOS allows nothing else):
  System Settings > Privacy & Security > Accessibility, click +, Cmd+Shift+G, add and switch on:
    /opt/homebrew/bin/yabai
    ~/.local/bin/skhd
  Then run:  yabai --restart-service; skhd --restart-service
EOF
}

case "${1:-all}" in
  links) links ;;
  all)   brew_apps; zsh_theme; links; vscode_extensions; window_manager ;;
  *)     echo "usage: $0 [links]"; exit 1 ;;
esac
