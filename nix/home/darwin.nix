{ link, pkgs, ... }:
{
  imports = [
    ./common.nix
    ./darwin-packages.nix
    ./programs/bash.nix
    ./programs/gnupg.nix
    ./programs/neovim.nix
    ./activation/docker-plugins.nix
    ./activation/default-apps.nix
    ./activation/remove-lm-studio-login-item.nix
    ./activation/disable-ollama.nix
    ./activation/disable-onedrive.nix
    ./activation/disable-adobe-creative-cloud.nix
    ./activation/tflint-plugins.nix
  ];

  # The linters are on $PATH everywhere, so a commit made outside the dev shell,
  # from a GUI client for one, still finds what the git hooks call.
  home.packages = import ../lint-tools.nix pkgs;

  # ~/.config is a real directory, with only the files tracked in git linked back
  # into it. Everything else an application writes there stays out of the repo.
  #
  # Granularity rule: link a whole directory only when it is entirely ours
  # (nvim). Where an application keeps its own state alongside our config, link
  # the individual files: VS Code has globalStorage/ and History/ in Code/, and
  # gh writes state.yml.
  xdg.configFile = {
    "Code/User/settings.json".source = link ".config/Code/User/settings.json";
    "Code/User/keybindings.json".source = link ".config/Code/User/keybindings.json";
    "gh/config.yml".source = link ".config/gh/config.yml";
    "gh/hosts.yml".source = link ".config/gh/hosts.yml";
  };
}
