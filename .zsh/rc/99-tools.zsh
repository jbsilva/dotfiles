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
#                                   nvm
#
# For a machine without Nix. The MacBook takes node from nodejs_24 in
# darwin-packages.nix and has no ~/.config/nvm, so it skips this.
###############################################################################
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
