###############################################################################
#                                    Rust
###############################################################################
if [[ -d $HOME/.cargo/bin ]]; then
  addToPathStart $HOME/.cargo/bin
  # . "$HOME/.cargo/env"
fi


###############################################################################
#                                    Go
###############################################################################
if [[ -d $HOME/.local/go/bin ]]; then
  addToPathStart $HOME/.local/go/bin
elif [[ -d /usr/local/go/bin ]]; then
  addToPathStart /usr/local/go/bin
fi
