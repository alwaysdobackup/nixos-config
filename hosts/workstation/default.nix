{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ./openvpn-work.nix

    ../../modules/core.nix
    ../../modules/networking.nix
    ../../modules/nvidia.nix
    ../../modules/audio.nix
    ../../modules/bluetooth.nix
    ../../modules/desktop.nix
    ../../modules/packages.nix
    ../../modules/flatpak.nix
    ../../modules/users.nix
    ../../modules/yubikey.nix
    ../../modules/secrets.nix
  ];

  networking.hostName = "workstation";
  system.stateVersion = "26.11"; # never change
}
