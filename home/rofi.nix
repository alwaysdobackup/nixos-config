{ ... }:
let
  c = import ./theme.nix;
in
{
  programs.rofi = {
    enable = true;
    settings.terminal = "alacritty";
    settings.font = "JetBrainsMono Nerd Font 12";
    theme = "tokyonight";

    settings = {
      modi = "drun,run,window";
      show-icons = false;
      matching = "fuzzy";
      sorting-method = "fzf";
      drun-display-format = "{name}";

      display-drun = "Apps";
      display-run = "Run";
      display-window = "Windows";
    };
  };

  xdg.dataFile."rofi/themes/tokyonight.rasi".text = ''
    * {
      bg:     ${c.bg};
      bg-alt: ${c.bgHl};
      fg:     ${c.fg};
      dim:    ${c.comment};
      accent: ${c.blue};
      alert:  ${c.red};

      background-color: transparent;
      text-color: @fg;
    }

    window {
      location: center;
      anchor: center;
      width: 560px;
      background-color: @bg;
      border: 2px;
      border-color: @accent;
      border-radius: 12px;
    }

    mainbox {
      padding: 12px;
      spacing: 8px;
      children: [ inputbar, listview ];
    }

    inputbar {
      padding: 10px 14px;
      spacing: 10px;
      background-color: @bg-alt;
      border-radius: 8px;
      children: [ prompt, entry ];
    }

    prompt {
      text-color: @accent;
    }

    entry {
      placeholder: "Search…";
      placeholder-color: @dim;
    }

    listview {
      require-input: true;   /* hidden until you type */
      lines: 8;
      columns: 1;
      fixed-height: false;
      scrollbar: false;
      spacing: 4px;
    }

    element {
      padding: 8px 12px;
      border-radius: 8px;
    }

    element selected.normal {
      background-color: @bg-alt;
      text-color: @accent;
    }

    element normal.urgent {
      text-color: @alert;
    }

    element-text {
      background-color: transparent;
      text-color: inherit;
      highlight: bold ${c.cyan};
    }
  '';
}
