###############################################################################
#                                   Plugins
#
# There is no plugin manager. On the Nix machines home-manager has already
# sourced everything by the time this file runs (~/.zshenv exports
# DOTFILES_PLUGINS_FROM_NIX=1). Everywhere else the plugins come from the
# system package manager and are sourced from wherever it put them.
#
# Install them with the native package manager:
#   Arch      pacman -S zsh-autosuggestions zsh-syntax-highlighting \
#                       zsh-history-substring-search zsh-completions
#   Debian    apt install zsh-autosuggestions zsh-syntax-highlighting
#   Synology  Entware packages neither one. Clone them into
#             ~/.local/share/zsh/plugins, which _plug_dirs below searches.
#
# Anything not found is simply skipped, so a machine with none of them still
# gets a working shell.
###############################################################################
if [[ -z $DOTFILES_PLUGINS_FROM_NIX ]]; then
  # Source the first candidate that exists. Order matters: syntax highlighting
  # wraps ZLE widgets and must come after anything else that does.
  function _load_plugin() {
    local candidate
    for candidate in "$@"; do
      if [[ -r $candidate ]]; then
        source "$candidate"
        return 0
      fi
    done
    return 1
  }

  # Prefixes to search, covering Arch, Debian/Ubuntu, Homebrew (Intel and Apple
  # Silicon), Entware on Synology, and a manual ~/.local install.
  _plug_dirs=(
    /usr/share/zsh/plugins
    /usr/share/zsh/vendor-completions
    /usr/share
    /opt/share            # Entware
    /opt/homebrew/share
    /usr/local/share
    "$HOME/.local/share/zsh/plugins"
  )

  for _p in $_plug_dirs; do
    _load_plugin \
      "$_p/zsh-autosuggestions/zsh-autosuggestions.zsh" && break
  done

  for _p in $_plug_dirs; do
    _load_plugin \
      "$_p/zsh-history-substring-search/zsh-history-substring-search.zsh" && break
  done

  # Last, for the reason above.
  for _p in $_plug_dirs; do
    _load_plugin \
      "$_p/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" && break
  done

  unset _p _plug_dirs
  unfunction _load_plugin

  # history-substring-search binds nothing by itself.
  if (( $+widgets[history-substring-search-up] )); then
    bindkey '^[[A' history-substring-search-up
    bindkey '^[[B' history-substring-search-down
    bindkey -M vicmd 'k' history-substring-search-up
    bindkey -M vicmd 'j' history-substring-search-down
  fi
fi
