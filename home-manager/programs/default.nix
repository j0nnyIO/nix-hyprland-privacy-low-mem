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
    inputs.helium.packages.${stdenv.hostPlatform.system}.default
    mullvad-browser
    # MISC
    grayjay
    pear-desktop
    vlc
    easyeffects
    # == UTILS
    clipse
    nemo
    networkmanagerapplet
    pavucontrol
    btop
    fastfetch
    tty-clock
    disktree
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

  programs.keepassxc = {
    enable = true;
    autostart = true;
    settings = {
      General = {
        ConfigVersion = 2;
      };
      Browser = {
        CustomProxyLocation = "";
      };
      FdoSecrets = {
        Enabled = true;
        ConfirmAccessItem = false;
      };
      GUI = {
        TrayIconAppearance = "monochrome-light";
        ShowTrayIcon = true;
        MinimizeToTray = true;
        MinimizeOnStartup = true;
      };
      KeeShare = {
        QuietSuccess = true;
      };
      PasswordGenerator = {
        AdditionalChars = "";
        ExcludedChars = "";
      };
      Security = {
        QuickUnlock = false;
        LockDatabaseIdle = false;
      };
    };
  };

  services.easyeffects = {
    enable = true;
    settings = {
      Window = {
        autostartOnLogin = true;
      };
    };
  };

}
