###############################################################################
# Path Functions
###############################################################################

# Use $path array and force unique values
typeset -U path PATH

# Add to beginning of PATH
function addToPathStart {
  path=("$1" $path)
}

# Add to end of PATH
function addToPathEnd {
  path+=("$1")
}


###############################################################################
#                                     Vars
# Some will be in ~/.xprofile
###############################################################################
addToPathStart /usr/local/sbin
addToPathStart $HOME/.local/bin
addToPathStart $HOME/bin

# pixi installs itself outside any package manager. Added here rather than
# further down because the completion cache below has to see it on $PATH.
if [[ -d $HOME/.pixi/bin ]]; then
  addToPathStart $HOME/.pixi/bin
fi

# Neovim compiled from source
if (( ! $+commands[nvim] )); then
  if [[ -d $HOME/.local/nvim/bin ]]; then
    addToPathStart $HOME/.local/nvim/bin
  fi
fi

if [[ -z "$XDG_CONFIG_HOME" ]]; then
  export XDG_CONFIG_HOME=$HOME/.config
fi

# With $XDG_CONFIG_HOME set, sops looks for its age key under ~/.config. The
# key lives where sops-nix reads it at activation; see secrets/README.md.
if [[ $OSTYPE == darwin* ]]; then
  export SOPS_AGE_KEY_FILE="$HOME/Library/Application Support/sops/age/keys.txt"
fi

# Neovim exports $NVIM itself, set to its RPC socket, and that is how tools
# detect "running inside a :terminal". So do not use NVIM as a scratch variable
# here -- it made every shell look like a nested Neovim.
export NVIM_PYTHON_LOG_FILE_PATH=~/.config/nvim/nvimlog
export VISUAL=nvim
export EDITOR=nvim

# zsh sets $OSTYPE natively, so the common cases need no `uname` fork.
case $OSTYPE in
  darwin*) export OS=Darwin ;;
  linux*) export OS=Linux ;;
  *) export OS="$(uname -s)" ;;
esac

export USER_NAME='Julio'
export USER_FULLNAME='Julio Batista Silva'
export USER_EMAIL='julio@juliobs.com'
export USER_GITHUB='jbsilva'
# strftime from zsh/datetime rather than a `date` fork.
zmodload zsh/datetime
strftime -s _year '%Y' $EPOCHSECONDS
export USER_COPYRIGHT="Copyright (c) $_year, $USER_FULLNAME"
unset _year

# Colors
export DEFAULT_FOREGROUND=006 DEFAULT_BACKGROUND=235
export DEFAULT_COLOR=$DEFAULT_FOREGROUND

# Language
#
# LANG alone, not LC_ALL. LC_ALL overrides every LC_* category and cannot be
# overridden per category, so with it set there is no way to ask for a German
# LC_TIME or a C LC_COLLATE for one command. LANG is the fallback every
# unset category already reads.
export LANG='en_US.UTF-8'

# gpg: the terminal the agent asks for a passphrase on.
#
# The agent keeps whichever terminal it first saw. Start it from something with
# no terminal, a hook or a remote command, and every later prompt goes there:
# pinentry then reports "Screen or window too small" rather than asking. Only
# set it where there is a terminal to name.
if [[ -t 0 ]]; then
  export GPG_TTY=${TTY:-$(tty)}
fi

# Terminal Emulator
#
# Leave $TERM alone. Terminals set it themselves and ship matching terminfo
# (ghostty -> xterm-ghostty, wezterm -> wezterm); overwriting it costs
# truecolor and undercurl support.
#
# Read $TERM_PROGRAM directly when the terminal's identity is needed. Deriving a
# variable for it here costs a `ps` on the parent pid in every shell started by
# something that does not set $TERM_PROGRAM, which is the fallback such a
# derivation needs.

# Only provide a sane fallback when the terminal told us nothing useful.
if [[ -z $TERM || $TERM == (dumb|unknown) ]]; then
  export TERM="xterm-256color"
fi

# A $TERM with no terminfo entry costs the whole line editor, not just colours:
# ZLE never starts, leaving no backspace and no ^L. SSH is where it bites, when
# the local $TERM reaches a host that has never heard of it.
#
# An empty $terminfo is the failed lookup; assigning to $TERM re-reads it, which
# repairs the running shell. Widening the search path is better but has to
# happen in .zshenv -- ncurses caches it before .zshrc is read.
zmodload zsh/terminfo
if (( ! ${#terminfo} )); then
  export TERM="xterm-256color"
fi
