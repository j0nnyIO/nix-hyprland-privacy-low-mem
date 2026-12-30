{
  config,
  pkgs,
  ...
}:

{

  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNS = [
        "9.9.9.9#dns.quad9.net"
        "149.112.112.112#dns.quad9.net"
      ];
      DNSOverTLS = "yes";
      Domains = [ "~." ];
    };
  };

  networking = {
    dhcpcd.enable = false;
    wireless.interfaces = [ "wlp8s0" ];
    networkmanager = {
      enable = true;
      dns = "systemd-resolved";
      ensureProfiles = {
        environmentFiles = [
          config.sops.templates."networkmanager-vpn.env".path
        ];
        profiles = {
          "Ethernet" = {
            connection = {
              id = "Ethernet";
              type = "ethernet";
              interface-name = "enp7s0";
            };
            ethernet = { };
            ipv4 = {
              method = "auto";
              ignore-auto-dns = true;
            };
            ipv6 = {
              method = "auto";
              ignore-auto-dns = true;
            };
          };
        };
      };
    };
    firewall = {
      enable = true;
      allowedTCPPorts = [
        7236
        7000
        7001
        7100
      ];
      allowedUDPPorts = [
        51820
        1900
        6000
        6001
        7011
      ];
      checkReversePath = false;
      extraCommands = ''
        iptables -C INPUT -i wlp8s0 -p udp --dport 67:68 -j ACCEPT 2>/dev/null || \
          iptables -I INPUT -i wlp8s0 -p udp --dport 67:68 -j ACCEPT
        iptables -C INPUT -i wlp8s0 -p udp --dport 53 -j ACCEPT 2>/dev/null || \
          iptables -I INPUT -i wlp8s0 -p udp --dport 53 -j ACCEPT
        iptables -C INPUT -i wlp8s0 -p udp --dport 5353 -j ACCEPT 2>/dev/null || \
          iptables -I INPUT -i wlp8s0 -p udp --dport 5353 -j ACCEPT
        iptables -C INPUT -i wlp8s0 -p tcp --dport 53 -j ACCEPT 2>/dev/null || \
          iptables -I INPUT -i wlp8s0 -p tcp --dport 53 -j ACCEPT
        iptables -t nat -C POSTROUTING -s 10.42.0.0/24 ! -o wlp8s0 -j MASQUERADE 2>/dev/null || \
          iptables -t nat -A POSTROUTING -s 10.42.0.0/24 ! -o wlp8s0 -j MASQUERADE
      '';
    };
    wireguard.enable = true;
  };
  environment.systemPackages = with pkgs; [
    wireguard-tools
    vopono
    mitmproxy
    nftables
    nss
    netcat-openbsd
  ];

  security.pki.certificates = [ (builtins.readFile ./mitmproxy-ca-cert.pem) ];

  systemd.services.vopono = {
    description = "Vopono root daemon";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    path = with pkgs; [
      nftables
      iproute2
      wireguard-tools
      procps
      kmod
    ];
    serviceConfig = {
      ExecStart = "${pkgs.vopono}/bin/vopono daemon";
      Restart = "on-failure";
      RestartSec = "2s";
    };
  };
}
