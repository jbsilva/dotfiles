{ ... }:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;

    # Move an unmanaged file aside rather than aborting activation when one is
    # sitting where home-manager wants to write. Applications that generate a
    # default config on first run would otherwise fail the whole switch.
    backupFileExtension = "hm-bak";
    users.julio = ../home/darwin.nix;
  };
}
