{ ... }:
{
  services.flatpak = {
    enable = true;
    packages = [ 
      "app.zen_browser.zen" 
      "org.telegram.desktop"
      "com.spotify.Client"
      "dev.zed.Zed"
    ];

    update.auto = {
      enable = true;
      onCalendar = "weekly";
    };

  };
}
