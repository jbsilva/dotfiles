{ ... }:
{
  # Apps installed from the App Store. Most have no cask and nothing in
  # nixpkgs, so the App Store is the only way to install them.
  #
  # `mas` does the installing and comes from packages.nix. It only handles apps
  # this Apple ID already owns, so the very first install of each one has to go
  # through the App Store app.
  #
  # nix-darwin has no top-level option for this, so it sits under `homebrew`,
  # which writes the `mas` lines into the generated Brewfile.
  homebrew.masApps = {
    # Amphetamine = 937984704; # keep the Mac awake, on rules and triggers
    # Bitwarden = 1352778147; # password manager, desktop app plus the Safari extension
    "Blackmagic Disk Speed Test" = 425264550; # read and write speed of a disk
    "Karakeep App" = 6479258022; # client for the Karakeep bookmark server; the App Store lists no separate Safari extension
    "Proton Pass for Safari" = 6502835663; # Safari extension; the desktop app is a cask
    "ShutterCount Pro" = 1441290690; # read the shutter count off a Canon body
    SSHMount = 6802602881; # SFTP servers as Finder volumes, through File Provider
    Vimlike = 1584519802; # Safari extension, Vim keys for scrolling and following links
    wBlock = 6746388723; # Safari ad blocker on content blocking rules
    WireGuard = 1451685025; # the official client; wireguard-tools is the CLI
  };
}
