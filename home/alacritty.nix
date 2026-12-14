{ ... }:
let
  c = import ./theme.nix;
in
{
  programs.alacritty = {
    enable = true;
    settings = {
      # Remote servers often lack the "alacritty" terminfo entry, which breaks
      # backspace, colors and clear over SSH. xterm-256color works everywhere.
      env.TERM = "xterm-256color";

      font = {
        size = 12;
        normal      = { family = "JetBrainsMono Nerd Font"; style = "Regular"; };
        bold        = { family = "JetBrainsMono Nerd Font"; style = "Bold"; };
        italic      = { family = "JetBrainsMono Nerd Font"; style = "Italic"; };
        bold_italic = { family = "JetBrainsMono Nerd Font"; style = "Bold Italic"; };
      };

      window = {
        padding = { x = 8; y = 8; };
        dynamic_padding = true;
        decorations = "None";
        opacity = 0.95;
        dynamic_title = true;
      };

      scrolling = {
        history = 10000;   # scrollback lines
        multiplier = 3;
      };

      cursor = {
        style = { shape = "Block"; blinking = "Never"; };
        unfocused_hollow = true;
      };

      bell.duration = 0;   # no visual bell flash (Alacritty has no audible bell)

      selection.save_to_clipboard = true;   # selecting text copies it
      mouse.hide_when_typing = true;

      # Tokyo Night
      colors = {
        primary = {
          background = c.bg;
          foreground = c.fg;
          dim_foreground = c.fgDark;
        };
        cursor = { text = c.bg; cursor = c.fg; };
        selection = { text = "CellForeground"; background = c.bgHl; };
        search = {
          matches       = { foreground = c.bg; background = c.orange; };
          focused_match = { foreground = c.bg; background = c.green; };
        };
        footer_bar = { foreground = c.fg; background = c.bgHl; };

        normal = {
          black   = c.bgDark;
          red     = c.red;
          green   = c.green;
          yellow  = c.yellow;
          blue    = c.blue;
          magenta = c.purple;
          cyan    = c.cyan;
          white   = c.fgDark;
        };
        bright = {
          black   = c.black;
          red     = c.red;
          green   = c.green;
          yellow  = c.yellow;
          blue    = c.blue;
          magenta = c.purple;
          cyan    = c.cyan;
          white   = c.fg;
        };
      };
    };
  };
}
