{ ... }:
{
  # `launchctl bootout` stops what launchd started. An app opened by hand keeps
  # running, so a switch never closes open work.
  home.activation.disableAdobeCreativeCloud = ''
    echo "Disabling Adobe Creative Cloud (user session scope)..."
    ADOBE_USER_LABELS="com.adobe.AdobeCreativeCloud com.adobe.CCXProcess com.adobe.AdobeIPCBroker"
    for label in $ADOBE_USER_LABELS; do
      launchctl disable "gui/$UID/$label" 2>/dev/null || true
      launchctl bootout "gui/$UID/$label" 2>/dev/null || true
    done

    echo "(User Adobe labels processed; system-level handled in root activation script)"
  '';
}
