###############################################################################
#                                Zellij
#
# Auto-attach on incoming SSH, so reconnecting to a box (the NAS in particular)
# lands back in the same session with everything still running.
#
# The session is named after the host, so `zellij ls` from anywhere is readable
# and two different servers never collide.
#
# Deliberately NOT `exec zellij`: if zellij is broken or the terminfo is wrong,
# exec would kill the login shell and lock you out of a headless box over SSH.
# Falling through to a normal shell is the safe failure mode.
#
# Escape hatch, for one connection:
#
#   ssh host -t 'DOTFILES_NO_ZELLIJ=1 $SHELL -l'
#
# The assignment must be part of the remote command: DSM's sshd sets no
# AcceptEnv, so it drops every forwarded variable, LANG included. $SHELL rather
# than zsh, because on DSM that is /bin/sh reaching zsh via ~/.profile, and zsh
# is not on the PATH a remote command gets.
#
# DOTFILES_ZELLIJ_HOST arrives the same way, from the `nas` function in
# .zsh/zshrc_macos, and says the terminal on the other end is itself a Zellij
# pane. Since 0.45.0 a session works out that it is nested by looking for
# $ZELLIJ in its own environment, then announces itself to the session around
# it over an in-band escape sequence. That variable cannot survive the hop for
# the AcceptEnv reason above, so put it back here, and only around the command:
# left exported, it would be a lie in the plain shell that remains if zellij
# fails to start.
#
# The -z "$ZELLIJ" test above still guards what it always did, a pane inside a
# session on this same machine, which must not open another one.
###############################################################################
if (( $+commands[zellij] )) &&
  [[ -z "$ZELLIJ" &&
    -z "$DOTFILES_NO_ZELLIJ" &&
    -z "$EMACS" &&
    -z "$VIM" &&
    -z "$INSIDE_EMACS" &&
    -n "$SSH_TTY" &&
    -o interactive &&
    "$TERM_PROGRAM" != "vscode" &&
    "$TERMINAL_EMULATOR" != "JetBrains-JediTerm" ]]; then
  if [[ -n "$DOTFILES_ZELLIJ_HOST" ]]; then
    ZELLIJ=0 zellij attach --create "${HOST%%.*}"
  else
    zellij attach --create "${HOST%%.*}"
  fi
fi
