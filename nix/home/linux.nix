###############################################################################
# Arch on the desktop, and Ubuntu under WSL on the work machine.
#
# Standalone home-manager, as on the Synology: these run neither NixOS nor
# nix-darwin, so there is no system configuration to hang this off. They share
# this flake, and so flake.lock, with the MacBook.
#
# .zshrc tells the two apart at runtime through $DOTFILES_PLATFORM.
#
# This does not install a desktop. Arch keeps its own packages under pacman.
# Linux-only XDG files stay in linux/config/ and are linked by hand, because
# .config/ is shared with macOS. See the Layout section of the README.
###############################################################################
{
  imports = [
    ./common.nix
    ./programs/neovim.nix
  ];

  home.homeDirectory = "/home/julio";
}
