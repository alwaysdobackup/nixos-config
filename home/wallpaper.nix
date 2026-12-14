{ pkgs, ... }:
let
  c = import ./theme.nix;

  interval = "30min"; # how often the wallpaper rotates

  wallpaper = pkgs.writeShellApplication {
    name = "wallpaper-random";
    runtimeInputs = with pkgs; [
      sway
      findutils
      coreutils
    ];
    text = ''
      dir="''${1:-$HOME/Pictures/Wallpapers}"
      state="''${XDG_STATE_HOME:-$HOME/.local/state}/wallpaper-current"
      fallback="${c.bg}"

      mapfile -d "" files < <(find -L "$dir" -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
        -print0 2>/dev/null)

      # empty or missing folder: plain Tokyo Night background
      if [ "''${#files[@]}" -eq 0 ]; then
        swaymsg output '*' bg "$fallback" solid_color >/dev/null
        exit 0
      fi

      # avoid picking the same image twice in a row
      last=$(cat "$state" 2>/dev/null || true)
      img=""
      for _ in 1 2 3 4 5; do
        img=''${files[RANDOM % ''${#files[@]}]}
        [ "$img" != "$last" ] && break
      done

      mkdir -p "$(dirname "$state")"
      printf '%s' "$img" > "$state"
      swaymsg output '*' bg "$img" fill "$fallback" >/dev/null
    '';
  };
in
{
  home.packages = [ wallpaper ];

  wayland.windowManager.sway.config = {
    # exec_always: runs at start and on every reload (Mod+Shift+c)
    startup = [
      {
        command = "${wallpaper}/bin/wallpaper-random";
        always = true;
      }
    ];
    keybindings."Mod4+w" = "exec ${wallpaper}/bin/wallpaper-random";
  };

  systemd.user.services.wallpaper-random = {
    Unit.Description = "Set a random wallpaper";
    Service = {
      Type = "oneshot";
      ExecStart = "${wallpaper}/bin/wallpaper-random";
    };
  };

  systemd.user.timers.wallpaper-random = {
    Unit = {
      Description = "Rotate the wallpaper";
      PartOf = [ "sway-session.target" ];
    };
    Timer = {
      OnActiveSec = interval;
      OnUnitActiveSec = interval;
    };
    Install.WantedBy = [ "sway-session.target" ];
  };
}
