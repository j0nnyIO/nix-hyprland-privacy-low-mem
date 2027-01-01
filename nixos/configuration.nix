{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    inputs.mangowm.nixosModules.mango
    inputs.sops-nix.nixosModules.sops
    inputs.home-manager.nixosModules.home-manager
    inputs.stylix.nixosModules.stylix
    ./programs
    ./system
    ./nix-settings.nix
    ../vars.nix
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  time.timeZone = "Europe/Rome";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "it_IT.UTF-8";
    LC_IDENTIFICATION = "it_IT.UTF-8";
    LC_MEASUREMENT = "it_IT.UTF-8";
    LC_MONETARY = "it_IT.UTF-8";
    LC_NAME = "it_IT.UTF-8";
    LC_NUMERIC = "it_IT.UTF-8";
    LC_PAPER = "it_IT.UTF-8";
    LC_TELEPHONE = "it_IT.UTF-8";
    LC_TIME = "it_IT.UTF-8";
  };

  security.initialRootPassword = "defaultpassword";

  sops = {
    age.keyFile = "/home/${config.consts.username}/.config/sops/age/keys.txt";
    defaultSopsFile = ../secrets.yaml;
    secrets = { };
    templates."networkmanager-vpn.env".content = "";
  };

  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    gcc
    gnumake
    unzip
    ffmpeg
    dhcpcd
    zsh-powerlevel10k
    nixfmt
    sops
    age
    zenity
    inputs.ytm-rs.packages.${stdenv.hostPlatform.system}.default
  ];

  programs.zsh = {
    enable = true;
    promptInit = "";
    interactiveShellInit = ''
      source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
      [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
      bindkey "''${key[Up]}" up-line-or-search
      eval "$(direnv hook zsh)"
    '';
    enableCompletion = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
    histSize = 100000;
    histFile = "$HOME/.zsh_history";
    setOptions = [ "HIST_IGNORE_ALL_DUPS" ];
  };

  services.gvfs.enable = true;
  services.udisks2.enable = true;
  programs.nix-ld.enable = true;

  users.defaultUserShell = config.consts.defaultShellPackage;

}
