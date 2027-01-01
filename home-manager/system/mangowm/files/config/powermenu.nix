{ pkgs }:
{
  yuck = pkgs.writeText "powermenu.yuck" ''
    (defwindow powermenu
      :monitor 0
      :geometry (geometry :x "0px" :y "0px" :width "460px" :height "140px" :anchor "center")
      :stacking "overlay"
      :exclusive false
      :focusable true
      :namespace "waybar"
      (box :class "pm-container" :orientation "v" :space-evenly false :spacing 12
        (box :class "pm-header" :space-evenly false
          (label :class "pm-title" :halign "start" :hexpand true :text "Power Menu")
          (button :class "pm-close" :halign "end" :onclick "${pkgs.eww}/bin/eww close powermenu" ""))
        (box :class "pm-buttons" :orientation "h" :spacing 12 :space-evenly true
          (button :class "pm-btn lock"
                  :onclick "${pkgs.eww}/bin/eww close powermenu && ${pkgs.swaylock}/bin/swaylock -f &"
                  (box :orientation "v" :spacing 6
                    (label :class "pm-icon" :text "")
                    (label :class "pm-label" :text "Lock")))
          (button :class "pm-btn logout"
                  :onclick "${pkgs.eww}/bin/eww close powermenu && mmsg dispatch quit"
                  (box :orientation "v" :spacing 6
                    (label :class "pm-icon" :text "  ")
                    (label :class "pm-label" :text "Logout")))
          (button :class "pm-btn suspend"
                  :onclick "${pkgs.eww}/bin/eww close powermenu && systemctl suspend"
                  (box :orientation "v" :spacing 6
                    (label :class "pm-icon" :text "")
                    (label :class "pm-label" :text "Suspend")))
          (button :class "pm-btn reboot"
                  :onclick "${pkgs.eww}/bin/eww close powermenu && systemctl reboot"
                  (box :orientation "v" :spacing 6
                    (label :class "pm-icon" :text "")
                    (label :class "pm-label" :text "Reboot")))
          (button :class "pm-btn shutdown"
                  :onclick "${pkgs.eww}/bin/eww close powermenu && systemctl poweroff"
                  (box :orientation "v" :spacing 6
                    (label :class "pm-icon" :text "⏻")
                    (label :class "pm-label" :text "Poweroff"))))))
  '';

  scss = pkgs.writeText "powermenu.scss" ''
    .pm-container {
      background-color: rgba(36, 39, 58, 0.96);
      border: 2px solid #8aadf4;
      border-radius: 18px;
      padding: 16px 20px;
    }

    .pm-title {
      color: #cad3f5;
      font-size: 14px;
    }

    .pm-close {
      color: #6e738d;
      padding: 2px 6px;
      border-radius: 999px;
      &:hover {
        color: #ed8796;
        background-color: rgba(73, 77, 100, 0.6);
      }
    }

    .pm-btn {
      background-color: rgba(73, 77, 100, 0.65);
      border-radius: 14px;
      padding: 14px 8px;
      transition: all 150ms ease;

      &:hover {
        background-color: rgba(73, 77, 100, 0.95);
      }
    }

    .pm-icon {
      font-size: 22px;
    }

    .pm-label {
      font-size: 12px;
      color: #cad3f5;
    }

    .pm-btn.lock .pm-icon { color: #8aadf4; }
    .pm-btn.logout .pm-icon { color: #f5a97f; }
    .pm-btn.suspend .pm-icon { color: #c6a0f6; }
    .pm-btn.reboot .pm-icon { color: #eed49f; }
    .pm-btn.shutdown .pm-icon { color: #ed8796; }
  '';
}
