{
  config,
  pkgs,
  lib,
  inputs,
  outputs,
  ...
}:
{

  imports = [
    ./hardware-configuration.nix
    ../../nixos/configuration.nix
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {
      inherit inputs outputs;
      selfSource = inputs.self.outPath;
    };
    users = {
      pc = import ../../home-manager/home.nix;
    };
  };

  networking.hostName = config.consts.hostname;

  users = {
    mutableUsers = true;
    users = {
      pc = {
        isNormalUser = true;
        description = config.consts.userDescription;
        extraGroups = [
          "networkmanager"
          "wheel"
          "audio"
          "input"
          "gamemode"
        ];
      };
    };
  };

  services.getty.autologinUser = config.consts.username;

  programs.gamemode.enable = true;

  environment = {
    systemPackages = [ ];
    variables = {
      CHROME_EXECUTABLE = lib.mkForce config.consts.browserExecutable;
      EDITOR = "${config.consts.defaultEditor} ${config.consts.editorFlags}";
      VISUAL = "${config.consts.defaultEditor} ${config.consts.editorFlags}";
    };
  };


  system.stateVersion = "26.05";
}
