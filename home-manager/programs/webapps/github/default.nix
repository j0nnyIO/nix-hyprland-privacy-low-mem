{
  config,
  pkgs,
  inputs,
  ...
}:
{

  xdg.desktopEntries.github = {
    name = "GitHub";
    genericName = "GitHub";
    comment = "Launch GitHub";
    exec = "${
      inputs.helium-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    }/bin/${config.consts.browserExecutable} --app=https://github.com --user-data-dir=${config.home.homeDirectory}/.cache/webapps/github";
    icon = "${./icon.svg}";
    categories = [ "Network" ];
    terminal = false;
    settings = {
      StartupWMClass = "--test";
    };
  };

  home.file.".local/share/applications/github.icon".source = ./icon.svg;

}
