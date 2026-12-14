{ ... }:
{
  users.users.qwerty = {
    isNormalUser = true;
    extraGroups = [ "wheel" "video" ];
  };
}
