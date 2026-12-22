###############################################################################
#                            pixi, uv and uvx
#
# $PATH is set in the Vars section; their completions are cached onto $fpath by
# the Completions section, which is why nothing is needed here.
###############################################################################


###############################################################################
#                                .NET
# curl -sSL https://dot.net/v1/dotnet-install.sh | bash /dev/stdin --channel 3.1
# curl -sSL https://dot.net/v1/dotnet-install.sh | bash /dev/stdin --channel 8.0
###############################################################################
if [[ -d "$HOME/.dotnet" ]]; then
  export DOTNET_ROOT=$HOME/.dotnet
  addToPathEnd $DOTNET_ROOT
  addToPathEnd $DOTNET_ROOT/tools
fi


###############################################################################
#                       Toolchain versions: mise, else nvm
#
# mise (https://mise.jdx.dev) manages node, python and go versions from a
# single .tool-versions/mise.toml, activated per directory. nvm loads only when
# mise is absent: running both leaves two tools fighting over the node on $PATH.
#
#   mise use --global node@lts      # then ~/.config/nvm can go
#
# Commented out while `mise ls` is empty: node comes from nodejs_24 in
# darwin-packages.nix, so activating mise buys nothing and costs 20 ms of every
# interactive shell. Uncomment it once mise has a toolchain to manage, and route
# it through `_cached_init` in the Completions section at the same time.
#
# The cache halves that cost and cannot remove it, because defining the chpwd
# hook is most of it. Measured against a bare `zsh -f -c exit` of 4.2 ms:
#
#   eval "$(mise activate zsh)"   20.1 ms   fork ~9 ms, hook definition ~11 ms
#   source of a cached file       11.5 ms
###############################################################################
# if (( $+commands[mise] )); then
#   eval "$(mise activate zsh)"
# fi

# nvm is the fallback, and runs only while mise is off. Two of them on at once
# leaves both fighting over the node on $PATH.
if [[ -d "$HOME/.config/nvm" ]]; then
  export NVM_DIR="$HOME/.config/nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
  [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
fi


###############################################################################
#                                LM Studio
###############################################################################
# Added by LM Studio CLI (lms)
if [[ -d "$HOME/.lmstudio/bin" ]]; then
  export LM_STUDIO_PATH="$HOME/.lmstudio/bin"
  addToPathEnd $LM_STUDIO_PATH
fi
# End of LM Studio CLI section


###############################################################################
#                                VS Code
###############################################################################
if [[ "$TERM_PROGRAM" == "vscode" ]]; then
  if (( $+commands[code-insiders] )); then
    . "$(code-insiders --locate-shell-integration-path zsh)"
  else
    . "$(code --locate-shell-integration-path zsh)"
  fi
fi


###############################################################################
#                          AWS CLI completions
###############################################################################
if (( $+commands[aws_completer] )); then
  complete -C aws_completer aws
fi


###############################################################################
#                                Nexus Tools
###############################################################################
if [[ -d "$HOME/.nexus-tools" ]]; then
  export NEXUS_TOOLS_PATH="$HOME/.nexus-tools"
  addToPathEnd $NEXUS_TOOLS_PATH
fi
