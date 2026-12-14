{ pkgs, ... }:
{
  services.pcscd.enable = true;                          # smart card daemon
  services.udev.packages = [ pkgs.yubikey-personalization ];

  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-curses;              # works in a terminal under Sway
  };

  environment.systemPackages = with pkgs; [
    yubikey-manager
    age-plugin-yubikey
  ];
}
