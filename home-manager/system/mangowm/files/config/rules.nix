{ ... }:
{
  wayland.windowManager.mango.settings = {
    window_rule = [
      # Floating utilities (open on current tag)
      "is_floating:1,width:1280,height:910,app_id:nemo"
      "is_floating:1,width:1400,height:950,app_id:com.gabm.satty"
      "is_floating:1,width:560,height:260,app_id:rmpc-popup"
      "is_floating:1,width:1100,height:850,app_id:chrome-duck.ai__-Default"

      # Silent background routine apps (auto-started on Tags 4 & 5)
      # "tags:4,is_open_silent:1,app_id:vesktop"
      # "tags:5,is_open_silent:1,app_id:ytm-rs"
      # "tags:5,is_open_silent:1,app_id:Grayjay"
    ];
  };
}
