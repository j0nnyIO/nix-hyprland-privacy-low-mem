{ config, pkgs, ... }: {
  fonts = {
    packages = with pkgs; [
      nerd-fonts.monaspice
      adwaita-fonts
      noto-fonts-color-emoji
    ];
    fontconfig.defaultFonts = {
      monospace = config.consts.fontMonospaceCandidates;
      sansSerif = config.consts.fontSansSerifCandidates;
      serif = config.consts.fontSerifCandidates;
      emoji = config.consts.fontEmojiCandidates;
    };
  };
}
