###############################################################################
# The base of every home-manager profile: the MacBook, Arch, WSL and both
# Synology boxes.
#
# A tool that more than one machine needs goes here, once. A tool that one
# machine needs goes in that machine's file. The programs/ modules install
# atuin, delta, direnv, git and zsh themselves.
###############################################################################
{ config, pkgs, ... }:
let
  # The repo, as a path string. Not a Nix path literal: that would copy the
  # whole repo into the store and defeat the point of linking out of it.
  dotfiles = "${config.home.homeDirectory}/dotfiles";
in
{
  imports = [
    ./programs/atuin.nix
    ./programs/direnv.nix
    ./programs/git.nix
    ./programs/zellij.nix
    ./programs/zsh.nix
  ];

  # Module arguments for the files that link out of the repo.
  #
  # `link "x"` points at ~/dotfiles/x, not at a copy in the read-only store.
  # Applications write to these files (VS Code its settings.json, lazy.nvim its
  # lazy-lock.json), and an edit takes effect without a rebuild.
  _module.args = {
    inherit dotfiles;
    link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";
  };

  home = {
    username = "julio";
    stateVersion = "26.11";

    # The shell: .zshrc loads its sections, functions and completions from here.
    # `force` replaces a ~/.zsh symlink made by hand, which home-manager
    # otherwise refuses to overwrite.
    file.".zsh" = {
      source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/.zsh";
      force = true;
    };

    packages = with pkgs; [
      # -----------------------------------------------------------------------
      # Shell
      #
      # .zshrc guards each of these with `(( $+commands[...] ))`, so a missing
      # one degrades rather than breaks.
      # -----------------------------------------------------------------------
      bat # cat with syntax highlighting and paging; fzf previews with it
      eza # ls with git status, tree mode and icons; backs the k/kk aliases
      fzf # fuzzy finder; .zshrc feeds it fd and previews with bat
      starship # prompt
      vivid # generates LS_COLORS from a theme; .zshrc prefers it over dircolors
      zellij # terminal multiplexer; .zshrc auto-attaches to it on SSH
      zoxide # frecency-based cd, behind `z`

      # -----------------------------------------------------------------------
      # Search
      # -----------------------------------------------------------------------
      ack # Perl-based grep-alike
      fd # far friendlier and faster `find`
      ripgrep # fast grep

      # -----------------------------------------------------------------------
      # Git
      # -----------------------------------------------------------------------
      hunk # review-first diff viewer; git's pager for diff, log and show in git.nix
      tuicr # review TUI for local changes and PRs; `git review` in git/aliases
      git-absorb # auto-routes fixups into the right commit during rebase

      # -----------------------------------------------------------------------
      # Editing and data
      # -----------------------------------------------------------------------
      neovim # the editor; core.editor in git/config
      jq # JSON processor
      yq-go # the same for YAML/XML/TOML

      # -----------------------------------------------------------------------
      # Development
      # -----------------------------------------------------------------------
      just # command runner; see the Justfile at the repo root
      uv # fast Python package, project and interpreter manager

      # -----------------------------------------------------------------------
      # Files, archives and transfer
      # -----------------------------------------------------------------------
      exiftool # photo metadata; drives the exif_* aliases in .zshrc
      p7zip # 7z archives
      renameutils # qmv/qcp, behind the qmv* aliases
      rclone # sync to and from cloud storage and the NAS
      restic # fast deduplicating encrypted backups
    ];
  };
}
