{ ... }:
{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;

    # A Nix dev shell sets about 60 variables, and direnv would list them all at
    # every `cd`. Errors and the "loading" lines still show.
    config.global.hide_env_diff = true;
  };
}
