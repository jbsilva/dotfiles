{ ... }:
{
  system.activationScripts.extraActivation.text = ''
    echo "Setting up OpenJDK symlink..."

    # Create the required symlink for system Java detection
    if [ -d "/opt/homebrew/opt/openjdk/libexec/openjdk.jdk" ]; then
      # Ensure the target directory exists
      mkdir -p /Library/Java/JavaVirtualMachines
      # Create the symlink (force overwrite if it exists)
      ln -sfn /opt/homebrew/opt/openjdk/libexec/openjdk.jdk /Library/Java/JavaVirtualMachines/openjdk.jdk
      echo "OpenJDK symlink created successfully"
    else
      echo "OpenJDK not found at expected location - ensure 'brew install openjdk' has completed"
    fi
  '';
}
