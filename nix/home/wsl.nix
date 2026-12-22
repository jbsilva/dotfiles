###############################################################################
# Ubuntu under WSL on the work machine: linux.nix, plus the Windows side.
###############################################################################
{
  imports = [ ./linux.nix ];

  # Git Credential Manager from Git for Windows, so that WSL and Windows share
  # one login. The backslash is for the shell that git runs the helper in.
  programs.git.settings.credential.helper =
    "/mnt/c/Program\\ Files/Git/mingw64/bin/git-credential-manager.exe";
}
