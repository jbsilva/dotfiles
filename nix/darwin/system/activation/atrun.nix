{ ... }:
{
  system.activationScripts.extraActivation.text = ''
    echo "Ensuring system atrun daemon is enabled..."
    ATRUN_LABEL="com.apple.atrun"
    ATRUN_PLIST="/System/Library/LaunchDaemons/$ATRUN_LABEL.plist"
    if [ -f "$ATRUN_PLIST" ]; then
      launchctl enable "system/$ATRUN_LABEL" 2>/dev/null || true
      launchctl print "system/$ATRUN_LABEL" >/dev/null 2>&1 \
        || launchctl bootstrap system "$ATRUN_PLIST" 2>/dev/null \
        || launchctl load -w "$ATRUN_PLIST" 2>/dev/null \
        || echo "Warning: failed to load $ATRUN_LABEL"
      echo "atrun processed."
    else
      echo "Warning: $ATRUN_PLIST not found; at(1) will remain unavailable."
    fi
  '';
}
