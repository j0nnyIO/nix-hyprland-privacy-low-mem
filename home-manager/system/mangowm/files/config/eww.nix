{ pkgs, lib, ... }:
let
  widgets = [
    ./bar.nix
    ./powermenu.nix
  ];

  loaded = map (path: {
    name = lib.removeSuffix ".nix" (baseNameOf path);
    mod = import path { inherit pkgs; };
  }) widgets;
in
{
  home.packages = lib.concatMap (w: w.mod.packages or [ ]) loaded;

  wayland.windowManager.mango.autostart_sh = lib.mkAfter (
    ''
      export PATH="/run/current-system/sw/bin:/etc/profiles/per-user/$USER/bin:$PATH"
      ${pkgs.eww}/bin/eww daemon >/dev/null 2>&1 &
      until ${pkgs.eww}/bin/eww ping >/dev/null 2>&1; do
        sleep 0.05
      done
    ''
    + lib.concatMapStringsSep "\n" (w: w.mod.autostart or "") loaded
  );

  programs.eww = {
    enable = true;
    package = pkgs.eww;

    yuckConfig = lib.concatMapStringsSep "\n\n" (w: builtins.readFile w.mod.yuck) loaded;

    scssConfig = ''
      * {
        all: unset;
        font-family: "MonaspiceAr Nerd Font Mono", "JetBrainsMono Nerd Font", "Symbols Nerd Font", monospace;
        font-size: 13.875px;
        font-weight: bold;
      }

      ${lib.concatMapStringsSep "\n\n" (w: builtins.readFile w.mod.scss) loaded}
    '';
  };
}
