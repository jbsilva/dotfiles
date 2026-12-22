###############################################################################
#               Julio's ~/.zshrc file
#
#                      ( O O )
#               ====oOO==(_)==OOo=====
#
# License:
#           Copyright (c) 2011-2026, Julio Batista Silva <julio@juliobs.com>
#                       All Rights Reserved
#
#           This program is free software. It comes without any warranty, to
#           the extent permitted by applicable law. You can redistribute it
#           and/or modify it under the terms of the Do What The Fuck You Want
#           To Public License, Version 2, as published by Sam Hocevar. See
#           http://www.wtfpl.net/txt/copying for more details.
#
# Created:      12 Aug 2011
#
# Download: https://github.com/jbsilva/dotfiles
###############################################################################


###############################################################################
# Source ~/.zprofile
###############################################################################
if [[ -s "$HOME/.zprofile" ]]; then
  source "$HOME/.zprofile"
fi


###############################################################################
# Security test
###############################################################################
# Don't do anything for non-interactive shells
[[ -z "$PS1" ]] && return

# Return if zsh is called from Vim
if [[ -n $VIMRUNTIME ]]; then
  return 0
fi


###############################################################################
# Sections
#
# Everything else is in ~/.zsh/rc, one file per subject, sourced in the order of
# the number in its name. The order matters: $PATH before the completions,
# compinit before the plugins, the platform before the aliases, and Atuin after
# the keybindings.
#
# Glob qualifiers: N = null_glob (no error when nothing matches), . = plain files.
###############################################################################
for _rc_file in "$HOME"/.zsh/rc/*.zsh(N.); do
  source "$_rc_file"
done
unset _rc_file
