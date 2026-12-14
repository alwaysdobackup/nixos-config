{ pkgs, ... }:
let
  c = import ./theme.nix;

  # must match services.openvpn.servers.<name> in the OpenVPN step
  vpnUnit = "openvpn-work.service";

  # Prints JSON for Waybar, or toggles the VPN service when called with "toggle".
  vpn = pkgs.writeShellApplication {
    name = "waybar-vpn";
    runtimeInputs = with pkgs; [ systemd iproute2 gawk jq coreutils procps ];
    text = ''
      unit="${vpnUnit}"
      load=$(systemctl show -p LoadState --value "$unit" 2>/dev/null || echo not-found)

      emit() {
        # shellcheck disable=SC2016
        jq -nc --arg t "$1" --arg c "$2" --arg tt "$3" '{text: $t, class: $c, tooltip: $tt}'
      }

      if [ "''${1:-status}" = "toggle" ]; then
        [ "$load" = "loaded" ] || exit 0
        case "$(systemctl is-active "$unit" || true)" in
          active|activating) systemctl --no-block stop "$unit" ;;
          *)                 systemctl --no-block start "$unit" ;;
        esac
        sleep 1
        pkill -RTMIN+8 waybar || true
        exit 0
      fi

      if [ "$load" != "loaded" ]; then
        emit "󰖂 n/a" unconfigured "$(printf 'VPN is not configured\n%s not found' "$unit")"
        exit 0
      fi

      case "$(systemctl is-active "$unit" || true)" in
        active)
          addr=$(ip -4 -o addr show | awk '$2 ~ /^tun/ {split($4, a, "/"); print a[1]; exit}')
          emit "󰖂 ''${addr:-up}" connected \
            "$(printf 'OpenVPN: connected\nAddress: %s\nClick to disconnect' "''${addr:-unknown}")"
          ;;
        activating)
          emit "󰖂 …" connecting "OpenVPN: connecting"
          ;;
        failed)
          emit "󰖂 failed" failed "$(printf 'OpenVPN failed\njournalctl -u %s\nClick to retry' "$unit")"
          ;;
        *)
          emit "󰖂 off" disconnected "$(printf 'OpenVPN: disconnected\nClick to connect')"
          ;;
      esac
    '';
  };

  alacritty = "${pkgs.alacritty}/bin/alacritty";
