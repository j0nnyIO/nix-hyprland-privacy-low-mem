{
  config,
  pkgs,
  inputs,
  ...
}:
let
  mitmRules = pkgs.writeText "mitmproxy.nft" ''
    table inet mitmproxy {
      chain output {
        type nat hook output priority dstnat;
        meta skuid != "mitm" oifname != "lo" tcp dport { 80, 443 } redirect to :8080
        meta skuid != "mitm" udp dport 443 drop
      }
    }
  '';
in
{
  imports = [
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

  sops = {
    age.keyFile = "/home/${config.consts.username}/.config/sops/age/keys.txt";
    defaultSopsFile = ../secrets.yaml;
    secrets = { };
    templates."networkmanager-vpn.env".content = ''
    '';
  };

  users.users.mitm = {
    isSystemUser = true;
    group = "mitm";
    home = "/var/lib/mitmproxy";
  };
  users.groups.mitm = { };

  systemd.tmpfiles.rules = [
    "d /var/lib/mitmproxy 0750 mitm mitm -"
  ];

  system.activationScripts.mitmproxy-ca = {
    text = ''
      mkdir -p /var/lib/mitmproxy
      if [ -d ${config.users.users.${config.consts.username}.home}/.mitmproxy ]; then
        cp -f ${config.users.users.${config.consts.username}.home}/.mitmproxy/mitmproxy-ca.pem /var/lib/mitmproxy/ 2>/dev/null || true
        cp -f ${config.users.users.${config.consts.username}.home}/.mitmproxy/mitmproxy-ca-cert.pem /var/lib/mitmproxy/ 2>/dev/null || true
        cp -f ${config.users.users.${config.consts.username}.home}/.mitmproxy/mitmproxy-dhparam.pem /var/lib/mitmproxy/ 2>/dev/null || true
        chown -R mitm:mitm /var/lib/mitmproxy
      fi
    '';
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
    python3
    sops
    age
  ];

  programs.zsh = {
    enable = true;
    promptInit = "";
    interactiveShellInit = ''
      source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
      [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
      bindkey "''${key[Up]}" up-line-or-search
      eval "$(direnv hook zsh)"

      proxy_on() {
        if [[ -f ~/.mitmproxy-toggle.pid ]] && kill -0 "$(cat ~/.mitmproxy-toggle.pid)" 2>/dev/null; then
          echo "mitmweb already running (pid $(cat ~/.mitmproxy-toggle.pid))"
        else
          mkdir -p ~/.mitmproxy
          sudo -u mitm /run/current-system/sw/bin/mitmweb \
            --mode transparent --listen-host 127.0.0.1 --listen-port 8080 \
            --set confdir=/var/lib/mitmproxy \
            --no-web-open-browser \
            --set web_host=127.0.0.1 --set web_port=8081 \
            --set web_password=mitmproxy \
            >> ~/.mitmproxy/traffic.log 2>&1 &!
          echo $! > ~/.mitmproxy-toggle.pid
          sleep 1
          ${config.consts.browserExecutable} http://127.0.0.1:8081 >/dev/null 2>&1 &!
          echo "mitmweb started (pid $!) — UI at http://127.0.0.1:8081"
        fi
        sudo /run/current-system/sw/bin/nft -f ${mitmRules}
        echo "transparent proxy ON: all TCP 80/443 + QUIC captured (proxy_off to revert)"
      }
      proxy_off() {
        sudo /run/current-system/sw/bin/nft delete table inet mitmproxy 2>/dev/null
        if [[ -f ~/.mitmproxy-toggle.pid ]]; then
          sudo /run/current-system/sw/bin/pkill -u mitm -f mitmweb 2>/dev/null && echo "mitmweb stopped"
          rm -f ~/.mitmproxy-toggle.pid
        fi
        echo "proxy OFF"
      }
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

  security.sudo.extraRules = [
    {
      users = [ config.consts.username ];
      commands = [
        {
          command = "/nix/store/*-networkmanager-*/bin/nmcli";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/nmcli";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/nix/store/*-iproute2-*/bin/ip";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/ip";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/nix/store/*-dnsmasq-*/bin/dnsmasq";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/dnsmasq";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/nix/store/*-dhcpcd-*/bin/dhcpcd";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/dhcpcd";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/nix/store/*-dhclient-*/bin/dhclient";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/dhclient";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/nix/store/*-procps-*/bin/pkill -f dnsmasq*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/pkill -f dnsmasq*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/nix/store/*-iptables-*/bin/iptables";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/iptables";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/nix/store/*-iw-*/bin/iw dev p2p-* del";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/iw dev p2p-* del";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/nix/store/*-glib-*/bin/gdbus call --system --dest org.freedesktop.NetworkManager*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/gdbus call --system --dest org.freedesktop.NetworkManager*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/nix/store/*-glib-*/bin/gdbus call --system --dest fi.w1.wpa_supplicant1*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/gdbus call --system --dest fi.w1.wpa_supplicant1*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/nix/store/*-glib-*/bin/gdbus call --system --dest org.freedesktop.DBus*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/gdbus call --system --dest org.freedesktop.DBus*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/nix/store/*-nftables-*/bin/nft -f /nix/store/*-mitmproxy.nft";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/nft -f /nix/store/*-mitmproxy.nft";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/nix/store/*-nftables-*/bin/nft delete table inet mitmproxy";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/nft delete table inet mitmproxy";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/nix/store/*-procps-*/bin/pkill -u mitm -f mitmweb*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/pkill -u mitm -f mitmweb*";
          options = [ "NOPASSWD" ];
        }
      ];
    }
    {
      users = [ config.consts.username ];
      runAs = "mitm";
      commands = [
        {
          command = "/nix/store/*-mitmproxy-*/bin/mitmweb --mode transparent --listen-host 127.0.0.1 --listen-port 8080 --set confdir=/var/lib/mitmproxy --no-web-open-browser --set web_host=127.0.0.1 --set web_port=8081 --set web_password=mitmproxy";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/mitmweb --mode transparent --listen-host 127.0.0.1 --listen-port 8080 --set confdir=/var/lib/mitmproxy --no-web-open-browser --set web_host=127.0.0.1 --set web_port=8081 --set web_password=mitmproxy";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  programs.nix-ld.enable = true;

  users.defaultUserShell = config.consts.defaultShellPackage;

}
