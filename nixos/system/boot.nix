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
        style.interface.resolution = "1920x1080";
      };
    };

    plymouth = {
      enable = true;
      extraConfig = ''
        [Daemon]
        DeviceScale=2
      '';
    };

    initrd.kernelModules = [ ];

    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "rd.udev.log_level=3"
      "video=DP-2:1920x1080@60"
      "plymouth.use-simpledrm"
    ];
    loader.timeout = 10;
  };
}
