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

  xdg = {
    mimeApps = {
      enable = true;
      defaultApplications = {
        # ==========================================
        # Web & Browser Links (Helium)
        # ==========================================
        "text/html" = [ "${config.consts.browserExecutable}.desktop" ];
        "application/xhtml+xml" = [ "${config.consts.browserExecutable}.desktop" ];
        "x-scheme-handler/http" = [ "${config.consts.browserExecutable}.desktop" ];
        "x-scheme-handler/https" = [ "${config.consts.browserExecutable}.desktop" ];
        "x-scheme-handler/about" = [ "${config.consts.browserExecutable}.desktop" ];
        "x-scheme-handler/unknown" = [ "${config.consts.browserExecutable}.desktop" ];

        # ==========================================
        # Documents & PDFs (Helium)
        # ==========================================
        "application/pdf" = [ "${config.consts.browserExecutable}.desktop" ];

        # ==========================================
        # Text, Code & Configs (Follows config.consts.defaultEditorDesktopEntry)
        # ==========================================
        "text/plain" = [ config.consts.defaultEditorDesktopEntry ];
        "text/markdown" = [ config.consts.defaultEditorDesktopEntry ];
        "text/x-nix" = [ config.consts.defaultEditorDesktopEntry ];
        "text/x-python" = [ config.consts.defaultEditorDesktopEntry ];
        "text/x-shellscript" = [ config.consts.defaultEditorDesktopEntry ];
        "application/json" = [ config.consts.defaultEditorDesktopEntry ];
        "application/x-yaml" = [ config.consts.defaultEditorDesktopEntry ];
        "application/toml" = [ config.consts.defaultEditorDesktopEntry ];
        "application/xml" = [ config.consts.defaultEditorDesktopEntry ];

        # ==========================================
        # Images (Satty for raster images, Helium for GIF/SVG)
        # ==========================================
        "image/png" = [ "com.gabm.satty.desktop" ];
        "image/jpeg" = [ "com.gabm.satty.desktop" ];
        "image/webp" = [ "com.gabm.satty.desktop" ];
        "image/gif" = [ "${config.consts.browserExecutable}.desktop" ];
        "image/svg+xml" = [ "${config.consts.browserExecutable}.desktop" ];

        # ==========================================
        # Video & Audio (VLC)
        # ==========================================
        "video/*" = [ "vlc.desktop" ];
        "video/mp4" = [ "vlc.desktop" ];
        "video/x-matroska" = [ "vlc.desktop" ];
        "video/webm" = [ "vlc.desktop" ];
        "audio/*" = [ "vlc.desktop" ];
        "audio/mpeg" = [ "vlc.desktop" ];
        "audio/flac" = [ "vlc.desktop" ];
        "audio/ogg" = [ "vlc.desktop" ];

        # ==========================================
        # Directories & Archives (Nemo / File-Roller)
        # ==========================================
        "inode/directory" = [ "nemo.desktop" ];
        "application/zip" = [ "org.gnome.FileRoller.desktop" ];
        "application/x-tar" = [ "org.gnome.FileRoller.desktop" ];
        "application/gzip" = [ "org.gnome.FileRoller.desktop" ];
        "application/x-7z-compressed" = [ "org.gnome.FileRoller.desktop" ];
        "application/x-rar" = [ "org.gnome.FileRoller.desktop" ];

        # ==========================================
        # App URL Schemes (Discord / Vesktop)
        # ==========================================
        "x-scheme-handler/discord" = [ "vesktop.desktop" ];
      };
    };
    userDirs = {
      enable = true;
      createDirectories = true;
      documents = "${config.home.homeDirectory}/Documents";
      download = "${config.home.homeDirectory}/Downloads";
      pictures = "${config.home.homeDirectory}/Pictures";
      videos = "${config.home.homeDirectory}/Videos";
      extraConfig = {
        XDG_SCREENSHOTS_DIR = "${config.home.homeDirectory}/Pictures/Screenshots";
      };
    };
  };

  services.udiskie.enable = false;

}
