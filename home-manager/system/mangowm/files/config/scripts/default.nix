{ pkgs }:
{
  screenshot = import ./screenshot.nix { inherit pkgs; };
  screenrecord = import ./screenrecord.nix { inherit pkgs; };
  clipboard = import ./clipboard.nix { inherit pkgs; };
  barMusicPopup = import ./bar-music-popup.nix { inherit pkgs; };
  barMusicPlayer = import ./bar-music-player.nix { inherit pkgs; };
  barMangoTagDaemon = import ./bar-mango-tag-daemon.nix { inherit pkgs; };
  barMangoAutohide = import ./bar-mango-autohide.nix { inherit pkgs; };
}
