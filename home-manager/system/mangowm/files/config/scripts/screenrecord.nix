{ pkgs }:
pkgs.writeShellScriptBin "mango-record" ''
  if [ "$1" = "stop" ]; then
    if pkill -INT -x wf-recorder; then
      ${pkgs.dunst}/bin/dunstify -a "Recorder" "Screen Recording" "Saved to ~/Videos"
    fi
    exit 0
  fi

  if pgrep -x wf-recorder > /dev/null; then
    ${pkgs.dunst}/bin/dunstify -a "Recorder" "Screen Recording" "Already recording"
    exit 0
  fi

  mkdir -p "$HOME/Videos"
  FILE="$HOME/Videos/recording_$(${pkgs.coreutils}/bin/date +%Y%m%d_%H%M%S).mp4"

  ${pkgs.dunst}/bin/dunstify -a "Recorder" "Screen Recording" "Recording started (Ctrl+Shift+7 to stop)"
  ${pkgs.wf-recorder}/bin/wf-recorder -f "$FILE"
''
