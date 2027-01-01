{ pkgs, config, ... }: {
  stylix = {
    enable = true;
    base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-macchiato.yaml";
    override = {
    };
    polarity = "dark";
    fonts = {
      serif.name = builtins.head config.consts.fontSerifCandidates;
      sansSerif.name = builtins.head config.consts.fontSansSerifCandidates;
      monospace.name = builtins.head config.consts.fontMonospaceCandidates;
      emoji.name = builtins.head config.consts.fontEmojiCandidates;
    };
  };
}
