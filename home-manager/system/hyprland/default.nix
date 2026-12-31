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

  wayland.windowManager.mango = {
    enable = true;
    settings = {
      # Monitor
      monitor_rule = "name:^Virtual-1$,width:1920,height:1200,refresh:120,x:0,y:0,primary:1";
      # Keybinds
      bind = [
        "SUPER,Q,killclient"
        "Alt,space,spawn,rofi -show drun"
        "Alt,A,spawn,zeditor"
        "Alt,W,spawn,helium"
        "Alt,E,spawn,nemo"
        "Alt,T,spawn,kitty -e"
        "SUPER+shift_l,3,spawn_shell,grim $HOME/Pictures/Screenshots/$(date +%Y%m%d%H%M%S).png"
        "SUPER+shift_l,4,spawn_shell,g=$(slurp -d) && [ -n \"$g\" ] && grim -g \"$g\" $HOME/Pictures/Screenshots/$(date +%Y%m%d%H%M%S).png"
      ];
      # Window effects
      blur = 1;
      blur_optimized = 1;
      blur_params = {
        radius = 5;
        num_passes = 2;
      };
      border_radius = 6;
      focused_opacity = 1.0;
      # Animations - use underscores for multi-part keys
      animations = 1;
      animation_type_open = "slide";
      animation_type_close = "slide";
      animation_duration_open = 400;
      animation_duration_close = 800;
      # Or use nested attrs (will be flattened with underscores)
      animation_curve = {
        open = "0.46,1.0,0.29,1";
        close = "0.08,0.92,0,1";
      };
      # Use lists for duplicate keys like bind and tag_rule
      tag_rule = [
        "id:1,layout_name:tile"
        "id:2,layout_name:scroller"
      ];
      # Keymodes (submaps) for modal keybindings
      key_mode = {
        resize = {
          bind = [
            "NONE,Escape,setkeymode,default"
          ];
        };
      };
    };
    autostart_sh = ''
      mangobar &

    '';
  };

  services.mangobar = {
    enable = true;
    systemdTarget = "mango.target";
    settings = {
      modules-left = [
        "workspaces"
        "layout"
        "window"
      ];
      modules-right = [
        "cpu"
        "memory"
        "clock#time"
      ];
    };
  };

  home.packages = with pkgs; [
    #hyprshot
    nwg-look
    qt6Packages.qt6ct
    # hyprpicker
    xfce4-appfinder
    mpv
    mpvpaper
    fzf
    grim
    slurp
    wayfreeze
    wl-clipboard
    satty
    # gpu-screen-recorder
    # slurp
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

  programs.kitty = {
    enable = true;
    settings = {
      # font-family = builtins.head config.consts.fontMonospaceCandidates;
      font_size = 16;
      confirm_os_window_close = 0;
      window_padding_width = 12;
    };
  };
}
