{ pkgs, ... }:
{
  # System-wide packages: what replaces or extends macOS itself, for every user
  # and for root. CLI tools go in ../home instead: common.nix when another
  # machine needs them, darwin-packages.nix when only this Mac does.
  environment.systemPackages = with pkgs; [
    # -------------------------------------------------------------------------
    # GNU userland
    # These install under the plain names and so shadow the BSD ones on $PATH;
    # /usr/bin/find and friends stay reachable by full path. No g-prefixed
    # aliases -- that is the separate coreutils-prefixed package -- so scripts
    # feature-detect instead, as .zsh/functions/rm_regex does.
    # -------------------------------------------------------------------------
    bash # macOS ships 3.2.57 from 2007; this puts 5.x first on $PATH
    coreutils # ls, cp, date, stat...
    findutils # find, xargs
    gawk # awk
    gnugrep # grep
    gnused # sed
    gnutar # tar

    # -------------------------------------------------------------------------
    # macOS applications & integration
    # -------------------------------------------------------------------------
    mas # Mac App Store CLI
    loopwm # window snapping (Loop)
    # raycast # via Homebrew cask: this binary traps at launch
    # shottr # macshot, a Homebrew cask, takes the screenshots
    swiftdefaultapps # backs the default-apps activation script
    iina # video player
    # notion-app # notes and docs
    slack # chat
  ];
}
