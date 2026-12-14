# Neovim: Nix provides the editor and the TOOLS it needs (LSP servers,
# formatters, compilers); the CONFIGURATION is a separate git repo that is
# cloned to ~/.config/nvim, so it is versioned, edited and shared on its own.
{ config, pkgs, lib, ... }:

let
  # ---- EDIT ME ------------------------------------------------------------
  # Your neovim config repo. Use an https:// URL for a public repo; for a
  # private one use git@github.com:... (needs ~/.ssh/github.prv, see ssh.nix).
  nvimConfigRepo = "https://github.com/alwaysdobackup/nvim-config.git";
  # ---------------------------------------------------------------------------

  nvimDir = "${config.xdg.configHome}/nvim";
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true; # $EDITOR / $VISUAL
    viAlias = true;
    vimAlias = true;

    # Load Home Manager's generated init through the wrapper instead of
    # writing ~/.config/nvim/init.lua, which belongs to your nvim-config repo.
    sideloadInitLua = true;

    # No language-provider hosts needed by the config in nvim-config.
    withNodeJs = false;
    withPython3 = false;
    withRuby = false;

    # On nvim's PATH only (not installed globally). Mason cannot run
    # downloaded binaries on NixOS, so every server/formatter comes from here.
    extraPackages = with pkgs; [
      # Build tools for plugins (treesitter parsers, telescope-fzf-native)
      gcc
      gnumake
      tree-sitter
      git
      curl
      unzip

      # Search / clipboard
      ripgrep
      fd
      wl-clipboard

      # Language servers
      lua-language-server
      terraform-ls
      basedpyright
      ruff
      rust-analyzer
      # nixd # enable together with the matching server in nvim-config

      # Formatters
      nixfmt
      stylua
      rustfmt
      clippy
      cargo
      rustc
      # terraform_fmt uses `terraform` from your normal PATH (shell/packages.nix)
    ];
  };

  # Clone the config repo on first activation. It never touches an existing
  # checkout, so your uncommitted work in ~/.config/nvim is safe.
  home.activation.cloneNvimConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "${nvimDir}/.git" ]; then
      # An empty leftover dir (e.g. from the old nixvim setup) is safe to remove.
      if [ -d "${nvimDir}" ] && [ -z "$(ls -A "${nvimDir}")" ]; then
        rmdir "${nvimDir}"
      fi

      if [ ! -e "${nvimDir}" ]; then
        GIT_SSH_COMMAND="${pkgs.openssh}/bin/ssh -o StrictHostKeyChecking=accept-new" \
          run ${pkgs.git}/bin/git clone "${nvimConfigRepo}" "${nvimDir}" \
          || echo "warning: could not clone ${nvimConfigRepo}; run it manually" >&2
      else
        echo "warning: ${nvimDir} exists and is not a git checkout; leaving it alone" >&2
      fi
    fi
  '';
}
