{ config, ... }:
let
  c = config.lib.stylix.colors;
in
{
  wayland.windowManager.mango.settings = {
    # Gaps
    gap_inner_horizontal = 5;
    gap_inner_vertical = 5;
    gap_outer_horizontal = 10;
    gap_outer_vertical = 10;

    # Borders & Colors (MangoWM uses 0xRRGGBBAA)
    border_px = 0;
    no_border_when_single = 0;
    border_color = "0x${c.base02}ff";
    focus_color = "0x${c.base0D}ff";
    urgent_color = "0x${c.base08}ff";
    scratchpad_color = "0x${c.base0B}ff";

    # Opacity & Rounding
    focused_opacity = 1.0;
    unfocused_opacity = 0.8;
    border_radius = 4;

    # Shadows
    shadows = 1;
    shadow_only_floating = 0;
    shadows_size = 10;
    shadows_blur = 15;
    shadows_position_x = 0;
    shadows_position_y = 0;
    shadows_color = "0x${c.base00}ee";

    # Blur
    blur = 1;
    blur_optimized = 1;
    blur_params = {
      radius = 3;
      num_passes = 2;
      saturation = 1.17;
    };

    # Animations
    animations = 1;
    animation_type_open = "zoom";
    animation_type_close = "zoom";
    animation_duration_open = 450;
    animation_duration_close = 450;
    zoom_initial_ratio = 0.8;
    zoom_end_ratio = 0.8;
    animation_curve = {
      open = "0.05,0.9,0.1,1.05";
      close = "0.25,0.1,0.25,1.0";
    };
    layer_animations = 1;
    layer_rule = [ "animation_type_open:slide,animation_type_close:slide,layer_name:waybar" ];
  };
}
