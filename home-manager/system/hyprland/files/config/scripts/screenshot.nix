{ pkgs }:
pkgs.writeShellScriptBin "mango-screenshot" ''
  mkdir -p "$HOME/Pictures/Screenshots"
  FILE="$HOME/Pictures/Screenshots/$(${pkgs.coreutils}/bin/date +%Y%m%d_%H%M%S).png"

  if [ "$1" = "region" ]; then
    GEOM=$(${pkgs.slurp}/bin/slurp -d)
    [ -z "$GEOM" ] && exit 0
    ${pkgs.grim}/bin/grim -g "$GEOM" "$FILE"
  else
    ${pkgs.grim}/bin/grim "$FILE"
  fi

  ${pkgs.wl-clipboard}/bin/wl-copy < "$FILE"

  ACTION=$(${pkgs.dunst}/bin/dunstify \
    -a "Screenshot" \
    -i "$FILE" \
    --action="default,Edit with Satty" \
    "Screenshot Saved" \
    "Copied to clipboard • Click to edit")

  if [ "$ACTION" = "default" ]; then
    ${pkgs.satty}/bin/satty \
      --filename "$FILE" \
      --output-filename "$FILE" \
      --copy-command "${pkgs.wl-clipboard}/bin/wl-copy"
  fi
''
