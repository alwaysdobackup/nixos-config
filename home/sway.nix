{ pkgs, lib, ... }:
let
  c = import ./theme.nix;

  mod = "Mod4";
  term = "alacritty";
  menu = "rofi -show drun";
  step = "40px";

  # replacement for ~/.config/sway/screenshot.sh
  screenshot = pkgs.writeShellApplication {
    name = "screenshot";
    runtimeInputs = with pkgs; [ grim slurp wl-clipboard jq sway coreutils ];
    text = ''
      dir="$HOME/Pictures/Screenshots"
      mkdir -p "$dir"
      file="$dir/$(date +%F_%H-%M-%S).png"
      case "$1" in
        screen) grim "$file" ;;
        window) grim -g "$(swaymsg -t get_tree | jq -j '.. | select(.type?) | select(.focused).rect | "\(.x),\(.y) \(.width)x\(.height)"')" "$file" ;;
        region) grim -g "$(slurp)" "$file" ;;
        *) echo "usage: screenshot screen|window|region" >&2; exit 1 ;;
      esac
      wl-copy < "$file"
    '';
  };

  screenshotMode = "Screenshot: [s]creen [w]window [r]egion";

  # hjkl: focus and move
  dirs = { h = "left"; j = "down"; k = "up"; l = "right"; };
  dirBinds = lib.foldl' lib.recursiveUpdate { } (lib.mapAttrsToList (key: dir: {
    "${mod}+${key}" = "focus ${dir}";
    "${mod}+Shift+${key}" = "move ${dir}";
  }) dirs);

  # workspaces 1-5
  wsBinds = lib.listToAttrs (lib.concatMap (n:
    let s = toString n; in [
      { name = "${mod}+${s}"; value = "workspace number ${s}"; }
      { name = "${mod}+Shift+${s}"; value = "move container to workspace number ${s}"; }
    ]) (lib.range 1 5));
in
{
  home.packages = [ screenshot ];

  wayland.windowManager.sway = {
    enable = true;
    package = null;  # installed by programs.sway in configuration.nix

    config = {
      modifier = mod;
      terminal = term;
      menu = menu;
      bars = [ ];  # waybar is started by systemd (see waybar config)

      input."*" = {
        xkb_layout = "us,ua";
        xkb_options = "grp:win_space_toggle";
      };

      # no titlebars
      window = { titlebar = false; border = 2; };
      floating = { titlebar = false; border = 2; };

      colors = {
        focused         = { border = c.blue;  background = c.blue;  text = c.bg; indicator = c.purple; childBorder = c.blue; };
        focusedInactive = { border = c.bgHl;  background = c.bgHl;  text = c.fg; indicator = c.bgHl;   childBorder = c.bgHl; };
        unfocused       = { border = c.bgHl;  background = c.bgHl;  text = c.comment; indicator = c.bgHl; childBorder = c.bgHl; };
        urgent          = { border = c.red;   background = c.red;   text = c.bg; indicator = c.red;    childBorder = c.red; };
        placeholder     = { border = c.bg;    background = c.bg;    text = c.fg; indicator = c.bg;     childBorder = c.bg; };
        background      = c.bg;
      };

      # replaces the defaults entirely (no mkOptionDefault),
      # so Mod+Space is free for the layout toggle
      keybindings = {
        "${mod}+Return" = "exec ${term}";

        "${mod}+d" = "exec ${menu}";
	"${mod}+Shift+d" = "exec rofi -show run";
	"${mod}+Tab"     = "exec rofi -show window";

        "${mod}+Shift+q" = "kill";
        "${mod}+Shift+c" = "reload";
        "${mod}+Shift+e" = "exec swaynag -t warning -m 'Exit Sway?' -B 'Yes' 'swaymsg exit'";
        "${mod}+f" = "fullscreen toggle";
        "${mod}+Shift+space" = "floating toggle";
        "${mod}+Escape" = "exec loginctl lock-session";

        # resize
        "${mod}+Ctrl+h" = "resize shrink width ${step}";
        "${mod}+Ctrl+j" = "resize grow height ${step}";
        "${mod}+Ctrl+k" = "resize shrink height ${step}";
        "${mod}+Ctrl+l" = "resize grow width ${step}";

        # screenshots
        "${mod}+s" = ''mode "${screenshotMode}"'';
        "Print" = "exec screenshot region";

        # TUIs and clipboard
        "${mod}+b" = "exec ${term} --class bluetui -e bluetui";
        "${mod}+a" = "exec ${term} --class pulsemixer -e pulsemixer";
        "${mod}+v" = "exec cliphist list | rofi -dmenu -theme-str 'listview { require-input: false; }' | cliphist decode | wl-copy";

        # media keys (work on the lock screen)
        "--locked XF86AudioRaiseVolume" = "exec wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+";
        "--locked XF86AudioLowerVolume" = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        "--locked XF86AudioMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        "--locked XF86AudioMicMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
        "--locked XF86AudioPlay" = "exec playerctl play-pause";
        "--locked XF86AudioNext" = "exec playerctl next";
        "--locked XF86AudioPrev" = "exec playerctl previous";
      } // dirBinds // wsBinds;

      modes.${screenshotMode} = {
        s = ''mode "default", exec screenshot screen'';
        w = ''mode "default", exec screenshot window'';
        r = ''mode "default", exec screenshot region'';
        Return = ''mode "default"'';
        Escape = ''mode "default"'';
        "${mod}+x" = ''mode "default"'';
      };

      window.commands = [
        { criteria.app_id = "bluetui";    command = "floating enable, resize set 900 600, move position center"; }
        { criteria.app_id = "pulsemixer"; command = "floating enable, resize set 900 600, move position center"; }
      ];

      startup = [
        { command = "wl-paste --type text --watch cliphist store"; }
        { command = "wl-paste --type image --watch cliphist store"; }
        { command = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1"; }
      ];
    };
  };
}
