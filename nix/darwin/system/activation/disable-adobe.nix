{ ... }:
{
  system.activationScripts.extraActivation.text = ''
    echo "Disabling system-level Adobe Creative Cloud agents/daemons..."
    ADOBE_SYSTEM_LABELS="com.adobe.GC.AGM com.adobe.GC.Invoker-1.0 com.adobe.AdobeCreativeCloud com.adobe.acc.installer.v2 com.adobe.acc.installer.helper com.adobe.AdobeIPCBroker com.adobe.CCXProcess com.adobe.AdobeCRDaemon com.adobe.AdobeResourceSynchronizer com.adobe.ARMDC.Communicator com.adobe.ARMDC.SMJobBlessHelper"
    for label in $ADOBE_SYSTEM_LABELS; do
      launchctl bootout "system/$label" 2>/dev/null || true
      launchctl disable "system/$label" 2>/dev/null || true

      # Remove plist if present (non-declarative vendor installed)
      rm -f "/Library/LaunchAgents/$label.plist" 2>/dev/null || true
      rm -f "/Library/LaunchDaemons/$label.plist" 2>/dev/null || true
    done

    # Remove blessed helper tool if present
    rm -f /Library/PrivilegedHelperTools/com.adobe.ARMDC.SMJobBlessHelper 2>/dev/null || true

    # Anything Adobe installs that is NOT in the list above is left alone. A
    # `find ... -name 'com.adobe.*.plist' -exec rm -f` here would also take out
    # the Acrobat updater and any future component, as root, on every switch --
    # unbounded deletion to disable a known set of agents. Add the label above
    # instead when a new one turns up; `launchctl list | grep adobe` names it.

    echo "Adobe Creative Cloud system components processed."
  '';
}
