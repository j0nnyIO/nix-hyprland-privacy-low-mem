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
        26541 # ytm-rs mobile sync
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
    vopono
    nftables
    nss
    netcat-openbsd
    (pkgs.symlinkJoin {
      name = "mitmproxy-wrapped";
      paths = [ pkgs.mitmproxy ];
      buildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/mitmproxy \
          --add-flags "--set confdir=/var/lib/mitmproxy"
      '';
    })
  ];

  # 1. Wrap mitmproxy so both `mitmproxy` and `sudo mitmproxy --mode local`
  #    use the same persistent directory (/var/lib/mitmproxy)

  # 2. Point OpenSSL, curl, Python, Go, Rust, and Node.js to the combined bundle
  environment.variables = {
    SSL_CERT_FILE = "/etc/ssl/certs/mitmproxy-bundle.crt";
    NIX_SSL_CERT_FILE = "/etc/ssl/certs/mitmproxy-bundle.crt";
    NODE_EXTRA_CA_CERTS = "/var/lib/mitmproxy/mitmproxy-ca-cert.pem";
    REQUESTS_CA_BUNDLE = "/etc/ssl/certs/mitmproxy-bundle.crt";
  };

  # 3. Systemd service: generates local CA on first boot, updates system bundle, and updates NSSDB
  systemd.services.mitmproxy-ca-trust = {
    description = "Generate and globally trust local mitmproxy CA certificate";
    wantedBy = [ "multi-user.target" ];
    after = [ "local-fs.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      CONFDIR="/var/lib/mitmproxy"
      USER_HOME="/home/${config.consts.username}"
      NSSDB="$USER_HOME/.pki/nssdb"
      BUNDLE="/etc/ssl/certs/mitmproxy-bundle.crt"

      mkdir -p "$CONFDIR"
      chmod 755 "$CONFDIR"

      # A. Generate a machine-specific CA headlessly if none exists yet
      if [ ! -f "$CONFDIR/mitmproxy-ca-cert.pem" ]; then
        ${pkgs.mitmproxy}/bin/mitmdump --set confdir="$CONFDIR" -p 0 &
        PID=$!
        while [ ! -f "$CONFDIR/mitmproxy-ca-cert.pem" ]; do sleep 0.2; done
        kill $PID || true
      fi

      # Ensure your user can read the private key when starting mitmproxy
      chown -R ${config.consts.username}:users "$CONFDIR"
      chmod 750 "$CONFDIR"
      chmod 600 "$CONFDIR/mitmproxy-ca.pem"
      chmod 644 "$CONFDIR/mitmproxy-ca-cert.pem"

      # B. Build the global CA bundle (NixOS default roots + local mitmproxy CA)
      mkdir -p /etc/ssl/certs
      cat /etc/ssl/certs/ca-certificates.crt "$CONFDIR/mitmproxy-ca-cert.pem" > "$BUNDLE.tmp"
      mv -f "$BUNDLE.tmp" "$BUNDLE"
      chmod 644 "$BUNDLE"

      # C. Inject the CA into user NSSDB (for Helium, Chrome, Chromium, Brave, Edge)
      mkdir -p "$NSSDB"
      chown -R ${config.consts.username}:users "$USER_HOME/.pki"

      if [ ! -f "$NSSDB/cert9.db" ]; then
        ${pkgs.su}/bin/su - ${config.consts.username} -c "${pkgs.nssTools}/bin/certutil -d sql:$NSSDB -N --empty-password"
      fi

      ${pkgs.su}/bin/su - ${config.consts.username} -c "${pkgs.nssTools}/bin/certutil -d sql:$NSSDB -D -n mitmproxy 2>/dev/null || true"
      ${pkgs.su}/bin/su - ${config.consts.username} -c "${pkgs.nssTools}/bin/certutil -d sql:$NSSDB -A -t 'C,,' -n mitmproxy -i $CONFDIR/mitmproxy-ca-cert.pem"
    '';
  };

}
