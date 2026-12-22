{
  dotfiles,
  lib,
  pkgs,
  ...
}:
{
  ###########################################################################
  # hunk and delta: diffs in terminal git.
  #
  # hunk (https://hunk.dev) is the diff viewer: the pager for `git diff`,
  # `git log` and `git show`, and the difftool. It reads a unified diff on
  # stdin and opens its review UI; output that is not a diff, such as a plain
  # `git log`, goes on to `less -R`.
  #
  # delta keeps the two jobs hunk does not do: `git blame` and the diff filter
  # for `git add -p`. `enableGitIntegration` also sets pager.diff, pager.log
  # and pager.show to delta, and those beat core.pager, so programs.git below
  # overrides exactly those three with mkForce.
  #
  # hunk comes from common.nix, delta from the module below. Complementary to
  # Fork, not competing with it: Fork is for browsing history and staging, these
  # are for the terminal.
  ###########################################################################
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true; # n / N jump between files, as in less
      line-numbers = true;
      hyperlinks = true; # file:line links Rex can open
      syntax-theme = "TwoDark"; # close to the nvim tokyonight-night palette
    };
  };

  programs.git = {
    enable = true;
    # On iniContent, not settings: home-manager copies settings into iniContent
    # at normal priority, which drops the mkForce and conflicts with delta.
    iniContent.pager = lib.genAttrs [ "diff" "log" "show" ] (_: lib.mkForce "hunk pager");

    #########################################################################
    # Global ignores.
    #
    # The OS-junk half is read from .gitignore-global rather than restated
    # here, because that file is already `core.excludesfile` on the Linux, WSL
    # and Windows machines. Keep it that way: two hand-maintained lists give
    # each machine whichever entries were added on its side, and nothing reports
    # the difference.
    #
    # home-manager joins these with newlines into ~/.config/git/ignore, and git
    # reads that as an ignore file, so the comments and blank lines in the
    # imported text are fine as-is.
    #########################################################################
    ignores = lib.splitString "\n" (builtins.readFile ../../../.gitignore-global) ++ [
      # Editor and tooling noise, on top of the OS junk imported above.
      ".idea/"
      "*.swp"
      "*.swo"
      ".vim/backup/"
      ".vim/swap/"
      ".vim/undo/"
      "node_modules/"
      "__pycache__/"
      "*.pyc"
      ".pytest_cache/"
      ".direnv/"
      ".envrc"
      "*.tmp"
      "*.temp"
      ".cache/"
      # Never commit these by accident, wherever they turn up.
      ".env"
      ".env.local"
      "*.pem"
      "*.key"
    ];

    #########################################################################
    # Only what depends on the platform or on a package from home-manager. The
    # rest is in git/config, which a machine without Nix reads too.
    #
    # Do NOT set signing.format = "openpgp" here. It is git's default, but with
    # it home-manager emits [gpg "openpgp"] program = <package>/bin/gpg, which
    # overrides gpg.program below with the dummy package from gnupg.nix.
    #########################################################################
    settings = {
      diff.tool = "hunk";
      difftool = {
        prompt = false;
        hunk.cmd = ''hunk difftool "$LOCAL" "$REMOTE" "$MERGED"'';
      };

      # The Synology has no secret service, so no keyring helper exists to point
      # at there. `cache` keeps the token in a daemon's memory for an hour
      # instead of writing it to disk, which is what `store` would do. wsl.nix
      # sets its own helper.
      credential.helper = lib.mkDefault (
        if pkgs.stdenv.hostPlatform.isDarwin then "osxkeychain" else "cache --timeout 3600"
      );
      gpg.program = if pkgs.stdenv.hostPlatform.isDarwin then "/opt/homebrew/bin/gpg" else "gpg";
    };

    # The live file rather than `builtins.readFile` into `settings`: an edit to
    # git/config or git/aliases takes effect at the next `git` call, with no
    # `just switch`. home-manager writes includes last, so git/config wins over
    # `settings`.
    includes = [ { path = "${dotfiles}/git/config"; } ];
  };
}
