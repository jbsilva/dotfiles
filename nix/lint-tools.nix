# The programs that the `local` hooks in prek.toml call straight off $PATH.
#
# One list, read by the dev shell in flake.nix (CI, Arch, WSL) and by
# home/darwin-packages.nix, so every machine lints with the same builds.
pkgs: with pkgs; [
  prek # runs the git hooks in prek.toml; drop-in pre-commit replacement in Rust
  nixfmt # official Nix formatter
  statix # lints Nix for antipatterns
  deadnix # finds unused Nix bindings (e.g. an unused `pkgs` argument)
  shellcheck # shell script linter
  stylua # Lua formatter
  gitleaks # secret scanner
  zsh # `zsh -n` parses the shell config
]
