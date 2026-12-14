{ ... }:
{
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General = {
      Experimental = true;     # headphone battery level
      FastConnectable = true;
    };
  };
}
