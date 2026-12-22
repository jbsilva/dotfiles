###############################################################################
#                              Shell conveniences
#
# Small things a framework would normally provide, written out natively so they
# work on every machine.
###############################################################################

# --- editor: edit the current command line in $EDITOR (bound to `vv` below) ---
autoload -Uz edit-command-line
zle -N edit-command-line

# --- terminal: set the window/tab title to the running command and cwd -------
if [[ -z $DOTFILES_DISABLE_AUTO_TITLE ]]; then
  function _set_terminal_title() { print -Pn "\e]0;$1\a" }
  function _title_precmd()  { _set_terminal_title "%~" }
  function _title_preexec() { _set_terminal_title "${1%% *} | %~" }
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd  _title_precmd
  add-zsh-hook preexec _title_preexec
fi

alias x=extract # .zsh/functions/extract

# --- utility: pbcopy/pbpaste on Linux, which macOS provides natively --------
if [[ $OS == Linux ]] && (( ! $+commands[pbcopy] )); then
  if (( $+commands[wl-copy] )); then
    alias pbcopy='wl-copy'
    alias pbpaste='wl-paste'
  elif (( $+commands[xclip] )); then
    alias pbcopy='xclip -selection clipboard -in'
    alias pbpaste='xclip -selection clipboard -out'
  fi
fi

# --- LS_COLORS: one palette, read by both GNU ls and eza ---------------------
# vivid generates it from a named theme; `vivid themes` lists the alternatives.
# dircolors is the fallback where vivid is not installed.
if (( $+commands[vivid] )); then
  export LS_COLORS="$(vivid generate one-dark 2>/dev/null)"
elif (( $+commands[dircolors] )); then
  eval "$(dircolors -b)"
fi

# ls defaults to no colour and has to be asked for it. Recent GNU and BSD ls
# both take --color; older BSD and busybox (the NAS) only honour CLICOLOR.
# Only GNU ls reads LS_COLORS -- BSD falls back to its own palette via LSCOLORS.
if ls --color=auto /dev/null >/dev/null 2>&1; then
  alias ls='ls --color=auto'
else
  export CLICOLOR=1
fi

# `auto` means colour only when stdout is a terminal, so pipes stay clean.
if echo | grep --color=auto '' >/dev/null 2>&1; then
  alias grep='grep --color=auto'
  alias egrep='egrep --color=auto'
  alias fgrep='fgrep --color=auto'
fi
