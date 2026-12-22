{ ... }:
{
  security.pam.services.sudo_local.touchIdAuth = true;
  # pam_tid fails without the Touch ID sensor, so in clamshell mode this asks the Apple Watch.
  security.pam.services.sudo_local.watchIdAuth = true;
}
