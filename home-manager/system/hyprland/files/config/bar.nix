{
  config,
  pkgs,
  lib,
  ...
}:
let
  c = config.lib.stylix.colors.withHashtag;
  raw = config.lib.stylix.colors;
  scripts = import ./scripts { inherit pkgs; };

  tags = [
    {
      id = 1;
      icon = "";
    }
    {
      id = 2;
      icon = "";
    }
    {
      id = 3;
      icon = "";
    }
    {
      id = 4;
      icon = "";
    }
  ];

  mkPill =
    t:
    let
      id = toString t.id;
      slots = [
        0
        1
        2
        3
      ];
    in
    {
      "group/tag-${id}" = {
        orientation = "horizontal";
        modules = [ "custom/tag-${id}" ] ++ map (i: "image#tag-${id}-app-${toString i}") slots;
      };
      "custom/tag-${id}" = {
        exec = "cat \"$XDG_RUNTIME_DIR/mango-bar/tag-${id}.json\" 2>/dev/null || echo '{\"text\":\"${t.icon}\",\"class\":\"empty\"}'";
        return-type = "json";
        signal = 8;
        format = "<span size='135%'>{}</span>";
        tooltip = false;
        on-click = "mmsg dispatch view,${id},0";
        on-click-right = "mmsg dispatch toggleview,${id}";
      };
    }
    // builtins.listToAttrs (
      map (i: {
        name = "image#tag-${id}-app-${toString i}";
        value = {
          exec = "cat \"$XDG_RUNTIME_DIR/mango-bar/tag-${id}-app-${toString i}\" 2>/dev/null || echo /tmp/waybar-empty-icon";
          signal = 8;
          size = 16;
          on-click = "mmsg dispatch view,${id},0";
        };
      }) slots
    );

  pillConfigs = lib.foldl' (acc: t: acc // (mkPill t)) { } tags;
in
{
  stylix.targets.waybar.enable = false;
  home.packages = [ scripts.barMangoTagDaemon ];

  programs.waybar = {
    enable = true;
    systemd.enable = false;

    settings.mainBar = {
      layer = "top";
      position = "top";
      mode = "dock";
      "on-sigusr1" = "toggle";

      modules-left = [
        "group/tag-1"
        "group/tag-2"
        "group/tag-3"
        "group/tag-4"
        "mango/layout"
        "mango/window"
      ];
      modules-center = [
        "clock"
        "custom/media"
      ];
      modules-right = [
        "tray"
        "pulseaudio"
        "network"
        "custom/power"
      ];

      clock = {
        format = "{:%I:%M %p}";
        tooltip-format = "<tt>{calendar}</tt>";
      };
      "custom/media" = {
        exec = "${pkgs.playerctl}/bin/playerctl metadata --format '{{ title }}' 2>/dev/null || echo 'Music'";
        interval = 3;
        format = "  {}";
        max-length = 32;
        on-click = "mmsg dispatch toggle_named_scratchpad ytm-rs none ytm-rs";
        on-click-right = "${pkgs.playerctl}/bin/playerctl play-pause";
        on-scroll-up = "${pkgs.playerctl}/bin/playerctl next";
        on-scroll-down = "${pkgs.playerctl}/bin/playerctl previous";
      };
      tray = {
        icon-size = 15;
        spacing = 8;
      };
      pulseaudio = {
        format = "  {volume}%";
        format-muted = "";
        on-click = "${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      };
      network = {
        format-wifi = "";
        format-ethernet = "  ";
        format-disconnected = "  ";
      };
      "custom/power" = {
        format = "⏻";
        on-click = "${pkgs.swaylock}/bin/swaylock";
        tooltip = false;
      };
    }
    // pillConfigs;

    style = ''
      * {
        font-family: "${config.stylix.fonts.monospace.name}", "JetBrainsMono Nerd Font", "Symbols Nerd Font", monospace;
        font-size: 13.875px;
        font-weight: bold;
        border: none;
        min-height: 0;
      }
      window#waybar {
        background-color: rgba(${raw.base00-rgb-r}, ${raw.base00-rgb-g}, ${raw.base00-rgb-b}, 0.25);
        color: ${c.base05};
        border-bottom: 1px solid ${c.base02};
      }
      .modules-left, .modules-center, .modules-right {
        padding: 4px 8px;
      }
      #custom-launcher { color: ${c.base0D}; padding: 0 10px 0 14px; font-size: 15px; }
      #tag-1, #tag-2, #tag-3, #tag-4 {
        background-color: rgba(${raw.base02-rgb-r}, ${raw.base02-rgb-g}, ${raw.base02-rgb-b}, 0.85);
        border-radius: 999px;
        padding: 0;
        margin: 3px 3px;
      }
      #custom-tag-1, #custom-tag-2, #custom-tag-3, #custom-tag-4 {
        color: ${c.base05};
        border-radius: 999px;
        padding: 4px 10px;
        margin: 0;
      }
      #custom-tag-1.empty, #custom-tag-2.empty, #custom-tag-3.empty, #custom-tag-4.empty {
        color: ${c.base03};
      }
      #custom-tag-1.active, #custom-tag-2.active, #custom-tag-3.active, #custom-tag-4.active,
      #custom-tag-1.active-occupied, #custom-tag-2.active-occupied, #custom-tag-3.active-occupied, #custom-tag-4.active-occupied {
        background-color: ${c.base0D};
        color: ${c.base00};
      }
      #custom-tag-1.occupied, #custom-tag-2.occupied, #custom-tag-3.occupied, #custom-tag-4.occupied {
        background-image: linear-gradient(
          to bottom,
          transparent 25%,
          ${c.base03} 25%,
          ${c.base03} 75%,
          transparent 75%
        );
        background-size: 1px 100%;
        background-repeat: no-repeat;
        background-position: right center;
        padding-right: 10px;
        margin-right: 6px;
      }
      #custom-tag-1.active-occupied, #custom-tag-2.active-occupied, #custom-tag-3.active-occupied, #custom-tag-4.active-occupied {
        margin-right: 6px;
      }
      #image { padding: 0 6px 0 2px; margin: 0; }
      #image.empty { padding: 0; margin: 0; }
      #window, #clock { color: ${c.base05}; padding: 0 10px; }
      #custom-media {
        background-color: rgba(${raw.base02-rgb-r}, ${raw.base02-rgb-g}, ${raw.base02-rgb-b}, 0.55);
        color: ${c.base0C};
        border-radius: 999px;
        padding: 0 12px;
        margin: 4px 4px;
      }
      #tray, #pulseaudio, #network { color: ${c.base05}; padding: 0 8px; }
      #custom-power { color: ${c.base08}; padding: 0 14px 0 8px; font-size: 13px; }
    '';
  };
}
