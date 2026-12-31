{
  pkgs,
  lib,
  inputs,
  ...
}:
{

  security.polkit.enable = true;
  security.soteria.enable = true;

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;
  programs.seahorse.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-wlr
      xdg-desktop-portal-gtk
    ];
    config = {
      mango = {
        default = [ "gtk" ];
        "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
        "org.freedesktop.impl.portal.Inhibit" = [ ];
      };
    };
  };

  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  programs.uwsm = {
    enable = true;
    waylandCompositors = {
      mango = {
        prettyName = "MangoWM";
        comment = "Mango compositor managed by UWSM";
        binPath = "/run/current-system/sw/bin/mango";
      };
    };
  };

  environment.loginShellInit = ''
    if uwsm check may-start; then
      exec uwsm start mango.desktop
    fi
  '';

  security.pam.services.swaylock = { };

  hardware = {
    graphics = {
      enable = true;
    };
    bluetooth.enable = true;
  };
  # services.tuned.enable = true;
  services.upower.enable = true;
  services.spice-vdagentd.enable = true;
}
