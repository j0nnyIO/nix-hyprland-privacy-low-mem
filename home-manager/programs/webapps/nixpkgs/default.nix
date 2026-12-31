{
  config,
  pkgs,
  inputs,
  ...
}:
{

  xdg.desktopEntries.nixpkgs = {
    name = "NixPkgs";
    genericName = "NixPkgs";
    comment = "Launch NixPkgs";
    exec = "${
      inputs.helium-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    }/bin/${config.consts.browserExecutable} --app=https://search.nixos.org/packages --user-data-dir=${config.home.homeDirectory}/.cache/webapps/nixpkgs";
    icon = "${./icon.svg}";
    categories = [ "Network" ];
    terminal = false;
    settings = {
      StartupWMClass = "--test";
    };
  };

  home.file.".local/share/applications/nixpkgs.icon".source = ./icon.svg;

}
