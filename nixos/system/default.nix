{ pkgs, ... }: {
  imports = [
    ./hyprland
    ./audio.nix
    ./boot.nix
    ./fonts.nix
    ./networking.nix
    ./theming.nix
  ];
}
