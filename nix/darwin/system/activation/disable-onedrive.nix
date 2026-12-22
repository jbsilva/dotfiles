{ ... }:
{
  system.activationScripts.extraActivation.text = ''
    echo "Disabling system-level Microsoft OneDrive daemons..."
    ONEDRIVE_LAUNCHER_DIR="/Applications/OneDrive.app/Contents/Library/LoginItems"
    ONEDRIVE_LAUNCHER_APP="$ONEDRIVE_LAUNCHER_DIR/OneDriveLauncher.app"

    if [ -d "$ONEDRIVE_LAUNCHER_APP" ]; then
      echo "OneDriveLauncher.app still present after disabler attempt; applying fallback rename."
      if [ ! -d "$ONEDRIVE_LAUNCHER_APP.disabled" ]; then
        mv "$ONEDRIVE_LAUNCHER_APP" "$ONEDRIVE_LAUNCHER_APP.disabled" 2>/dev/null || echo "Warning: failed to rename OneDrive launcher (permissions?)"
      else
        echo "Fallback rename already in place."
      fi
    else
      echo "OneDrive launcher not present (already disabled or app missing)."
    fi

    # Optional re-enable path: create a marker file to restore on next activation.
    if [ -f "$ONEDRIVE_LAUNCHER_DIR/RESTORE_ONEDRIVE_LAUNCHER" ]; then
      if [ -d "$ONEDRIVE_LAUNCHER_APP.disabled" ] && [ ! -d "$ONEDRIVE_LAUNCHER_APP" ]; then
        echo "Restore marker detected; re-enabling OneDrive launcher.";
        mv "$ONEDRIVE_LAUNCHER_APP.disabled" "$ONEDRIVE_LAUNCHER_APP" 2>/dev/null || echo "Warning: failed to restore OneDrive launcher";
        rm -f "$ONEDRIVE_LAUNCHER_DIR/RESTORE_ONEDRIVE_LAUNCHER" || true
      fi
    fi

    echo "Microsoft OneDrive launcher helper processed (vendor disabler + fallback)."
  '';
}
