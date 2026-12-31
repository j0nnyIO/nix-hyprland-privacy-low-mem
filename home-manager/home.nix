{
  inputs,
  config,
  ...
}:
{
  imports = [
    inputs.mangowm.hmModules.mango
    inputs.mangobar.homeManagerModules.mangobar
    inputs.sops-nix.homeManagerModules.sops
    ./programs
    ./system
    ../vars.nix
    ./nix-settings.nix
  ];

  programs.home-manager.enable = true;
  home = {
    username = config.consts.username;
    homeDirectory = "/home/${config.home.username}";
  };

  fonts.fontconfig = {
    enable = true;
    antialiasing = true;
    hinting = "slight";
    subpixelRendering = "none";
    defaultFonts = {
      monospace = config.consts.fontMonospaceCandidates;
      sansSerif = config.consts.fontSansSerifCandidates;
      serif = config.consts.fontSerifCandidates;
      emoji = config.consts.fontEmojiCandidates;
    };
  };

  sops = {
    age.keyFile = "/home/${config.consts.username}/.config/sops/age/keys.txt";
    defaultSopsFile = ../secrets.yaml;
    secrets = { };
  };

  xdg.mimeApps.defaultApplications = {
    "text/markdown" = [ "nvim.desktop" ];
    "text/plain" = [ "nvim.desktop" ];
    "video/*" = [ "vlc.desktop" ];
    "audio/*" = [ "vlc.desktop" ];
    "inode/directory" = [ "nemo.desktop" ];
  };

  services.udiskie.enable = true;

}
