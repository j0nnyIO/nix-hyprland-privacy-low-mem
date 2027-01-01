{ pkgs }:
pkgs.writeShellScriptBin "mango-bar-music-popup" ''
  if pkill -f "alacritty --class=rmpc-popup"; then
    exit 0
  fi

  ${pkgs.alacritty}/bin/alacritty \
    --class=rmpc-popup \
    --window-decoration=none \
    -e ${pkgs.rmpc}/bin/rmpc -c "$HOME/.config/rmpc/popup.ron" &

  ${pkgs.coreutils}/bin/sleep 0.15
  mmsg dispatch move_client up 420
''
