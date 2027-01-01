{
  pkgs,
  lib,
  config,
  ...
}:
{

  imports = [
    ./files/config/eww.nix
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
    dbus
    eww
  ];

  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        terminal = "${pkgs.alacritty}/bin/alacritty -e";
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

  programs.alacritty = {
    enable = true;
    settings = {
      font.size = lib.mkForce 14;
      window.padding = {
        x = 12;
        y = 12;
      };
      scrolling.history = 1000;
    };
  };

}
