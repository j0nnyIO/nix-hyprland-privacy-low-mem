{
  lib,
  config,
  pkgs,
  ...
}:
{
  boot = {
    loader = {
      efi.canTouchEfiVariables = true;
      systemd-boot.enable = false;
      limine = {
        enable = true;
        efiSupport = true;
        style.interface.resolution = "1920x1200";
      };
    };

    plymouth = {
      enable = true;
    };

    initrd.kernelModules = [ ];

    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "rd.udev.log_level=3"
    ];
    loader.timeout = 10;
  };
}
