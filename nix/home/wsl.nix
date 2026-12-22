###############################################################################
# Ubuntu under WSL on the work machine.
#
# Standalone home-manager, as on the Synology: it runs neither NixOS nor
# nix-darwin, so there is no system configuration to hang this off. It shares
# this flake, and so flake.lock, with the MacBook.
###############################################################################
{
  imports = [
    ./common.nix
    ./programs/neovim.nix
  ];

  home.homeDirectory = "/home/julio";

  # Git Credential Manager from Git for Windows, so that WSL and Windows share
  # one login. The backslash is for the shell that git runs the helper in.
  programs.git.settings.credential.helper =
    "/mnt/c/Program\\ Files/Git/mingw64/bin/git-credential-manager.exe";
}
