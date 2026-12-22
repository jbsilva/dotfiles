{ ... }:
{
  imports = [
    ./nixpkgs.nix
    ./users.nix
    ./environment.nix
    ./programs/zsh.nix
    ./packages.nix
    ./git-extra-commands.nix
    ./cbz2scribecolor.nix
    ./fonts.nix
    ./homebrew.nix
    ./homebrew-missing-apps.nix
    ./mas.nix
    ./nix.nix
    ./security.nix
    ./secrets.nix
    ./system/meta.nix
    ./system/activation.nix
    ./system/defaults.nix
    ./home-manager.nix
  ];
}
