{ ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false; # defaults are spelled out in the "*" block below

    settings = {
      "*" = {
        addKeysToAgent = "no";
        compression = false;
        serverAliveInterval = 60;
        serverAliveCountMax = 3;
      };

      "github.com" = {
        hostname = "github.com";
        user = "git";
        identityFile = "~/.ssh/github.prv";
        identitiesOnly = true;
      };
    };
  };
}
