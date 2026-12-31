{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:

let
  browserExec = "${inputs.helium-browser.packages.${pkgs.stdenv.hostPlatform.system}.default}";
  editorExec = "${pkgs.zed-editor}";
in
{
  xdg.desktopEntries.${config.consts.defaultEditor} = {
    name = "Zed Editor";
    genericName = "Text Editor";
    exec = "${editorExec}/bin/${config.consts.defaultEditor} ${config.consts.editorFlags}";
    categories = [
      "Office"
      "Development"
    ];
  };

  xdg.desktopEntries.nvim = {
    name = "Nvchad";
    genericName = "Text Editor";
    exec = "${pkgs.neovim}/bin/nvim";
    categories = [
      "Office"
      "Development"
    ];
  };

  xdg.desktopEntries.nemo = {
    name = "Nemo";
    genericName = "File Manager";
    exec = "${pkgs.nemo}/bin/nemo";
    categories = [ "Office" ];
  };
}
