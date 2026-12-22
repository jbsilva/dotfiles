{ ... }:
{
  system.activationScripts.extraActivation.text = ''
    echo "Setting up MacTeX paths..."
    # Create /Library/TeX/texbin symlink so path_helper and GUI apps find TeX.
    # Points to the Distributions indirection which MacTeX updates across versions.
    if [ -d "/Library/TeX/Distributions/Programs/texbin" ]; then
      ln -sfn /Library/TeX/Distributions/Programs/texbin /Library/TeX/texbin
      echo "MacTeX texbin symlink created"
    fi
    # Ensure path_helper adds /Library/TeX/texbin to PATH
    echo "/Library/TeX/texbin" > /etc/paths.d/TeX
    echo "MacTeX /etc/paths.d/TeX created"
  '';
}
