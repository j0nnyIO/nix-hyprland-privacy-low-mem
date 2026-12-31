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
        "9.9.9.9"
      ];
      Domains = [ "~." ];
    };
  };

  networking = {
    dhcpcd.enable = false;
    # wireless.interfaces = [ "wlp8s0" ];
    networkmanager = {
      enable = true;
      dns = "systemd-resolved";
      ensureProfiles = {
        profiles = {
          "Ethernet" = {
            connection = {
              id = "Ethernet";
              type = "ethernet";
              interface-name = "enp0s1";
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
    };
    wireguard.enable = true;
  };
  environment.systemPackages = with pkgs; [
    wireguard-tools
    # vopono
    # mitmproxy
    nftables
    nss
    netcat-openbsd
  ];

  # security.pki.certificates = [ (builtins.readFile ./mitmproxy-ca-cert.pem) ];

}
