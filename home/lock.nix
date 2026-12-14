{ pkgs, lib, ... }:
let
  c = import ./theme.nix;
  hex = lib.removePrefix "#";            # swaylock wants RRGGBB without "#"

  swaylock = "${pkgs.swaylock-effects}/bin/swaylock";

  # One entry point for every trigger. It doesn't start a second swaylock
  # when one is already running (timeout + loginctl lock-session together).
  lock = pkgs.writeShellScript "lock-screen" ''
    ${pkgs.procps}/bin/pgrep -x swaylock >/dev/null || exec ${swaylock}
  '';

  display = state: "${pkgs.sway}/bin/swaymsg 'output * power ${state}'";
in
{
  programs.swaylock = {
    enable = true;
    package = pkgs.swaylock-effects;

    settings = {
      daemonize = true;                  # fork after the lock is established
      ignore-empty-password = true;
      show-failed-attempts = true;
      show-keyboard-layout = true;       # useful with your us,ua layouts
      indicator-caps-lock = true;

      # effects (swaylock-effects only)
      screenshots = true;
      effect-scale = 0.5;                # blur a half-size copy, much faster on big screens
      effect-blur = "7x5";
      effect-vignette = "0.5:0.5";
      fade-in = 0.2;

      clock = true;
      timestr = "%H:%M";
      datestr = "%a, %d %b";

      font = "JetBrainsMono Nerd Font";
      font-size = 24;
      indicator = true;
      indicator-radius = 110;
      indicator-thickness = 8;

      # Tokyo Night
      color = hex c.bg;
      text-color = hex c.fg;
      inside-color = "${hex c.bg}cc";
      ring-color = hex c.bgHl;
      line-color = "00000000";
      separator-color = "00000000";
      key-hl-color = hex c.blue;
      bs-hl-color = hex c.red;

      inside-ver-color = "${hex c.bg}cc";
      ring-ver-color = hex c.purple;
      text-ver-color = hex c.fg;

      inside-wrong-color = "${hex c.bg}cc";
      ring-wrong-color = hex c.red;
      text-wrong-color = hex c.red;

      inside-clear-color = "${hex c.bg}cc";
      ring-clear-color = hex c.yellow;
      text-clear-color = hex c.yellow;
    };
  };

  services.swayidle = {
    enable = true;

    events = {
      before-sleep = "${lock}";
      lock         = "${lock}";            # sent by `loginctl lock-session`
      after-resume = display "on";
    };
    timeouts = [
      { timeout = 300;  command = "${lock}"; }
      {
        timeout = 600;
        command = display "off";
        resumeCommand = display "on";
      }
      { timeout = 1800; command = "${pkgs.systemd}/bin/systemctl suspend"; }
    ];
  };
}
