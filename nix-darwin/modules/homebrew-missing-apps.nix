{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.homebrew;
  # `brew info` reports bare tokens, so a fully qualified name is cut down to
  # its last part.
  managedCasks = map (cask: lib.last (lib.splitString "/" cask.name)) cfg.casks;
in
{
  # `brew bundle` treats a cask as installed while its receipt is in the
  # Caskroom, without looking for the app itself. An app that leaves
  # /Applications by any other route (a failed self-update, a drag to the
  # Trash) stays "Using" on every switch and is never reinstalled.
  #
  # This runs just before `brew bundle`. For each cask in the list, it removes
  # the receipt of every one whose app is missing, so bundle sees the cask as
  # absent and installs it fresh. `brew reinstall` does not work here: its
  # uninstall step runs `sudo rm` on the missing app, and activation has no
  # terminal for that prompt.
  #
  # Only `app` artifacts are checked. A cask that installs nothing but a pkg or
  # a binary keeps the old behavior.
  system.activationScripts.homebrew.text = lib.mkIf cfg.enable (
    lib.mkBefore ''
      if [ -f "${cfg.prefix}/bin/brew" ]; then
        echo >&2 "Homebrew casks with a missing app..."
        if caskInfo=$(sudo --user=${lib.escapeShellArg cfg.user} --set-home \
            env HOMEBREW_NO_AUTO_UPDATE=1 \
            "${cfg.prefix}/bin/brew" info --json=v2 --installed --cask); then
          ${lib.getExe pkgs.jq} -r --argjson managed ${lib.escapeShellArg (builtins.toJSON managedCasks)} '
            .casks[]
            | select(.token as $t | $managed | index($t))
            | .token as $t
            | .artifacts[]
            | select(has("app") and has("target"))
            | "\($t)\t\(.target)"
          ' <<<"$caskInfo" | while IFS=$'\t' read -r token app; do
            if [ ! -e "$app" ]; then
              echo >&2 "$token: $app is missing, so brew bundle reinstalls it"
              rm -rf "${cfg.prefix}/Caskroom/$token"
            fi
          done
        else
          echo >&2 "warning: brew info failed, so missing cask apps go unchecked"
        fi
      fi
    ''
  );
}
