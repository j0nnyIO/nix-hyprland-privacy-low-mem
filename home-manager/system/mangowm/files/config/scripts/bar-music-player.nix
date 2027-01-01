{ pkgs }:
pkgs.writeShellScript "bar-music-player" ''
  COVER="/tmp/waybar-cover.png"
  RAW_COVER="/tmp/waybar-cover-raw"
  ART_URL=$(${pkgs.playerctl}/bin/playerctl metadata mpris:artUrl 2>/dev/null)
  TITLE=$(${pkgs.playerctl}/bin/playerctl metadata --format '{{ title }}' 2>/dev/null)

  if [ -z "$TITLE" ]; then
    rm -f "$COVER" "$RAW_COVER" /tmp/waybar-cover.url
    echo "Music"
    exit 0
  fi

  if [ "$ART_URL" != "$(cat /tmp/waybar-cover.url 2>/dev/null)" ]; then
    echo "$ART_URL" > /tmp/waybar-cover.url
    rm -f "$RAW_COVER"

    if [[ "$ART_URL" == file://* ]]; then
      cp "''${ART_URL#file://}" "$RAW_COVER" 2>/dev/null
    elif [[ "$ART_URL" == http* ]]; then
      ${pkgs.curl}/bin/curl -sL "$ART_URL" -o "$RAW_COVER"
    fi

    if [ -s "$RAW_COVER" ]; then
      # Center-crop to 1:1 square (fixes 16:9 ytm-rs thumbnails) and mask into a circle
      ${pkgs.imagemagick}/bin/magick "$RAW_COVER" \
        -resize 64x64^ -gravity center -extent 64x64 \
        \( +clone -alpha extract \
           -draw 'fill black polygon 0,0 0,32 32,0 fill white circle 32,32 32,0' \
           \( +clone -flip \) -compose Multiply -composite \
           \( +clone -flop \) -compose Multiply -composite \
        \) -alpha off -compose CopyOpacity -composite "$COVER"
    else
      rm -f "$COVER"
    fi
  fi

  if [ -f "$COVER" ]; then
    echo "$TITLE"
  else
    echo "  $TITLE"
  fi
''
