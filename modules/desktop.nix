{ pkgs, ... }:
{
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraOptions = [ "--unsupported-gpu" ];
  };

  security.polkit.enable = true;
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-wlr ];
}
