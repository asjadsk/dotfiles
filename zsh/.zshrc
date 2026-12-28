# Powerlevel10k instant prompt: keep at the top (prompt shows before the rest loads).
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Oh My Zsh + Powerlevel10k (run `p10k configure` to restyle the prompt)
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)   # syntax-highlighting must stay last
source "$ZSH/oh-my-zsh.sh"
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

export EDITOR=nvim VISUAL=nvim

# fzf: Ctrl+R history, Ctrl+T insert a file path, Option+C jump into a folder.
# fd does the listing: fast, includes dotfiles, skips .git and anything in .gitignore.
source <(fzf --zsh)
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'

# cf [dir]: fuzzy-pick a folder under dir (default: here) and cd into it
cf() { local d; d=$(fd --type d --hidden --exclude .git . "${1:-.}" | fzf) && cd "$d"; }

# WezTerm sends Shift+Space as CSI 32;2u (for Neovim). In the shell, just type a space.
bindkey -s '^[[32;2u' ' '
