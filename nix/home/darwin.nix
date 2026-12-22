{ ... }:
{
  imports = [
    ./xdg.nix
    ./programs/gnupg.nix
    ./programs/git.nix
    ./programs/zsh.nix
    ./programs/bash.nix
    ./programs/direnv.nix
    ./programs/atuin.nix
    ./programs/zellij.nix
    ./activation/docker-plugins.nix
    ./activation/default-apps.nix
    ./activation/remove-lm-studio-login-item.nix
    ./activation/disable-ollama.nix
    ./activation/disable-onedrive.nix
    ./activation/disable-adobe-creative-cloud.nix
    ./activation/tflint-plugins.nix
  ];

  home.username = "julio";
  home.stateVersion = "26.11";
}
