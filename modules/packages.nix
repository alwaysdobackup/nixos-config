{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    neovim tmux git curl wget unzip zip
    ripgrep fd jq bc tree file
    pciutils usbutils lsof
  ];
}
