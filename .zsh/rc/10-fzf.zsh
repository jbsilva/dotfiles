###############################################################################
# FZF - Command-line fuzzy finder
#
# fzf is declared in nix/home/common.nix. Since fzf 0.48 the shell
# integration (Ctrl-T files, Ctrl-R history, Alt-C cd, ** completion) is emitted
# by `fzf --zsh`, so no install script or generated ~/.fzf.zsh is needed.
###############################################################################
if (( $+commands[fzf] )); then
  source <(fzf --zsh)

  # Use fd for traversal: respects .gitignore and is much faster than find.
  if (( $+commands[fd] )); then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
  fi

  # Preview file contents with bat, directory contents with eza.
  if (( $+commands[bat] )); then
    export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
  fi
  if (( $+commands[eza] )); then
    export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always {}'"
  fi
elif [[ -f ~/.fzf.zsh ]]; then
  # Fallback for machines still using the old fzf install script.
  source ~/.fzf.zsh
fi
