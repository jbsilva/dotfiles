###############################################################################
#                          Git aliases (oh-my-zsh)
#
# gp, gst, gco and ~200 others, plus git_current_branch / git_main_branch.
#
# Sourced from the oh-my-zsh package rather than copied into this repo, so the
# set tracks upstream instead of drifting from a snapshot. On the Nix machines
# $DOTFILES_OMZ points at the pinned store path and moves with flake.lock;
# elsewhere a local oh-my-zsh checkout is used if there is one.
#
# lib/git.zsh has to come first: the plugin's aliases call git_current_branch,
# which is defined there, not in the plugin. Both need compinit to have run
# already, for compdef.
#
# Git's own aliases -- `git co`, `git st` -- are separate, in git/aliases.
###############################################################################
() {
  local omz
  for omz in "$DOTFILES_OMZ" "$HOME/.oh-my-zsh" /usr/share/oh-my-zsh /opt/homebrew/share/oh-my-zsh; do
    [[ -n $omz && -r $omz/plugins/git/git.plugin.zsh ]] || continue
    source "$omz/lib/git.zsh"
    source "$omz/plugins/git/git.plugin.zsh"
    return
  done
}
