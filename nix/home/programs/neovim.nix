{ pkgs, link, ... }:
{
  # The Neovim config and what its plugins need, for the machines where it runs:
  # the MacBook, Arch and WSL. The Synology boxes leave it out, because
  # nvim-treesitter compiles parsers and Mason runs npm, and DSM has neither a C
  # compiler nor Node. They get nvim from common.nix, on its defaults.
  #
  # The whole directory is ours, so it is one link. .gitignore covers what
  # plugins write there.
  xdg.configFile."nvim".source = link ".config/nvim";

  home.packages = [
    pkgs.tree-sitter # nvim-treesitter's `main` branch needs it to build parsers
  ];
}
