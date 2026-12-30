{
  lib,
  pkgs,
  ...
}:

{
  options.consts = {
    username = lib.mkOption {
      type = lib.types.str;
      default = "pc"; # For now, leave it as PC, until i find a way to programmatically create gpg keys
    };
    hostname = lib.mkOption {
      type = lib.types.str;
      default = "changeme-hostname";
    };
    userDescription = lib.mkOption {
      type = lib.types.str;
      default = "changeme-userdescription";
    };
    defaultShellPackage = lib.mkOption {
      type = lib.types.package;
      default = pkgs.zsh;
    };
    defaultEditor = lib.mkOption {
      type = lib.types.str;
      default = "zeditor";
    };
    editorFlags = lib.mkOption {
      type = lib.types.str;
      default = "-w";
    };
    browserExecutable = lib.mkOption {
      type = lib.types.str;
      default = "helium";
    };
    fontSerifCandidates = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "Adwaita Serif" ];
    };
    fontSansSerifCandidates = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "Adwaita Sans" ];
    };
    fontMonospaceCandidates = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "MonaspiceAr Nerd Font Mono" ];
    };
    fontEmojiCandidates = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "Noto Color Emoji" ];
    };
  };
}
