{
  pkgs,
  lib,
  config,
  ...
}:
{
  xdg.configFile = {
    "hypr/wallpapers" = {
      source = ./files/wallpapers;
      recursive = true;
    };
    "hypr/scripts" = {
      source = ./files/config/scripts;
      recursive = true;
      executable = true;
      force = true;
    };
  };

  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = false;
    configType = "lua";
    xdph.settings.screencopy = {
      max_fps = 60;
      allow_token_by_default = true;
    };
    settings = {
      config = {
        general = {
          gaps_in = 5;
          gaps_out = 10;
        };
        decoration = {
          active_opacity = 1;
          inactive_opacity = 0.8;
          rounding = 20;
          rounding_power = 2;
          shadow = {
            enabled = true;
            range = 4;
            render_power = 3;
            color = lib.mkForce "0xee1a1a1a";
          };
          blur = {
            enabled = true;
            xray = true;
            size = 3;
            passes = 2;
            vibrancy = 0.1696;
          };
        };
      };
    };
    extraLuaFiles = {
      autostart = {
        content = ./files/config/autostart.lua;
        autoLoad = true;
      };
      input = {
        content = ./files/config/input.lua;
        autoLoad = true;
      };
      keybinds = {
        content = ./files/config/keybinds.lua;
        autoLoad = true;
      };
      monitors = {
        content = ./files/config/monitors.lua;
        autoLoad = true;
      };
      windowrules = {
        content = ./files/config/windowrules.lua;
        autoLoad = true;
      };
      helpers = {
        content = ./files/config/helpers.lua;
        autoLoad = true;
      };
      programs = {
        content = ./files/config/programs.lua;
        autoLoad = true;
      };
      shortcuts = {
        content = ./files/config/shortcuts.lua;
        autoLoad = true;
      };
      workspaces = {
        content = ./files/config/workspaces.lua;
        autoLoad = true;
      };
      sidebar = {
        content = ./files/config/sidebar.lua;
        autoLoad = true;
      };
    };
  };

  services.hyprpolkitagent.enable = true;

  home.packages = with pkgs; [
    hyprshot
    nwg-look
    qt6Packages.qt6ct
    hyprpolkitagent
    wl-clipboard
    hyprpicker
    xfce4-appfinder
    mpv
    mpvpaper
    fzf
    gpu-screen-recorder
    slurp
  ];

  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 16;
  };

  gtk = {
    enable = true;
    iconTheme = {
      name = lib.mkForce "Adwaita Icons";
      package = lib.mkForce pkgs.adwaita-icon-theme;
    };
  };

  systemd.user.services.easyeffects-gas = {
    Unit = {
      Description = "EasyEffects GAs";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };
    Service = {
      ExecStart = "${pkgs.easyeffects}/bin/easyeffects --gapplication-service";
      Restart = "always";
      RestartSec = "15s";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  programs.ghostty = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      font-family = builtins.head config.consts.fontMonospaceCandidates;
      font-size = 13;
      confirm-close-surface = false;
    };
  };
}
