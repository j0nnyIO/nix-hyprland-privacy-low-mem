{ pkgs, ... }: {
  home.packages = with pkgs; [
    devenv
    gh
    # mitmproxy
    # rustscan
    # rustnet
  ];

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  programs.zed-editor = {
    enable = true;
    extensions = [
      "nix"
      "lua"
      "dart"
    ];
    extraPackages = with pkgs; [
      nil
      nixd
    ];
    userSettings = {
      format_on_save = "on";
      diagnostics.button = false;
      search.button = false;
      git_panel.dock = "left";
      collaboration_panel.button = false;
      outline_panel.button = false;
      project_panel.dock = "left";
      debugger.dock = "left";
      cli_default_open_behavior = "existing_window";
      telemetry = {
        diagnostics = false;
        metrics = false;
        anthropic_retention = false;
      };
      session.trust_all_worktrees = true;
      icon_theme = {
        mode = "system";
        light = "Zed (Default)";
        dark = "Zed (Default)";
      };
      base_keymap = "VSCode";
      ui_font_size = 16.0;
      buffer_font_size = 16.0;
    };
  };
}
