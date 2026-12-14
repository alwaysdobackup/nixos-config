{ pkgs, ... }:
{
  programs.bash = {
    enable = true;
    enableCompletion = true;

    historySize = 10000;          # lines kept in memory
    historyFileSize = 50000;      # lines kept in ~/.bash_history
    historyControl = [ "ignoreboth" "erasedups" ];   # skip dupes and commands starting with a space
    shellOptions = [ "histappend" "checkwinsize" "cmdhist" "globstar" ];

    initExtra = ''
      source ${pkgs.git}/share/git/contrib/completion/git-prompt.sh
      GIT_PS1_SHOWDIRTYSTATE=1     # * unstaged, + staged
      GIT_PS1_SHOWUPSTREAM=auto    # < behind, > ahead, = in sync

      # Uses the terminal's ANSI colors, so it follows the Tokyo Night palette.
      __devops_ps1() {
        local ec=$?
        local rs='\[\e[0m\]' gray='\[\e[90m\]' red='\[\e[31m\]' green='\[\e[32m\]'
        local yellow='\[\e[33m\]' blue='\[\e[34m\]' mag='\[\e[35m\]' cyan='\[\e[36m\]'
        local ps=""

        # exit code of the last command, only when it failed
        [ "$ec" -ne 0 ] && ps+="$red""✘ $ec$rs "

        # user@host only over SSH or as root
        if [ -n "$SSH_CONNECTION" ] || [ "$EUID" -eq 0 ]; then
          local uc=$green
          [ "$EUID" -eq 0 ] && uc=$red
          ps+="$uc\u$gray@$yellow\h$rs "
        fi

        ps+="$blue\w$rs"

        # git branch and state
        local g
        g=$(__git_ps1 "%s" 2>/dev/null)
        [ -n "$g" ] && ps+=" $mag""⎇ $g$rs"

        # kubernetes context (read from the file, no kubectl call, so it is fast)
        local kc=''${KUBECONFIG%%:*}
        kc=''${kc:-$HOME/.kube/config}
        if [ -r "$kc" ]; then
          local ctx
          ctx=$(grep -m1 '^current-context:' "$kc")
          ctx=''${ctx#current-context:}
          ctx=''${ctx# }
          [ -n "$ctx" ] && ps+=" $cyan""☸ $ctx$rs"
        fi

        [ -r .terraform/environment ] && ps+=" $yellow""tf:$(<.terraform/environment)$rs"
        [ -n "$AWS_PROFILE" ]         && ps+=" $yellow""aws:$AWS_PROFILE$rs"
        [ -n "$IN_NIX_SHELL" ]        && ps+=" $blue""❄ nix$rs"
        [ -n "$VIRTUAL_ENV" ]         && ps+=" $green""py:''${VIRTUAL_ENV##*/}$rs"

	local sym="❯"
        [ "$EUID" -eq 0 ] && sym="#"
        PS1="$ps $cyan$sym$rs "
      }

      # __devops_ps1 must run first so it sees the real exit code;
      # history -a shares history between open terminals.
      PROMPT_DIRTRIM=3
      PROMPT_COMMAND="__devops_ps1; history -a"
    '';
  };

  # no terminal bell, nicer history search
  programs.readline = {
    enable = true;
    variables = {
      bell-style = "none";
      completion-ignore-case = true;
      show-all-if-ambiguous = true;
    };
    bindings = {
      "\\e[A" = "history-search-backward";   # Up: search history by what you typed
      "\\e[B" = "history-search-forward";
    };
  };
}
