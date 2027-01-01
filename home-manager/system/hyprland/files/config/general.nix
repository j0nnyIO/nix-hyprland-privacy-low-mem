{ pkgs, ... }:
let
  scripts = import ./scripts { inherit pkgs; };
in
{
  wayland.windowManager.mango = {
    settings = {
      monitor_rule = "name:^Virtual-1$,width:1920,height:1200,refresh:120,x:0,y:0,primary:1";
      # Input & Focus
      xkb_rules_layout = "us";
      sloppy_focus = 1;
      mouse_natural_scrolling = 0;
      mouse_accel_profile = 1;
      trackpad_natural_scrolling = 1;
    };

    autostart_sh = ''
      ${pkgs.waybar}/bin/waybar &
      ${pkgs.dunst}/bin/dunst &
      ${pkgs.wl-clipboard}/bin/wl-paste --watch ${pkgs.cliphist}/bin/cliphist store &
    '';

  };
}
