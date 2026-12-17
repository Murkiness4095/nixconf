{ inputs, ... }:
{
  flake.wrappers.umbriel =
    {
      config,
      wlib,
      pkgs,
      ...
    }:
    let
      umbriel = inputs.umbriel.packages.${pkgs.stdenv.hostPlatform.system}.default;

      niriBorderShader =
        name: color:
        pkgs.writeText "umbriel-niri-${name}-border.glsl" ''
          vec4 border(vec2 uv) {
            ${color}
            // Use the middle of the top edge to remove window opacity from the ring
            // while retaining its corner and edge coverage.
            float ringOpacity = umbriel_sample(vec2(0.5, umbriel_border_hole.y * 0.5)).a;
            float alpha = clamp(umbriel_sample(uv).a / max(ringOpacity, 0.001), 0.0, 1.0);
            return vec4(color * alpha, alpha);
          }
        '';

      annotateLastScreenshot = pkgs.writeShellScript "annotate-last-screenshot" ''
        set -eu

        types=$(${pkgs.wl-clipboard}/bin/wl-paste --list-types 2>/dev/null || true)
        case "''${types}" in
          *image/png*)
            image=$(${pkgs.coreutils}/bin/mktemp --suffix=.png)
            ${pkgs.wl-clipboard}/bin/wl-paste --type image/png > "$image"
            exec noctalia msg annotate "$image"
            ;;
        esac

        image=$(
          ${pkgs.findutils}/bin/find "''${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots" \
            -maxdepth 1 -type f \
            \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) \
            -printf '%T@ %p\n' 2>/dev/null \
            | ${pkgs.coreutils}/bin/sort -nr \
            | ${pkgs.coreutils}/bin/head -n1 \
            | ${pkgs.coreutils}/bin/cut -d' ' -f2-
        )

        if [ -z "$image" ] || [ ! -f "$image" ]; then
          ${pkgs.libnotify}/bin/notify-send "没有可批注的截图" "先按 Print 截图，再按 Super+Print"
          exit 1
        fi

        exec noctalia msg annotate "$image"
      '';
    in
    {
      imports = [
        wlib.modules.default
        wlib.modules.constructFiles
      ];

      config.package = umbriel;

      config.constructFiles."appearance.toml" = {
        relPath = "umbriel/appearance.toml";
        content = ''
          # ==============================================================================
          # Appearance
          # Blur uses a smaller radius than the built-in default.
          # https://docs.noctalia.dev/umbriel/appearance/
          [appearance]
          prefer_no_csd = true
          border_width = 6
          outer_border_width = 0

          [colors.border]
          focused = "#89DDFF"
          unfocused = "#505050"

          [effects]
          border = "niri-gradient"
          border_unfocused = true

          [effects.preset.niri-gradient]
          kind = "border"
          shader = "${niriBorderShader "focused" ''
            // CSS 45 degrees across the entire window border in logical pixels.
            float position = dot((uv - 0.5) * umbriel_size, vec2(1.0, -1.0));
            float t = clamp(0.5 + position / (umbriel_size.x + umbriel_size.y), 0.0, 1.0);
            vec3 blue = vec3(137.0, 221.0, 255.0) / 255.0;
            vec3 gold = vec3(255.0, 203.0, 107.0) / 255.0;
            vec3 color = mix(blue, gold, t);
          ''}"
          animated = false
          padding = 0

          [effects.preset.niri-unfocused]
          kind = "border"
          shader = "${niriBorderShader "unfocused" ''
            vec3 color = vec3(80.0 / 255.0);
          ''}"
          animated = false
          padding = 0

          [appearance.shadow]
          enabled = true
          softness = 20
          offset_x = -4
          offset_y = -4

          [colors]
          shadow = "#000000B3"

          [appearance.blur]
          enabled = true
          client_requests = false
          optimized = true
          passes = 3
          radius = 5
          noise = 0.02
          brightness = 0.9
          contrast = 0.9
          saturation = 1.1

          # Choose the background color shown if the lock screen takes too long to appear.
          # [colors]
          # backdrop = "#000000FF"
        '';
      };

      config.constructFiles."config.toml" = {
        relPath = "umbriel/config.toml";
        content = ''
          # Umbriel starting configuration
          #
          # Copy this file to ~/.config/umbriel/config.toml. Most changes apply when the
          # file is saved. Check edits with `umbriel validate`.
          #
          # Complete reference: https://docs.noctalia.dev/umbriel/
          #
          # Commented settings below are examples, not built-in defaults.

          # ==============================================================================
          # Includes

          # Optional split configuration
          # https://docs.noctalia.dev/umbriel/configuration/#include
          [include]
          files = [
            "appearance.toml",
            "general.toml",
            "input.toml",
            "keybinds.toml",
            "layout.toml",
            "outputs.toml",
            "overview.toml",
            "rules.toml",
          ]

          [include.optional]
          files = ["/etc/umbriel/host.toml"]
        '';
      };

      config.constructFiles."general.toml" = {
        relPath = "umbriel/general.toml";
        content = ''
          # ==============================================================================
          # General

          # Optional session examples. XWayland support is enabled by default.
          # https://docs.noctalia.dev/umbriel/configuration/#general
          # [general]
          # autostart = ["noctalia", "kitty"]
          # xwayland = false
        '';
      };

      config.constructFiles."input.toml" = {
        relPath = "umbriel/input.toml";
        content = ''
          # ==============================================================================
          # Input
          # Enable NumLock when a physical keyboard connects.
          # https://docs.noctalia.dev/umbriel/input/
          [input.keyboard]
          numlock_toggle = true

          [input.touchpad]
          tap = true
          natural_scroll = true

          [input.cursor]
          theme = "Adwaita"

          # Focus can follow the pointer across tiled, floating, and pinned windows.
          # [input.focus]
          # follows_mouse = true
        '';
      };

      config.constructFiles."keybinds.toml" = {
        relPath = "umbriel/keybinds.toml";
        content = ''
          # ==============================================================================
          # Keybinds
          # Defining this table replaces the built-in bind set, so every active bind that
          # should remain available is listed here.
          # Syntax: https://docs.noctalia.dev/umbriel/keybinds/
          # Actions: https://docs.noctalia.dev/umbriel/actions/
          [keybinds]

          # Applications and session
          "Mod+Shift+Slash" = "cheatsheet-toggle"
          # "Mod+Return" = { action = "spawn kitty", repeat = false }
          "Mod+T" = { action = "spawn kitty", repeat = false }
          # "Mod" = "spawn noctalia msg panel-toggle launcher"
          "Mod+D" = { action = "spawn fuzzel", repeat = false }
          "Mod+Q" = { action = "window-close", repeat = false }
          "Mod+Shift+E" = { action = "session-quit", repeat = false }
          "Ctrl+Alt+Delete" = { action = "session-quit", repeat = false }
          "Mod+Escape" = { action = "shortcuts-inhibit-toggle", allow_when_inhibited = true, repeat = false }
          "Mod+Shift+P" = { action = "dpms-off", repeat = false }
          "Super+Alt+L" = { action = "spawn noctalia msg session lock", repeat = false }
          "Super+Alt+S" = { action = "spawn sh -c \"pkill orca || exec orca\"", repeat = false }

          "XF86AudioRaiseVolume" = { action = "spawn wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1+", allow_when_locked = true }
          "XF86AudioLowerVolume" = { action = "spawn wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1-", allow_when_locked = true }
          "XF86AudioMute" = { action = "spawn wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", allow_when_locked = true }
          "XF86AudioMicMute" = { action = "spawn wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", allow_when_locked = true }
          "XF86MonBrightnessUp" = { action = "spawn brightnessctl --class=backlight set +10%", allow_when_locked = true }
          "XF86MonBrightnessDown" = { action = "spawn brightnessctl --class=backlight set 10%-", allow_when_locked = true }

          # Focus and movement
          "Mod+Left" = "window-focus-left"
          "Mod+Down" = "window-focus-down"
          "Mod+Up" = "window-focus-up"
          "Mod+Right" = "window-focus-right"
          "Mod+H" = "window-focus-left"
          "Mod+J" = "window-focus-down"
          "Mod+K" = "window-focus-up"
          "Mod+L" = "window-focus-right"
          "Mod+F1" = "window-focus-next"
          "Mod+Home" = "column-focus-first"
          "Mod+End" = "column-focus-last"
          "Mod+Ctrl+Home" = "column-move-to-first"
          "Mod+Ctrl+End" = "column-move-to-last"
          "Mod+Ctrl+Left" = "column-move-left"
          "Mod+Ctrl+H" = "column-move-left"
          "Mod+Shift+Left" = "output-focus-left"
          "Mod+Shift+H" = "output-focus-left"
          "Mod+Ctrl+Shift+Left" = "column-move-to-output-left"
          "Mod+Ctrl+Shift+H" = "column-move-to-output-left"
          "Mod+Ctrl+Down" = "window-move-down"
          "Mod+Ctrl+J" = "window-move-down"
          "Mod+Shift+Down" = "output-focus-down"
          "Mod+Shift+J" = "output-focus-down"
          "Mod+Ctrl+Shift+Down" = "column-move-to-output-down"
          "Mod+Ctrl+Shift+J" = "column-move-to-output-down"
          "Mod+Ctrl+Up" = "window-move-up"
          "Mod+Ctrl+K" = "window-move-up"
          "Mod+Shift+Up" = "output-focus-up"
          "Mod+Shift+K" = "output-focus-up"
          "Mod+Ctrl+Shift+Up" = "column-move-to-output-up"
          "Mod+Ctrl+Shift+K" = "column-move-to-output-up"
          "Mod+Ctrl+Right" = "column-move-right"
          "Mod+Ctrl+L" = "column-move-right"
          "Mod+Shift+Right" = "output-focus-right"
          "Mod+Shift+L" = "output-focus-right"
          "Mod+Ctrl+Shift+Right" = "column-move-to-output-right"
          "Mod+Ctrl+Shift+L" = "column-move-to-output-right"

          # Window state and layout
          # "Mod+T" = { action = "window-toggle-floating", repeat = false }
          "Mod+V" = { action = "window-toggle-floating", repeat = false }
          "Mod+Shift+V" = { action = "window-focus-switch-floating", repeat = false }
          "Mod+P" = { action = "window-toggle-pinned", repeat = false }
          "Mod+M" = { action = "window-toggle-maximize-to-edges", repeat = false }
          "Mod+Shift+F" = { action = "window-toggle-fullscreen", repeat = false }
          "Mod+F" = { action = "window-toggle-maximize", repeat = false }
          "Mod+R" = "window-cycle-primary-extent"
          "Mod+Shift+R" = "window-cycle-secondary-extent"
          "Mod+C" = "column-center"
          "Mod+W" = { action = "column-toggle-tabbed", repeat = false }
          "Mod+BracketLeft" = "window-consume-or-expel-left"
          "Mod+BracketRight" = "window-consume-or-expel-right"
          "Mod+Minus" = "window-modify-primary-extent -0.1"
          "Mod+Equal" = "window-modify-primary-extent 0.1"
          "Mod+Shift+Minus" = "window-modify-secondary-extent -0.1"
          "Mod+Shift+Equal" = "window-modify-secondary-extent 0.1"
          "Mod+Comma" = "window-consume-from-right"
          "Mod+Period" = "window-consume-or-expel-right"
          "Mod+Shift+WheelUp" = "window-focus-left"
          "Mod+Shift+WheelDown" = "window-focus-right"
          "Mod+Ctrl+Shift+WheelUp" = "column-move-left"
          "Mod+Ctrl+Shift+WheelDown" = "column-move-right"
          "Mod+WheelLeft" = "window-focus-left"
          "Mod+WheelRight" = "window-focus-right"
          "Mod+Ctrl+WheelLeft" = "column-move-left"
          "Mod+Ctrl+WheelRight" = "column-move-right"
          "Mod+O" = { action = "overview-toggle", repeat = false }

          # Workspaces
          "Mod+Page_Down" = "workspace-next"
          "Mod+Page_Up" = "workspace-previous"
          "Mod+U" = "workspace-next"
          "Mod+I" = "workspace-previous"
          "Mod+Ctrl+Page_Down" = "column-move-to-workspace-next"
          "Mod+Ctrl+Page_Up" = "column-move-to-workspace-previous"
          "Mod+Ctrl+U" = "column-move-to-workspace-next"
          "Mod+Ctrl+I" = "column-move-to-workspace-previous"
          "Mod+Shift+Page_Down" = "workspace-move-down"
          "Mod+Shift+Page_Up" = "workspace-move-up"
          "Mod+Shift+U" = "workspace-move-down"
          "Mod+Shift+I" = "workspace-move-up"
          "Mod+WheelDown" = { action = "workspace-next", cooldown_ms = 150 }
          "Mod+WheelUp" = { action = "workspace-previous", cooldown_ms = 150 }
          "Mod+Ctrl+WheelDown" = { action = "column-move-to-workspace-next", cooldown_ms = 150 }
          "Mod+Ctrl+WheelUp" = { action = "column-move-to-workspace-previous", cooldown_ms = 150 }
          "Mod+1" = "workspace-switch 1"
          "Mod+2" = "workspace-switch 2"
          "Mod+3" = "workspace-switch 3"
          "Mod+4" = "workspace-switch 4"
          "Mod+5" = "workspace-switch 5"
          "Mod+6" = "workspace-switch 6"
          "Mod+7" = "workspace-switch 7"
          "Mod+8" = "workspace-switch 8"
          "Mod+9" = "workspace-switch 9"
          "Mod+Ctrl+1" = "column-move-to-workspace 1"
          "Mod+Ctrl+2" = "column-move-to-workspace 2"
          "Mod+Ctrl+3" = "column-move-to-workspace 3"
          "Mod+Ctrl+4" = "column-move-to-workspace 4"
          "Mod+Ctrl+5" = "column-move-to-workspace 5"
          "Mod+Ctrl+6" = "column-move-to-workspace 6"
          "Mod+Ctrl+7" = "column-move-to-workspace 7"
          "Mod+Ctrl+8" = "column-move-to-workspace 8"
          "Mod+Ctrl+9" = "column-move-to-workspace 9"

          # Scratchpad
          "Mod+Shift+Space" = { action = "window-move-to-scratchpad", repeat = false }
          "Mod+Space" = "scratchpad-toggle"
          "Mod+Ctrl+Space" = { action = "window-restore-from-scratchpad", repeat = false }
          "Mod+Tab" = "scratchpad-focus-next"

          # screenshot
          # 区域截图
          "Print" = "spawn noctalia msg screenshot-region"

          # 当前显示器截图
          "Ctrl+Print" = "spawn noctalia msg screenshot-fullscreen"

          # 当前窗口截图
          "Alt+Print" = "spawn noctalia msg screenshot-window"

          # 长截图：打开 Shotori 后按 Ctrl+L
          "Shift+Print" = "spawn shotori"

          # 截图并进入 Noctalia 标注器
          "Super+Print" = "spawn ${annotateLastScreenshot}"
        '';
      };

      config.constructFiles."layout.toml" = {
        relPath = "umbriel/layout.toml";
        content = ''
          # ==============================================================================
          # Layout
          # New scrolling-layout windows start at half the output width. Without this
          # setting, each application chooses its starting width. Stacked columns retain
          # their most recently focused row when focus leaves and later returns.
          # https://docs.noctalia.dev/umbriel/layout/
          [layout]
          gap = 16
          extent_presets = [0.33333, 0.5, 0.66667]

          [layout.scrolling]
          center_focused = "never"
          center_underfull_strip = false
          default_extent_fraction = 0.5
        '';
      };

      config.constructFiles."outputs.toml" = {
        relPath = "umbriel/outputs.toml";
        content = ''
          # ==============================================================================
          # Outputs

          # Outputs are machine-specific. Run `umbriel outputs` to find names and modes.
          # https://docs.noctalia.dev/umbriel/outputs/

          # 笔记本内置显示器 (Chimei Innolux 2.5K 165Hz)
          [output.eDP-1]
          enabled = false
          # mode = "2560x1440@144"
          mode = "2560x1440@165.003"
          position = [0, 0]
          scale = 1.5
          vrr = "fullscreen"
          hdr = "auto"

          # 外接 KTC 显示器 (1080p 120Hz)
          [output.HDMI-A-1]
          enabled = true
          mode = "1920x1080@120"
          position = [0, 0]
          scale = 1.0
          vrr = "fullscreen"
          hdr = "auto"

          # KTC Technology Group H27T22S-3 Pro (2K 144Hz)
          # [output.HDMI-A-1]
          # enabled = true
          # mode = "2560x1440@144.002"
          # position = [0, 0]
          # scale = 1.25
          # vrr = "fullscreen"
          # hdr = "auto"
        '';
      };

      config.constructFiles."overview.toml" = {
        relPath = "umbriel/overview.toml";
        content = ''
          # ==============================================================================
          # Overview
          # Overview: https://docs.noctalia.dev/umbriel/workspaces-overview/
          # Animation: https://docs.noctalia.dev/umbriel/animation/
          [overview]
          shortcuts = false

          [animation]
          # Umbriel's 250 ms default slowed by Niri's factor of 1.15.
          duration_ms = 288

          # The top-left hot corner opens the overview after a short delay.
          [hot_corners.top_left]
          enabled = true
          delay_ms = 500
          action = "overview-open"
        '';
      };

      config.constructFiles."rules.toml" = {
        relPath = "umbriel/rules.toml";
        content = ''
          # ==============================================================================
          # Window rules
          # Rules combine in order, with later values overriding earlier ones.
          # https://docs.noctalia.dev/umbriel/window-rules/

          [[window_rule]]
          match.app_id = "^dev.noctalia.Noctalia$"
          default_floating = true
          default_floating_size_px = { width = 1020, height = 900 }

          [[window_rule]]
          match.app_id = "^dev.noctalia.UmbrielSharePicker$"
          default_floating = true
          default_floating_size_px = { width = 800, height = 600 }

          [[window_rule]]
          match.app_id = "^(org[.]keepassxc[.]KeePassXC|org[.]gnome[.]World[.]Secrets)$"
          block_capture = true

          [[window_rule]]
          match.app_id = "^(firefox|librewolf)$"
          match.title = "^(Picture-in-Picture|画中画)$"
          default_floating = true
          default_maximize = false
          default_position = { x = 20, y = 20, anchor = "bottom_right" }

          [[window_rule]]
          match.title = "^notificationtoasts_.+_desktop"
          default_position = { x = 0, y = 0, anchor = "bottom_right" }
          default_focused = false
          default_pinned = true

          # Give scratchpad windows their own border colors.
          # [[window_rule]]
          # match.is_scratchpad = true
          # border_color_focused = "#E5C07BFF"
          # border_color_unfocused = "#5C4A2AFF"

          # Leave an application that draws its own corners and shadow undecorated.
          # [[window_rule]]
          # match.app_id = "^org[.]gnome[.]TextEditor$"
          # border_width = 0
          # corner_radius = 0
          # shadow = false

          # ============================================================
          # 全局：所有窗口半透明，默认不模糊
          # ============================================================

          [[window_rule]]
          opacity = 0.85
          blur = false
          corner_radius = 12

          [[window_rule]]
          match.is_focused = false
          border_effect = "niri-unfocused"

          # ============================================================
          # 聚焦窗口：保持半透明 + 背景毛玻璃
          # ============================================================

          [[window_rule]]
          match.is_focused = true
          blur = true
          blur_optimized = false


          # ============================================================
          # 特定应用：更透明
          # ============================================================

          [[window_rule]]
          match.app_id = "^(code|codium|antigravity|kitty|Alacritty|dev[.]zed[.]Zed)$"
          opacity = 0.82


          # ============================================================
          # Noctalia layer：不参与窗口毛玻璃
          # ============================================================

          [[layer_rule]]
          match.namespace = "^noctalia.*"
          blur = false

        '';
      };

      config.runShell = [
        ''mkdir -p "$HOME/.config/umbriel"''
        ''cp -f ${config.constructFiles."appearance.toml".path} "$HOME/.config/umbriel/appearance.toml"''
        ''mkdir -p "$HOME/.config/umbriel"''
        ''cp -f ${config.constructFiles."config.toml".path} "$HOME/.config/umbriel/config.toml"''
        ''mkdir -p "$HOME/.config/umbriel"''
        ''cp -f ${config.constructFiles."general.toml".path} "$HOME/.config/umbriel/general.toml"''
        ''mkdir -p "$HOME/.config/umbriel"''
        ''cp -f ${config.constructFiles."input.toml".path} "$HOME/.config/umbriel/input.toml"''
        ''mkdir -p "$HOME/.config/umbriel"''
        ''cp -f ${config.constructFiles."keybinds.toml".path} "$HOME/.config/umbriel/keybinds.toml"''
        ''mkdir -p "$HOME/.config/umbriel"''
        ''cp -f ${config.constructFiles."layout.toml".path} "$HOME/.config/umbriel/layout.toml"''
        ''mkdir -p "$HOME/.config/umbriel"''
        ''cp -f ${config.constructFiles."outputs.toml".path} "$HOME/.config/umbriel/outputs.toml"''
        ''mkdir -p "$HOME/.config/umbriel"''
        ''cp -f ${config.constructFiles."overview.toml".path} "$HOME/.config/umbriel/overview.toml"''
        ''mkdir -p "$HOME/.config/umbriel"''
        ''cp -f ${config.constructFiles."rules.toml".path} "$HOME/.config/umbriel/rules.toml"''
      ];
      config.passthru.providedSessions = umbriel.passthru.providedSessions;
    };

  perSystem = { pkgs, ... }: {
    wrappers.control_type = "exclude";
  };

}
