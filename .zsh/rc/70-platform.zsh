###############################################################################
# OS specific stuff
###############################################################################
#
# $DOTFILES_PLATFORM is set to one of: macos, synology, wsl, linux.
# Scripts and prompts can branch on it instead of re-detecting.
#
case $OS in
Darwin)
  export DOTFILES_PLATFORM=macos
  # Run `sw_vers -productVersion` directly where the macOS version is needed.
  # Exporting it from here costs ~6 ms of every shell start, whether or not
  # anything goes on to read it.
  [[ -f "$HOME/.zsh/zshrc_macos" ]] && source "$HOME/.zsh/zshrc_macos"
  ;;
Linux)
  # Synology DSM: /etc/synoinfo.conf is present on every DSM install and on
  # nothing else. Checked before WSL: DSM is never WSL.
  if [[ -f /etc/synoinfo.conf ]]; then
    export DOTFILES_PLATFORM=synology
    [[ -f "$HOME/.zsh/zshrc_synology" ]] && source "$HOME/.zsh/zshrc_synology"
  # WSL sets $WSL_DISTRO_NAME; the osrelease check covers older builds.
  elif [[ -n $WSL_DISTRO_NAME ]] || grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; then
    export DOTFILES_PLATFORM=wsl
    [[ -f "$HOME/.zsh/zshrc_wsl" ]] && source "$HOME/.zsh/zshrc_wsl"
  else
    export DOTFILES_PLATFORM=linux
  fi
  # The generic Linux file loads on every Linux, including WSL and DSM.
  [[ -f "$HOME/.zsh/zshrc_linux" ]] && source "$HOME/.zsh/zshrc_linux"
  ;;
*)
  export DOTFILES_PLATFORM=unknown
  ;;
esac

# $HOME/bin wins, so a binary installed by hand beats a packaged one of the same
# name. It is added at the top of this file too, but the platform files prepend
# after that: Entware puts /opt/bin in front on DSM. `typeset -U path` keeps the
# first copy of a duplicate, so prepending an entry that is already present
# moves it to the front rather than adding a second one.
addToPathStart $HOME/bin
