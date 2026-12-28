# Login shell: runs once per terminal session. PATH lives here; .zshrc is for interactive setup.

eval "$(/opt/homebrew/bin/brew shellenv)"

typeset -U path   # drop duplicate PATH entries
path=(
  $HOME/.local/bin                     # own scripts (skhd-refresh, pipx tools)
  $HOME/.npm-global/bin                # npm install -g
  $HOME/go/bin                         # go install
  $HOME/.unity/bin                     # Unity CLI
  $HOME/.antigravity/antigravity/bin   # Antigravity
  $path
)
export PATH
