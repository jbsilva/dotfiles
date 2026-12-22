{ ... }:
{
  home.activation.disableOllama = ''
    echo "Disabling Ollama auto-start..."

    OLLAMA_LABEL="com.ollama.ollama"

    # Boot out and disable the Ollama agent. This stops what launchd started; an
    # Ollama opened by hand keeps running.
    launchctl bootout "gui/$UID/$OLLAMA_LABEL" 2>/dev/null || true
    launchctl disable "gui/$UID/$OLLAMA_LABEL" 2>/dev/null || true

    # Remove any user-level copy of the Ollama plist.
    rm -f "$HOME/Library/LaunchAgents/$OLLAMA_LABEL.plist"

    # Remove the login item.
    /usr/bin/osascript - <<'EOF' 2>/dev/null || true
    tell application "System Events"
      repeat while (exists login item "Ollama")
        delete login item "Ollama"
      end repeat
    end tell
    EOF

    echo "Ollama auto-start disabled (manual launch still works)"
  '';
}
