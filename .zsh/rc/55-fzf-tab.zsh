###############################################################################
#                                  fzf-tab
#
# Replaces the completion menu with an fzf picker. It sits on top of zsh's own
# completers, so everything above still applies -- the candidate list is built
# by zsh with the matcher-list, fzf only chooses among it. `ls nix/home/pack`
# still finds darwin-packages.nix.
#
# Sourced here, at file scope, which is what upstream documents. It must land
# after compinit and before zsh-syntax-highlighting.
#
# Do not defer it into a ZLE widget on the first <Tab>, tempting as the ~115 ms
# of startup is. A ZLE widget is not a safe context to source it from: line 9 of
# fzf-tab.zsh runs a command substitution, which fails there with "write error:
# bad file descriptor", and the half-initialised module check then reaches its
# `read -q` rebuild prompt and waits on it. The symptom is a first <Tab> in a
# cold terminal hanging ~15 s before flashing the error.
#
# $DOTFILES_FZF_TAB is exported from ~/.zshenv on the Nix machines; elsewhere
# the usual prefixes are searched.
###############################################################################
function _fzf_tab_configure() {
  zstyle ':fzf-tab:*' fzf-flags --height=45% --layout=reverse --border
  # Accept the current match with Enter; / keeps drilling into directories.
  zstyle ':fzf-tab:*' continuous-trigger '/'
  if (( $+commands[eza] )); then
    zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always --icons $realpath'
    zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -1 --color=always --icons $realpath'
  fi
  if (( $+commands[bat] )); then
    zstyle ':fzf-tab:complete:*:*' fzf-preview \
      '[[ -d $realpath ]] && ls -1 "$realpath" || bat --color=always --style=plain --line-range=:100 "$realpath" 2>/dev/null'
  fi
  # fzf-tab draws the list itself, so zsh should not also open its own menu.
  zstyle ':completion:*' menu no
}

() {
  local candidate
  for candidate in \
    "$DOTFILES_FZF_TAB" \
    /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh \
    /opt/homebrew/share/fzf-tab/fzf-tab.plugin.zsh \
    /usr/share/fzf-tab/fzf-tab.plugin.zsh \
    "$HOME/.local/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh"
  do
    if [[ -n $candidate && -r $candidate ]]; then
      source "$candidate"
      _fzf_tab_configure
      return
    fi
  done
}