in
{
  home.packages = [ vpn ];

  programs.waybar = {
    enable = true;
    systemd.enable = true;

    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 34;
      margin = "6px 8px 0px 8px";
      spacing = 0;

      modules-left = [ "sway/workspaces" "sway/mode" ];
      modules-center = [ "clock" ];
      modules-right = [
        "custom/vpn" "network" "cpu" "memory" "disk" "temperature"
        "pulseaudio" "bluetooth" "sway/language" "idle_inhibitor" "tray"
      ];

      "sway/workspaces" = {
        disable-scroll = true;
        format = "{name}";
      };

      "sway/mode".format = "󰘳 {}";

      clock = {
        timezones = [ "Europe/Kyiv" "UTC" ];
        format = "󰥔 {:%a %d %b  %H:%M}";
        tooltip-format = "<tt><small>{calendar}</small></tt>\n{tz_list}";
      };

      "custom/vpn" = {
        exec = "${vpn}/bin/waybar-vpn status";
        return-type = "json";
        interval = 5;
        signal = 8;
        on-click = "${vpn}/bin/waybar-vpn toggle";
      };

      network = {
        interface = "en*";
        interval = 2;
        format-ethernet = "󰈀 󰇚 {bandwidthDownBytes} 󰕒 {bandwidthUpBytes}";
        format-disconnected = "󰈂 offline";
        tooltip-format = "{ifname}: {ipaddr}/{cidr}\ngateway {gwaddr}";
      };

      cpu = {
        interval = 2;
        format = " {usage}%";
        tooltip-format = "load average: {load}";
        states = { warning = 70; critical = 90; };
      };

      memory = {
        interval = 5;
        format = "󰍛 {percentage}%";
        tooltip-format = "RAM {used:0.1f}G / {total:0.1f}G\nSwap {swapUsed:0.1f}G / {swapTotal:0.1f}G";
        states = { warning = 75; critical = 90; };
      };

      disk = {
        interval = 30;
        path = "/";
        format = "󰋊 {percentage_used}%";
        tooltip-format = "{used} used of {total} on {path}";
        states = { warning = 80; critical = 90; };
      };

      temperature = {
        hwmon-path-abs = "/sys/devices/platform/coretemp.0/hwmon";
        input-filename = "temp1_input";
        critical-threshold = 80;
        format = "󰔏 {temperatureC}°C";
        format-critical = "󰔏 {temperatureC}°C";
      };

      pulseaudio = {
        format = "{icon} {volume}%";
        format-muted = "󰖁 muted";
        format-icons.default = [ "󰕿" "󰖀" "󰕾" ];
        scroll-step = 5;
        on-click = "${alacritty} --class pulsemixer -e ${pkgs.pulsemixer}/bin/pulsemixer";
        on-click-right = "${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      };

      bluetooth = {
        format = "󰂯";
        format-disabled = "󰂲";
        format-connected = "󰂯 {device_alias}";
        format-connected-battery = "󰂯 {device_alias} {device_battery_percentage}%";
        tooltip-format = "{controller_alias}\n{num_connections} connected";
        on-click = "${alacritty} --class bluetui -e ${pkgs.bluetui}/bin/bluetui";
      };

      "sway/language".format = "󰌌 {short}";

      idle_inhibitor = {
        format = "{icon}";
        format-icons = { activated = "󰅶"; deactivated = "󰾪"; };
        tooltip-format-activated = "Idle inhibitor: on";
        tooltip-format-deactivated = "Idle inhibitor: off";
      };

      tray = {
        icon-size = 16;
        spacing = 8;
      };
    };

    style = ''
      @define-color bg      ${c.bg};
      @define-color bg_alt  ${c.bgHl};
      @define-color fg      ${c.fg};
      @define-color dim     ${c.comment};
      @define-color blue    ${c.blue};
      @define-color cyan    ${c.cyan};
      @define-color purple  ${c.purple};
      @define-color green   ${c.green};
      @define-color yellow  ${c.yellow};
      @define-color orange  ${c.orange};
      @define-color red     ${c.red};

      * {
        font-family: "JetBrainsMono Nerd Font";
        font-size: 13px;
        border: none;
        border-radius: 0;
        min-height: 0;
      }

      window#waybar {
        background: transparent;
        color: @fg;
      }

      #workspaces, #mode, #clock, #custom-vpn, #network, #cpu, #memory, #disk,
      #temperature, #pulseaudio, #bluetooth, #language, #idle_inhibitor, #tray {
        background: alpha(@bg, 0.92);
        padding: 0 12px;
        margin: 0 3px;
        border-radius: 10px;
      }

      #workspaces { padding: 0 4px; }
      #workspaces button {
        padding: 0 9px;
        margin: 4px 2px;
        color: @dim;
        background: transparent;
        border-radius: 8px;
      }
      #workspaces button:hover { background: @bg_alt; color: @fg; }
      #workspaces button.focused { background: @blue; color: @bg; }
      #workspaces button.urgent { background: @red; color: @bg; }

      #mode { color: @bg; background: @orange; }
      #clock { color: @fg; }

      #custom-vpn.connected    { color: @green; }
      #custom-vpn.connecting   { color: @yellow; }
      #custom-vpn.disconnected { color: @dim; }
      #custom-vpn.failed       { color: @red; }
      #custom-vpn.unconfigured { color: @dim; font-style: italic; }

      #network { color: @green; }
      #network.disconnected { color: @red; }

      #cpu { color: @blue; }
      #memory { color: @purple; }
      #disk { color: @cyan; }
      #temperature { color: @yellow; }
      #pulseaudio { color: @blue; }
      #pulseaudio.muted { color: @dim; }
      #bluetooth { color: @cyan; }
      #bluetooth.disabled { color: @dim; }
      #language { color: @orange; }
      #idle_inhibitor { color: @dim; }
      #idle_inhibitor.activated { color: @yellow; }

      #cpu.warning, #memory.warning, #disk.warning { color: @orange; }
      #cpu.critical, #memory.critical, #disk.critical, #temperature.critical { color: @red; }

      #tray > .passive { -gtk-icon-effect: dim; }
      #tray > .needs-attention { background: @red; }

      tooltip {
        background: @bg;
        border: 1px solid @blue;
        border-radius: 8px;
      }
      tooltip label { color: @fg; }
    '';
  };
}
