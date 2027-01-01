{ pkgs, ... }:
let
  scripts = import ./scripts { inherit pkgs; };
in
{
  wayland.windowManager.mango = {
    settings = {
      monitor_rule = "name:^eDP-1$,width:1920,height:1080,refresh:60,x:0,y:0,primary:1";
      # Input & Focus
      xkb_rules_layout = "us";
      sloppy_focus = 1;
      mouse_natural_scrolling = 0;
      mouse_accel_profile = 1;
      trackpad_natural_scrolling = 1;
    };

    autostart_sh = ''
      ${pkgs.dbus}/bin/dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP
      until [ -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ]; do
        sleep 0.05
      done

      nohup ${pkgs.dunst}/bin/dunst >/dev/null 2>&1 &
      nohup ${pkgs.wl-clipboard}/bin/wl-paste --watch ${pkgs.cliphist}/bin/cliphist store >/dev/null 2>&1 &
    '';

  };
}
