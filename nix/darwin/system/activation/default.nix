{ ... }:
{
  ###########################################################################
  # Root-level activation, one file per job. nix-darwin joins every
  # `extraActivation.text` into one script, and none of the jobs depends on
  # another.
  #
  # The disable-*.nix files look like duplicates of the ones in
  # ../../../home/activation/, and they overlap on purpose: the
  # launchd `gui/$UID` domain, ~/Library and the login-item list are the user's
  # and belong there, while the `system` domain, /Library and /Applications
  # need root and can only be done here. Neither half covers the other.
  #
  # Everything in here runs as root on every `just switch`, so it stays
  # explicit: named labels and named paths, never a glob that deletes whatever
  # matches today.
  ###########################################################################
  imports = [
    ./openjdk.nix
    ./mactex.nix
    ./atrun.nix
    ./disable-adobe.nix
    ./disable-onedrive.nix
    ./disable-ollama.nix
  ];
}
