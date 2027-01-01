{
  pkgs,
  lib,
  config,
  ...
}:
{

  imports = [
    ./files/config/bar.nix
    ./files/config/general.nix
    ./files/config/appearance.nix
    ./files/config/rules.nix
    ./files/config/binds.nix
    ./files/config/workspaces.nix
  ];

  wayland.windowManager.mango = {
    enable = true;
    systemd.enable = false;
  };

  services.dunst.settings.global = {
    mouse_left_click = "do_action, close_current";
    mouse_middle_click = "close_current";
  };

  home.packages = with pkgs; [
    # Needed Packages
    nwg-look
    qt6Packages.qt6ct
    xfce4-appfinder
    # Useful for many programs
    mpv
    mpvpaper
    fzf
    # Notification daemon
    dunst
    # Clipboard
    wl-clipboard # (has both wl-copy and wl-paste)
    cliphist
    wl-clip-persist
    # Color-picker
    hyprpicker
    # Lock-screen
    swaylock
    # Screenshot/Screen recording
    grim
    slurp
    satty # Screenshot annotation
    wf-recorder
    brightnessctl
  ];

  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        terminal = "${pkgs.kitty}/bin/kitty -e";
      };
    };
  };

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
      font_size = 14;
      confirm_os_window_close = 0;
      window_padding_width = 12;
      scrollback_lines = 1000;
    };
  };
}
