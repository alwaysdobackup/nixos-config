{ pkgs, ... }:
let
  c = import ./theme.nix;
in
{
  imports = [
    ./alacritty.nix
    ./bash.nix
    ./neovim.nix
    ./lock.nix
    ./rofi.nix
    ./ssh.nix
    ./sway.nix
    ./wallpaper.nix
    ./waybar.nix
    ./xdg.nix
  ];

  home.username = "qwerty";
  home.homeDirectory = "/home/qwerty";
  home.stateVersion = "26.11"; # never change

  home.packages = with pkgs; [
    bluetui
    nerd-fonts.jetbrains-mono
    pulsemixer
    playerctl
    grim
    slurp
    wl-clipboard
    cliphist

    age
    sops
    ssh-to-age
    age-plugin-yubikey
    yubikey-manager
  ];

  programs.git.enable = true;
  programs.home-manager.enable = true;

  services.playerctld.enable = true;
}
