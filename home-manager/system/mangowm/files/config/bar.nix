{ pkgs }:
let
  tagDaemon = import ./scripts/bar-mango-tag-daemon.nix { inherit pkgs; };
  autoHideDaemon = import ./scripts/bar-mango-autohide.nix { inherit pkgs; };

  mediaJsonScript = pkgs.writeShellScript "eww-media" ''
    COVER="/tmp/eww-cover.png"
    RAW="/tmp/eww-cover-raw"
    ${pkgs.playerctl}/bin/playerctl -F metadata --format '{{title}}|{{mpris:artUrl}}' 2>/dev/null | while IFS='|' read -r TITLE ART_URL; do
      if [ -z "$TITLE" ]; then
        rm -f "$COVER" "$RAW" /tmp/eww-cover.url
        echo '{"title":"Music","cover":""}'
        continue
      fi

      if [ "$ART_URL" != "$(cat /tmp/eww-cover.url 2>/dev/null)" ]; then
        echo "$ART_URL" > /tmp/eww-cover.url
        rm -f "$RAW"
        if [[ "$ART_URL" == file://* ]]; then
          cp "''${ART_URL#file://}" "$RAW" 2>/dev/null
        elif [[ "$ART_URL" == http* ]]; then
          ${pkgs.curl}/bin/curl -sL "$ART_URL" -o "$RAW"
        fi
        if [ -s "$RAW" ]; then
          ${pkgs.imagemagick}/bin/magick "$RAW" -resize 64x64^ -gravity center -extent 64x64 "$COVER"
        else
          rm -f "$COVER"
        fi
      fi

      COVER_PATH=""
      [ -f "$COVER" ] && COVER_PATH="$COVER"
      ${pkgs.jq}/bin/jq -nc --arg t "$TITLE" --arg c "$COVER_PATH" '{title: $t, cover: $c}'
    done
  '';
in
{
  packages = [ tagDaemon autoHideDaemon ];

  autostart = ''
    nohup ${autoHideDaemon}/bin/bar-mango-autohide >/dev/null 2>&1 &
  '';

  yuck = pkgs.writeText "bar.yuck" ''
    (deflisten tags :initial "[]" "${tagDaemon}/bin/bar-mango-tag-daemon")
    (deflisten media :initial '{"title":"Music","cover":""}' "${mediaJsonScript}")
    (defpoll clock :interval "10s" "date '+%H:%M'")
    (defpoll vol :interval "2s" "${pkgs.pamixer}/bin/pamixer --get-volume-human || echo '0%'")
    (defpoll net :interval "5s" "${pkgs.networkmanager}/bin/nmcli -t -f TYPE,STATE d | grep -q ':connected' && echo '' || echo '  '")

    (defwindow bar
      :monitor 0
      :geometry (geometry :x "0px" :y "0px" :width "1200px" :height "36px" :anchor "top center")
      :stacking "overlay"
      :exclusive false
      :focusable false
      :namespace "waybar"
      (box :class "bar-outer" :orientation "h" :space-evenly false
        (box :class "curve-left" :valign "start")
        (centerbox :class "bar-inner" :hexpand true
          (box :class "left" :halign "start" :space-evenly false :spacing 6
          (eventbox :cursor "pointer"
                    :onclick "mmsg dispatch toggle_named_scratchpad ytm-rs none ytm-rs"
                    :onrightclick "${pkgs.playerctl}/bin/playerctl play-pause"
                    :onscroll "if [ '{}' = 'up' ]; then ${pkgs.playerctl}/bin/playerctl next; else ${pkgs.playerctl}/bin/playerctl previous; fi"
            (box :class "media-pill" :space-evenly false :spacing 8
              (box :class "cover-art"
                   :visible {media.cover != ""}
                   :style "background-image: url('file://''${media.cover}');")
              (label :visible {media.cover == ""} :text "")
              (label :limit-width 28 :text {media.title}))))

          (box :class "center" :halign "center" :space-evenly false :spacing 8
            (for tag in tags
              (eventbox :cursor "pointer" :onclick "mmsg set tag ''${tag.id}"
                (box :class "tag-pill ''${tag.class}" :space-evenly false :spacing 4
                  (label :class "tag-btn ''${tag.class}" :text "''${tag.icon}")
                  (for app in "''${tag.apps}"
                    (image :path app :image-width 16 :image-height 16))))))

          (box :class "right" :halign "end" :space-evenly false :spacing 8
            (systray :spacing 6 :icon-size 16)
            (eventbox :cursor "pointer" :onclick "${pkgs.pamixer}/bin/pamixer -t"
              (box :class "vol-pill"
                (label :class "vol" :text " ''${vol}")))
                (label :class "clock" :text clock)
            (eventbox :cursor "pointer" :onclick "${pkgs.eww}/bin/eww open --toggle powermenu"
              (box :class "power-pill"
                (label :class "power" :text "⏻")))))
        (box :class "curve-right" :valign "start")))
  '';

  scss = pkgs.writeText "bar.scss" ''
    .bar-outer {
      background-color: transparent;
    }

    .bar-inner {
      background-color: rgba(36, 39, 58, 0.92);
      border-bottom-left-radius: 16px;
      border-bottom-right-radius: 16px;
      padding: 4px 12px;
    }

    .curve-left {
      min-width: 16px;
      min-height: 16px;
      background-repeat: no-repeat;
      background-position: top right;
      background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://w3.org' width='16' height='16' viewBox='0 0 16 16'><path d='M0 0 H16 V16 A16 16 0 0 0 0 0 Z' fill='rgba(36,39,58,0.92)'/></svg>");
    }

    .curve-right {
      min-width: 16px;
      min-height: 16px;
      background-repeat: no-repeat;
      background-position: top left;
      background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://w3.org' width='16' height='16' viewBox='0 0 16 16'><path d='M16 0 H0 V16 A16 16 0 0 1 16 0 Z' fill='rgba(36,39,58,0.92)'/></svg>");
    }

    eventbox {
      border-radius: 999px;
    }

    .launcher-pill, .vol-pill, .power-pill {
      border-radius: 999px;
      padding: 2px 8px;
      transition: background-color 150ms ease;
    }

    eventbox:hover .launcher-pill,
    eventbox:hover .vol-pill,
    eventbox:hover .power-pill {
      background-color: rgba(73, 77, 100, 0.85);
    }

    .launcher {
      color: #8aadf4;
      font-size: 15px;
    }

    .tag-pill {
      background-color: rgba(73, 77, 100, 0.65);
      border-radius: 999px;
      padding: 2px 8px 2px 2px;
      transition: background-color 150ms ease;
    }

    eventbox:hover .tag-pill {
      background-color: rgba(91, 96, 120, 0.95);
    }

    .tag-pill {
      background-color: rgba(73, 77, 100, 0.65);
      border-radius: 999px;
      padding: 2px;
      transition: background-color 150ms ease;
    }

    .tag-pill.occupied,
    .tag-pill.active-occupied {
      padding: 2px 8px 2px 2px;
    }

    eventbox:hover .tag-pill {
      background-color: rgba(91, 96, 120, 0.95);
    }

    .tag-btn {
      color: #cad3f5;
      min-width: 24px;
      min-height: 24px;
      padding: 0;
      border-radius: 999px;
    }

    .tag-btn.empty {
      color: #6e738d;
    }

    .tag-btn.active,
    .tag-btn.active-occupied {
      background-color: #8aadf4;
      color: #24273a;
    }


    .clock, .vol, .net {
      color: #cad3f5;
    }

    .media-pill {
      background-color: rgba(73, 77, 100, 0.55);
      color: #cad3f5;
      border-radius: 999px;
      padding: 2px 12px 2px 2px;
      transition: background-color 150ms ease;
    }

    eventbox:hover .media-pill {
      background-color: rgba(91, 96, 120, 0.9);
    }

    .cover-art {
      min-width: 24px;
      min-height: 24px;
      border-radius: 999px;
      background-size: cover;
      background-position: center;
    }

    .power {
      color: #ed8796;
    }
  '';
}
