{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:

let
  browserExec = "${inputs.helium-browser.packages.${pkgs.stdenv.hostPlatform.system}.default}";
  editorExec = "${pkgs.zed-editor}";

  guiAskpass = pkgs.writeShellScript "mitmproxy-askpass" ''
    exec ${pkgs.zenity}/bin/zenity --password --title="mitmproxy — Sudo Password"
  '';

  # Forces sudo -A even when running inside a terminal (needed for the TUI)
  sudoAskpassWrapper = pkgs.writeShellScriptBin "sudo" ''
    exec /run/wrappers/bin/sudo -A "$@"
  '';

  mitmwebLocal = pkgs.writeShellScriptBin "mitmweb-local" ''
    export SUDO_ASKPASS="${guiAskpass}"
    exec ${pkgs.mitmproxy}/bin/mitmweb --set confdir=/var/lib/mitmproxy --mode local
  '';

  mitmproxyTuiLocal = pkgs.writeShellScriptBin "mitmproxy-tui-local" ''
    export PATH="${sudoAskpassWrapper}/bin:$PATH"
    export SUDO_ASKPASS="${guiAskpass}"
    exec ${pkgs.mitmproxy}/bin/mitmproxy --set confdir=/var/lib/mitmproxy --mode local
  '';
in
{
  home.packages = [
    mitmproxyTuiLocal
    mitmwebLocal
  ];

  xdg.desktopEntries.${config.consts.defaultEditor} = {
    name = "Zed Editor";
    genericName = "Text Editor";
    exec = "${editorExec}/bin/${config.consts.defaultEditor} ${config.consts.editorFlags}";
    categories = [
      "Office"
      "Development"
    ];
  };

  xdg.desktopEntries.nemo = {
    name = "Nemo";
    genericName = "File Manager";
    exec = "${pkgs.nemo}/bin/nemo";
    categories = [ "Office" ];
  };

  xdg.desktopEntries.mitmweb = {
    name = "Mitmproxy Web (Local Capture)";
    genericName = "HTTP/HTTPS Debugging Proxy (Web UI)";
    exec = "${mitmwebLocal}/bin/mitmweb-local";
    terminal = false;
    categories = [
      "Development"
      "Network"
    ];
  };

  xdg.desktopEntries.mitmproxy-tui = {
    name = "Mitmproxy TUI (Local Capture)";
    genericName = "HTTP/HTTPS Debugging Proxy (Terminal UI)";
    exec = "${mitmproxyTuiLocal}/bin/mitmproxy-tui-local";
    terminal = true;
    categories = [
      "Development"
      "Network"
    ];
  };
}
