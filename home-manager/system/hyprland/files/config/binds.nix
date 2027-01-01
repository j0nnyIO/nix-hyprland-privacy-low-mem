{ config, pkgs, ... }:
let
  scripts = import ./scripts { inherit pkgs; };
  browser = config.consts.browserExecutable;
  editor = config.consts.defaultEditor;
in
{
  wayland.windowManager.mango.settings = {
    mousebind = [
      "SUPER,btn_left,moveresize,curmove"
      "SUPER,btn_right,moveresize,curresize"
    ];

    bind = [
      # Window controls
      "SUPER,q,killclient"
      "SUPER,space,togglefloating"
      "SUPER,f,togglefullscreen"
      "SUPER,Tab,toggleoverview"
      "SUPER,b,spawn,pkill -SIGUSR1 -x waybar"

      # Focus direction
      "SUPER,Left,focusdir,left"
      "SUPER,Right,focusdir,right"
      "SUPER,Up,focusdir,up"
      "SUPER,Down,focusdir,down"

      # Move / swap window direction
      "SUPER+SHIFT,Left,move_client,left"
      "SUPER+SHIFT,Right,move_client,right"
      "SUPER+SHIFT,Up,move_client,up"
      "SUPER+SHIFT,Down,move_client,down"

      # Window switcher
      "ALT,Tab,focusstack,next"
      "ALT+SHIFT,Tab,focusstack,prev"

      # Global Tag Helpers (1-9 binds are auto-generated in workspaces.nix)
      "SUPER,0,view,0,0"
      "SUPER,grave,view,-1"

      # Direct Single-App Launchers
      "SUPER,t,spawn,$TERMINAL"
      "SUPER,w,spawn,${browser}"
      "SUPER,a,spawn,${editor}"
      "SUPER,d,spawn,vesktop"
      "SUPER,m,spawn,ytm-rs"
      "SUPER,y,spawn,Grayjay"
      "SUPER+ALT,c,spawn,${browser} --app=https://duck.ai"

      # Launcher & Utilities
      "SUPER,e,spawn,${pkgs.nemo}/bin/nemo"
      "SUPER,r,spawn,${pkgs.fuzzel}/bin/fuzzel"
      "SUPER,v,spawn,${scripts.clipboard}/bin/mango-clipboard"
      "SUPER,p,spawn,${pkgs.wl-color-picker}/bin/wl-color-picker clipboard"
      "CTRL+ALT,l,spawn,${pkgs.swaylock}/bin/swaylock"

      # Screenshots & Screen Recording
      "CTRL+SHIFT,4,spawn,${scripts.screenshot}/bin/mango-screenshot region"
      "CTRL+SHIFT,5,spawn,${scripts.screenshot}/bin/mango-screenshot full"
      "CTRL+SHIFT,6,spawn,${scripts.screenrecord}/bin/mango-record start"
      "CTRL+SHIFT,7,spawn,${scripts.screenrecord}/bin/mango-record stop"

      # Media, Volume & Brightness (MPRIS via playerctl)
      "NONE,XF86AudioNext,spawn,${pkgs.playerctl}/bin/playerctl next"
      "NONE,XF86AudioPrev,spawn,${pkgs.playerctl}/bin/playerctl previous"
      "NONE,XF86AudioPlay,spawn,${pkgs.playerctl}/bin/playerctl play-pause"
      "NONE,XF86AudioStop,spawn,${pkgs.playerctl}/bin/playerctl stop"
      "NONE,XF86AudioRaiseVolume,spawn,${pkgs.wireplumber}/bin/wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"
      "NONE,XF86AudioLowerVolume,spawn,${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
      "NONE,XF86AudioMute,spawn,${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
      "NONE,XF86MonBrightnessUp,spawn,${pkgs.brightnessctl}/bin/brightnessctl set +5%"
      "NONE,XF86MonBrightnessDown,spawn,${pkgs.brightnessctl}/bin/brightnessctl set 5%-"
    ];

    key_mode = {
      resize = {
        bind = [
          "NONE,Escape,setkeymode,default"
        ];
      };
    };
  };
}
