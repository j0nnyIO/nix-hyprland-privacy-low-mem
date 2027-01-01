{
  config,
  pkgs,
  lib,
  ...
}:
let
  browser = config.consts.browserExecutable;
  editor = config.consts.defaultEditor;

  tags = [
    {
      id = 1;
      name = "Code";
      icon = "";
      layout = "scroller";
      apps = [
        "${editor}"
        "$TERMINAL"
      ];
      autostart = false;
    }
    {
      id = 2;
      name = "Web";
      icon = "";
      layout = "tile";
      apps = [ "${browser}" ];
      autostart = false;
    }
    {
      id = 3;
      name = "Media";
      icon = "";
      layout = "tile";
      apps = [
        "ytm-rs"
        "Grayjay"
      ];
      autostart = false;
    }
    {
      id = 4;
      name = "System";
      icon = "";
      layout = "tile";
      apps = [
        "$TERMINAL -e btop"
        "$TERMINAL -e mitmproxy-tui-local"
      ];
      autostart = false;
    }
  ];

  mkTagLauncher =
    tag:
    pkgs.writeShellScript "mango-launch-tag-${toString tag.id}" ''
      mmsg dispatch view,${toString tag.id},0
      ${lib.concatMapStringsSep "\nsleep 0.3\n" (cmd: "${cmd} &") tag.apps}
    '';

  routineTags = lib.filter (t: t.apps != [ ]) tags;

  routinePicker = pkgs.writeShellScript "mango-routine-picker" ''
    choice=$(printf "%s\n" ${
      lib.escapeShellArgs (map (t: t.name) routineTags)
    } | ${pkgs.fuzzel}/bin/fuzzel --dmenu -p "Start Routine: ")
    case "$choice" in
      ${lib.concatMapStringsSep "\n" (t: ''
        "${t.name}") ${mkTagLauncher t} ;;
      '') routineTags}
    esac
  '';

in
{
  wayland.windowManager.mango.settings = {
    tag_rule = map (t: "id:${toString t.id},no_hide:1,layout_name:${t.layout}") tags;
    exec_once = lib.flatten (map (t: t.apps) (lib.filter (t: t.autostart) tags));

    bind = [
      "SUPER+SHIFT,w,spawn,${routinePicker}"
    ]
    ++ lib.flatten (
      map (
        t:
        let
          idStr = toString t.id;
        in
        [
          "SUPER,${idStr},view,${idStr},0"
          "SUPER+SHIFT,${idStr},tag,${idStr},0"
          "SUPER+CTRL,${idStr},toggleview,${idStr}"
        ]
        ++ lib.optional (t.apps != [ ]) "SUPER+ALT,${idStr},spawn,${mkTagLauncher t}"
      ) tags
    );
  };

  programs.waybar.settings.mainBar = {
    "mango/layout" = {
      format = "[{symbol}]";
    };

    "mango/window" = {
      format = "{title}";
    };
  };
}
