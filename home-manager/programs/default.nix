{
  pkgs,
  inputs,
  lib,
  ...
}:
{

  imports = [
    ./configs
    ./webapps
    ./development
  ];

  home.packages = with pkgs; [
    # BROWSERS
    inputs.helium-browser.packages.${stdenv.hostPlatform.system}.default
    # mullvad-browser
    # MISC
    # grayjay
    vlc
    # == UTILS
    clipse
    nemo
    networkmanagerapplet
    pavucontrol
    btop
    fastfetch
    tty-clock
    # disktree
    gcr_4
    seahorse
    xdg-terminal-exec
    file-roller
  ];

  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user = {
        name = "gitname";
        email = "gitname@example.com";
      };
      credential.helper = "${pkgs.git.override { withLibsecret = true; }}/bin/git-credential-libsecret";
      pull = {
        rebase = false;
      };
    };
  };

}
