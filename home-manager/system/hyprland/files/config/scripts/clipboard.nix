{ pkgs }:
pkgs.writeShellScriptBin "mango-clipboard" ''
  ${pkgs.cliphist}/bin/cliphist list \
    | ${pkgs.fuzzel}/bin/fuzzel --dmenu \
    | ${pkgs.cliphist}/bin/cliphist decode \
    | ${pkgs.wl-clipboard}/bin/wl-copy
''
