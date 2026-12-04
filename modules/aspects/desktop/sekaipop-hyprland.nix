# Declarative, Home Manager-owned translation of SekaiPop's bundled
# ~/.config/hypr Lua config (hypr/hyprland.lua + hypr/hyprland/*.lua).
#
# services.sekaipop.hyprland.enable = false (see sekai-pop-shell.nix), so the
# package no longer links its own ~/.config/hypr tree. This module replaces it
# with Home Manager's generated hyprland.lua plus the one runtime file the
# shell still needs (hypridle.conf).
let
  feature = "sekaipop-hyprland";
in
{
  inputs,
  lib,
  den,
  ...
}:
let
  # Raw Lua expressions, rendered by Home Manager's lua generator as-is.
  toLua = lib.generators.mkLuaInline;

  # `qs -c sekaipop ipc call ...` (variables.lua's QS_IPC).
  ipc = "qs -c sekaipop ipc call ";

  # hl.bind(keys, dispatcher, options). `action` is already a raw Lua
  # expression produced by `toLua`, so it must not be wrapped a second time.
  bind = keys: action: opts: {
    _args = [
      keys
      action
    ]
    ++ lib.optionals (opts != null) [ opts ];
  };
  execBind =
    keys: cmd: opts:
    bind keys (toLua ''hl.dsp.exec_cmd("${cmd}")'') opts;
  shellBind =
    keys: call: desc: more:
    execBind keys "${ipc}${call}" {
      description = (if more then "Shell (more): " else "Shell: ") + desc;
    };
  win =
    keys: dispatcher: desc:
    bind keys (toLua dispatcher) { description = "Windows: " + desc; };

  # hl.window_rule({ match = {...}, ... })
  wr = match: opts: { inherit match; } // opts;
  lr =
    name: namespace: opts:
    {
      inherit name;
      match = { inherit namespace; };
    }
    // opts;

  # "send/focus workspace N" style binds (keybinds.lua loops 1..10).
  digits = map toString (lib.range 1 9) ++ [ "0" ];
in
{
  den.aspects.${feature}.homeManager =
    {
      config,
      pkgs,
      ...
    }:
    {
      # Keep the compositor session (UWSM, xwayland, portal, package) provided
      # by the base hyprland aspect, but HM-side only: the NixOS side is
      # already imported explicitly by hosts/nitro.nix.
      imports = [ (import ../../_lib/aspect-class.nix "homeManager" den.aspects.hyprland) ];

      # SekaiPop is its own polkit agent (PolkitService.qml). A second agent
      # would grab the same polkit authority and pop competing dialogs.
      services.hyprpolkitagent.enable = lib.mkForce false;

      # Stylix's Hyprland target writes the same settings.config.* keys (border
      # colours, shadow colour, background) that SekaiPop's Settings UI owns.
      stylix.targets.hyprland.enable = lib.mkForce false;

      wayland.windowManager.hyprland = {
        configType = "lua";

        settings = {
          # ---- variables.lua ------------------------------------------------
          # `_var` entries render as `local NAME = ...` in *sorted key* order,
          # before any hl.* call. Lua locals are only visible after their
          # declaration, so the keys carry numeric sort prefixes while `name`
          # sets the actual Lua identifier (variables.lua's names).
          "01_qsConfig" = {
            name = "qsConfig";
            _var = "sekaipop";
          };
          "02_QS" = {
            name = "QS";
            _var = toLua ''"qs -c " .. qsConfig'';
          };
          "03_QS_IPC" = {
            name = "QS_IPC";
            _var = toLua ''QS .. " ipc call "'';
          };
          "04_firstAvailable" = {
            name = "_firstAvailable";
            _var = toLua ''
              function(names)
                local script = ""
                for _, name in ipairs(names) do
                  script = script .. "command -v " .. name .. " >/dev/null 2>&1 && { echo " .. name .. "; break; }; "
                end
                local handle = io.popen("sh -c '" .. script .. "' 2>/dev/null")
                if not handle then return nil end
                local found = handle:read("*l")
                handle:close()
                if found and found ~= "" then return found end
                return nil
              end
            '';
          };
          "10_cursorSize" = {
            name = "cursorSize";
            _var = 24;
          };
          "11_cursorTheme" = {
            name = "cursorTheme";
            _var = "Bibata-Modern-Classic";
          };
          "12_terminal" = {
            name = "terminal";
            _var = toLua ''(_firstAvailable({ "kitty", "foot", "alacritty", "wezterm", "ghostty", "konsole", "kgx", "xterm" }) or "kitty")'';
          };
          "13_fileManager" = {
            name = "fileManager";
            _var = toLua ''(_firstAvailable({ "dolphin", "nautilus", "nemo", "thunar" }) or "dolphin")'';
          };
          "14_browser" = {
            name = "browser";
            # The twilight Zen package installs `zen-twilight`, not `zen-browser`
            # or `zen` -- put the real executable first so the browser bind opens
            # Zen on jakku@nitro. Remaining names are generic fallbacks.
            _var = toLua ''(_firstAvailable({ "zen-twilight", "zen-browser", "google-chrome-stable", "firefox", "brave", "chromium", "microsoft-edge-stable", "opera", "librewolf" }) or "firefox")'';
          };
          "15_codeEditor" = {
            name = "codeEditor";
            _var = toLua ''(_firstAvailable({ "windsurf", "antigravity", "code", "codium", "cursor", "zed", "zeditor", "kate", "gnome-text-editor", "emacs" }) or "zed")'';
          };
          "16_officeSoftware" = {
            name = "officeSoftware";
            _var = toLua ''(_firstAvailable({ "wps", "onlyoffice-desktopeditors", "libreoffice" }) or "libreoffice")'';
          };
          "17_textEditor" = {
            name = "textEditor";
            _var = toLua ''(_firstAvailable({ "kate", "gnome-text-editor", "emacs" }) or "kate")'';
          };
          "18_volumeMixer" = {
            name = "volumeMixer";
            _var = toLua ''(_firstAvailable({ "pavucontrol-qt", "pavucontrol" }) or "pavucontrol")'';
          };
          "19_taskManager" = {
            name = "taskManager";
            _var = toLua ''(_firstAvailable({ "gnome-system-monitor", "btop", "htop" }) or "btop")'';
          };

          # ---- env.lua ------------------------------------------------------
          # NOTE: QT_QPA_PLATFORMTHEME stays qt5ct; the package's env.lua set
          # "kde", which conflicted with the host's Stylix/Qt setup.
          env = [
            {
              _args = [
                "ELECTRON_OZONE_PLATFORM_HINT"
                "auto"
              ];
            }
            {
              _args = [
                "XDG_DATA_DIRS"
                (toLua ''os.getenv("HOME") .. "/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:/usr/local/share:/usr/share:" .. (os.getenv("XDG_DATA_DIRS") or "")'')
              ];
            }
            {
              _args = [
                "QT_QPA_PLATFORM"
                "wayland;xcb"
              ];
            }
            {
              _args = [
                "QT_QPA_PLATFORMTHEME"
                "qt5ct"
              ];
            }
            {
              _args = [
                "XDG_MENU_PREFIX"
                "plasma-"
              ];
            }
            {
              _args = [
                "TERMINAL"
                (toLua "terminal")
              ];
            }
            {
              _args = [
                "qsConfig"
                (toLua "qsConfig")
              ];
            }
          ];

          # ---- general.lua: monitor, gestures and hl.config -----------------
          monitor = [
            {
              output = "";
              mode = "preferred";
              position = "auto";
              scale = 1;
            }
          ];

          gesture = [
            {
              fingers = 3;
              direction = "swipe";
              action = "move";
            }
            {
              fingers = 3;
              direction = "pinch";
              action = "fullscreen";
            }
            {
              fingers = 4;
              direction = "horizontal";
              action = "workspace";
            }
            # hl.gesture's `action` must be a string (dispatcher name) or a Lua
            # function -- an `hl.dsp.*` Dispatcher object is neither. The
            # original general.lua wraps the IPC call in a callback; do the
            # same so Hyprland actually registers these two gestures.
            {
              fingers = 4;
              direction = "up";
              action = toLua ''function() hl.dispatch(hl.dsp.exec_cmd("${ipc}overview toggle")) end'';
            }
            {
              fingers = 4;
              direction = "down";
              action = toLua ''function() hl.dispatch(hl.dsp.exec_cmd("${ipc}overview toggle")) end'';
            }
          ];

          config = {
            gestures = {
              workspace_swipe_distance = 700;
              workspace_swipe_cancel_ratio = 0.2;
              workspace_swipe_min_speed_to_force = 5;
              workspace_swipe_direction_lock = true;
              workspace_swipe_direction_lock_threshold = 10;
              workspace_swipe_create_new = true;
            };
            general = {
              gaps_in = 4;
              gaps_out = 5;
              gaps_workspaces = 50;
              border_size = 1;
              col = {
                active_border = "rgba(00FEEEEE)";
                inactive_border = "rgba(00757BCC)";
              };
              resize_on_border = true;
              no_focus_fallback = true;
              allow_tearing = true;
              snap = {
                enabled = true;
                window_gap = 4;
                monitor_gap = 5;
                respect_gaps = true;
              };
            };
            decoration = {
              rounding_power = 2.5;
              rounding = 22;
              blur = {
                enabled = true;
                xray = true;
                special = false;
                new_optimizations = true;
                size = 1;
                passes = 3;
                brightness = 1;
                noise = 0.05;
                contrast = 0.89;
                vibrancy = 0.5;
                vibrancy_darkness = 0.5;
                popups = false;
                popups_ignorealpha = 0.6;
                input_methods = true;
                input_methods_ignorealpha = 0.8;
              };
              shadow = {
                enabled = true;
                range = 24;
                offset = [
                  0
                  4
                ];
                render_power = 3;
                color = "rgba(0000005a)";
              };
              dim_inactive = true;
              dim_strength = 0.05;
              dim_special = 0.2;
            };
            animations = {
              enabled = true;
            };
            dwindle = {
              preserve_split = true;
              smart_split = false;
              smart_resizing = false;
            };
            input = {
              # Latin American layout (matches the repo's previous nightmare/hyprland
              # config). SekaiPop's shipped general.lua defaulted to "us"; the
              # declarative value here is the startup layout. Only the shell's
              # Settings > Hyprland page can override it at runtime via IPC.
              kb_layout = "latam";
              numlock_by_default = true;
              repeat_delay = 250;
              repeat_rate = 35;
              follow_mouse = 1;
              off_window_axis_events = 2;
              touchpad = {
                natural_scroll = false;
                disable_while_typing = true;
                clickfinger_behavior = false;
                scroll_factor = 0.7;
              };
            };
            misc = {
              disable_hyprland_logo = true;
              disable_splash_rendering = true;
              vrr = 0;
              mouse_move_enables_dpms = true;
              key_press_enables_dpms = true;
              animate_manual_resizes = false;
              animate_mouse_windowdragging = false;
              enable_swallow = false;
              swallow_regex = "(foot|kitty|alacritty|Alacritty)";
              on_focus_under_fullscreen = 2;
              allow_session_lock_restore = true;
              session_lock_xray = true;
              initial_workspace_tracking = false;
              focus_on_activate = false;
              background_color = "rgba(131412FF)";
            };
            binds = {
              scroll_event_delay = 0;
              hide_special_on_workspace_change = true;
            };
            cursor = {
              zoom_factor = 1;
              zoom_rigid = false;
              zoom_disable_aa = true;
              hotspot_padding = 1;
            };
            xwayland = {
              force_zero_scaling = true;
            };
          };

          # ---- general.lua: curves ------------------------------------------
          curve = [
            {
              _args = [
                "expressiveFastSpatial"
                {
                  type = "bezier";
                  points = [
                    [
                      0.42
                      1.67
                    ]
                    [
                      0.21
                      0.9
                    ]
                  ];
                }
              ];
            }
            {
              _args = [
                "expressiveSlowSpatial"
                {
                  type = "bezier";
                  points = [
                    [
                      0.39
                      1.29
                    ]
                    [
                      0.35
                      0.98
                    ]
                  ];
                }
              ];
            }
            {
              _args = [
                "expressiveDefaultSpatial"
                {
                  type = "bezier";
                  points = [
                    [
                      0.38
                      1.21
                    ]
                    [
                      0.22
                      1.0
                    ]
                  ];
                }
              ];
            }
            {
              _args = [
                "emphasizedDecel"
                {
                  type = "bezier";
                  points = [
                    [
                      0.05
                      0.7
                    ]
                    [
                      0.1
                      1
                    ]
                  ];
                }
              ];
            }
            {
              _args = [
                "emphasizedAccel"
                {
                  type = "bezier";
                  points = [
                    [
                      0.3
                      0
                    ]
                    [
                      0.8
                      0.15
                    ]
                  ];
                }
              ];
            }
            {
              _args = [
                "standardDecel"
                {
                  type = "bezier";
                  points = [
                    [
                      0
                      0
                    ]
                    [
                      0
                      1
                    ]
                  ];
                }
              ];
            }
            {
              _args = [
                "menu_decel"
                {
                  type = "bezier";
                  points = [
                    [
                      0.1
                      1
                    ]
                    [
                      0
                      1
                    ]
                  ];
                }
              ];
            }
            {
              _args = [
                "menu_accel"
                {
                  type = "bezier";
                  points = [
                    [
                      0.52
                      0.03
                    ]
                    [
                      0.72
                      0.08
                    ]
                  ];
                }
              ];
            }
            {
              _args = [
                "stall"
                {
                  type = "bezier";
                  points = [
                    [
                      1
                      (-0.1)
                    ]
                    [
                      0.7
                      0.85
                    ]
                  ];
                }
              ];
            }
          ];

          # ---- general.lua: animations --------------------------------------
          animation = [
            {
              leaf = "windowsIn";
              enabled = true;
              speed = 3;
              bezier = "emphasizedDecel";
              style = "popin 80%";
            }
            {
              leaf = "fadeIn";
              enabled = true;
              speed = 3;
              bezier = "emphasizedDecel";
            }
            {
              leaf = "windowsOut";
              enabled = true;
              speed = 2;
              bezier = "emphasizedDecel";
              style = "popin 90%";
            }
            {
              leaf = "fadeOut";
              enabled = true;
              speed = 2;
              bezier = "emphasizedDecel";
            }
            {
              leaf = "windowsMove";
              enabled = true;
              speed = 3;
              bezier = "emphasizedDecel";
              style = "slide";
            }
            {
              leaf = "border";
              enabled = true;
              speed = 10;
              bezier = "emphasizedDecel";
            }
            {
              leaf = "layersIn";
              enabled = true;
              speed = 2.7;
              bezier = "emphasizedDecel";
              style = "popin 93%";
            }
            {
              leaf = "layersOut";
              enabled = true;
              speed = 2.4;
              bezier = "menu_accel";
              style = "popin 94%";
            }
            {
              leaf = "fadeLayersIn";
              enabled = true;
              speed = 0.5;
              bezier = "menu_decel";
            }
            {
              leaf = "fadeLayersOut";
              enabled = true;
              speed = 2.7;
              bezier = "stall";
            }
            {
              leaf = "workspaces";
              enabled = true;
              speed = 7;
              bezier = "menu_decel";
              style = "slide";
            }
            {
              leaf = "specialWorkspaceIn";
              enabled = true;
              speed = 2.8;
              bezier = "emphasizedDecel";
              style = "slidevert";
            }
            {
              leaf = "specialWorkspaceOut";
              enabled = true;
              speed = 1.2;
              bezier = "emphasizedAccel";
              style = "slidevert";
            }
            {
              leaf = "zoomFactor";
              enabled = true;
              speed = 3;
              bezier = "standardDecel";
            }
          ];

          # ---- rules.lua -----------------------------------------------------
          window_rule = [
            (wr {
              class = "^()$";
              title = "^()$";
            } { no_blur = true; })
            (wr { title = "^(Open File)(.*)$"; } { center = true; })
            (wr { title = "^(Open File)(.*)$"; } { float = true; })
            (wr { title = "^(Select a File)(.*)$"; } { center = true; })
            (wr { title = "^(Select a File)(.*)$"; } { float = true; })
            (wr { title = "^(Choose wallpaper)(.*)$"; } { center = true; })
            (wr { title = "^(Choose wallpaper)(.*)$"; } { float = true; })
            (wr { title = "^(Choose wallpaper)(.*)$"; } {
              size = [
                "(monitor_w*0.60)"
                "(monitor_h*0.65)"
              ];
            })
            (wr { title = "^(Choose your (avatar|banner))$"; } { center = true; })
            (wr { title = "^(Choose your (avatar|banner))$"; } { float = true; })
            (wr { title = "^(Choose your (avatar|banner))$"; } {
              size = [
                "(monitor_w*0.60)"
                "(monitor_h*0.65)"
              ];
            })
            (wr { title = "^(Open Folder)(.*)$"; } { center = true; })
            (wr { title = "^(Open Folder)(.*)$"; } { float = true; })
            (wr { title = "^(Select the mod file to import)(.*)$"; } { center = true; })
            (wr { title = "^(Select the mod file to import)(.*)$"; } { float = true; })
            (wr { title = "^(Save As)(.*)$"; } { center = true; })
            (wr { title = "^(Save As)(.*)$"; } { float = true; })
            (wr { title = "^(Library)(.*)$"; } { center = true; })
            (wr { title = "^(Library)(.*)$"; } { float = true; })
            (wr { title = "^(File Upload)(.*)$"; } { center = true; })
            (wr { title = "^(File Upload)(.*)$"; } { float = true; })
            (wr { title = "^(.*)(wants to save)$"; } { center = true; })
            (wr { title = "^(.*)(wants to save)$"; } { float = true; })
            (wr { title = "^(.*)(wants to open)$"; } { center = true; })
            (wr { title = "^(.*)(wants to open)$"; } { float = true; })
            (wr { class = "^(blueberry\\.py)$"; } { float = true; })
            (wr { class = "^(guifetch)$"; } { float = true; })
            (wr { class = "^(pavucontrol)$"; } { float = true; })
            (wr { class = "^(pavucontrol)$"; } {
              size = [
                "(monitor_w*0.45)"
                "(monitor_h*0.45)"
              ];
            })
            (wr { class = "^(pavucontrol)$"; } { center = true; })
            (wr { class = "^(org.pulseaudio.pavucontrol)$"; } { float = true; })
            (wr { class = "^(org.pulseaudio.pavucontrol)$"; } {
              size = [
                "(monitor_w*0.45)"
                "(monitor_h*0.45)"
              ];
            })
            (wr { class = "^(org.pulseaudio.pavucontrol)$"; } { center = true; })
            (wr { class = "^(nm-connection-editor)$"; } { float = true; })
            (wr { class = "^(nm-connection-editor)$"; } {
              size = [
                "(monitor_w*0.45)"
                "(monitor_h*0.45)"
              ];
            })
            (wr { class = "^(nm-connection-editor)$"; } { center = true; })
            (wr { class = ".*plasmawindowed.*"; } { float = true; })
            (wr { class = "kcm_.*"; } { float = true; })
            (wr { class = ".*bluedevilwizard"; } { float = true; })
            (wr { title = ".*Welcome"; } { float = true; })
            (wr { class = "org.freedesktop.impl.portal.desktop.kde"; } { float = true; })
            (wr { class = "org.freedesktop.impl.portal.desktop.kde"; } {
              size = [
                "(monitor_w*0.60)"
                "(monitor_h*0.65)"
              ];
            })
            (wr { class = "^(Zotero)$"; } { float = true; })
            (wr { class = "^(Zotero)$"; } {
              size = [
                "(monitor_w*0.45)"
                "(monitor_h*0.45)"
              ];
            })
            (wr { class = "^(plasma-changeicons)$"; } { float = true; })
            (wr { class = "^(plasma-changeicons)$"; } { no_initial_focus = true; })
            (wr { class = "^(plasma-changeicons)$"; } {
              move = [
                999999
                999999
              ];
            })
            (wr { title = "^(Copying — Dolphin)$"; } {
              move = [
                40
                80
              ];
            })
            (wr { class = ".*"; } { suppress_event = "maximize"; })
            (wr { class = "^dev\\.warp\\.Warp$"; } { tile = true; })
            (wr { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$"; } { float = true; })
            (wr { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$"; } { keep_aspect_ratio = true; })
            (wr { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$"; } {
              move = [
                "(monitor_w*0.73)"
                "(monitor_h*0.72)"
              ];
            })
            (wr { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$"; } {
              size = [
                "(monitor_w*0.25)"
                "(monitor_h*0.25)"
              ];
            })
            (wr { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$"; } { pin = true; })
            (wr { title = ".*is sharing (a window|your screen).*"; } { float = true; })
            (wr { title = ".*is sharing (a window|your screen).*"; } { pin = true; })
            (wr { title = ".*is sharing (a window|your screen).*"; } {
              move = [
                "(monitor_w*.5-window_w*.5)"
                "(monitor_h-window_h-12)"
              ];
            })
            (wr { pin = 1; } { border_color = "rgba(c2c9b4AA) rgba(c2c9b477)"; })
            (wr { title = ".*\\.exe"; } { immediate = true; })
            (wr { title = ".*minecraft.*"; } { immediate = true; })
            (wr { class = "^(steam_app).*"; } { immediate = true; })
          ];

          workspace_rule = [
            {
              workspace = "special:special";
              gaps_out = 30;
            }
          ];

          layer_rule = [
            (lr "sekaipop-no-anim" "^sekaipop-" { no_anim = true; })
            (lr "gtk4-layer-shell" "gtk4-layer-shell" { no_anim = true; })
            (lr "hyprpicker" "hyprpicker" { no_anim = true; })
            (lr "selection" "selection" { no_anim = true; })
            (lr "sekaipop-region-no-anim" "^sekaipop-region$" { no_anim = true; })
            (lr "sekaipop-region-preview-no-anim" "^sekaipop-region-preview$" { no_anim = true; })
          ];

          # ---- keybinds.lua --------------------------------------------------
          bind = [
            # Shell (a bare Super tap is a GlobalShortcut, so it needs release).
            (bind "SUPER + SUPER_L" (toLua ''hl.dsp.global("quickshell:searchToggleRelease")'') {
              release = true;
              description = "Shell: Apps";
            })
            (bind "SUPER + SUPER_R" (toLua ''hl.dsp.global("quickshell:searchToggleRelease")'') {
              release = true;
              description = "Shell (more): Apps";
            })
            (shellBind "SUPER + A" "launcherphone toggle" "Toggle apps" false)
            (shellBind "SUPER + N" "quickpanel toggle" "Toggle quick panel" false)
            (shellBind "SUPER + Tab" "overview toggle" "Toggle overview" false)
            (shellBind "SUPER + I" "settings toggle" "Toggle settings" false)
            (shellBind "SUPER + Slash" "cheatsheet toggle" "Toggle cheatsheet" false)
            (shellBind "SUPER + K" "keyboard toggle" "Toggle on-screen keyboard" false)
            (shellBind "SUPER + M" "eq open" "Toggle equalizer" false)
            (shellBind "SUPER + G" "gamemode toggle" "Toggle game mode" false)
            (shellBind "SUPER + SHIFT + E" "desktopedit toggle" "Edit desktop" false)
            (shellBind "SUPER + SHIFT + F" "focus toggle" "Toggle focus mode" false)
            (shellBind "SUPER + SHIFT + ALT + Slash" "welcome show" "Welcome tour" true)
            (shellBind "SUPER + Escape" "phone go power" "Toggle power options" false)
            (shellBind "CTRL + SUPER + T" "wallpaperpicker toggle" "Change wallpaper" false)
            (shellBind "CTRL + SUPER + ALT + T" "wallpaper random" "Random wallpaper" true)
            (shellBind "CTRL + SUPER + SHIFT + T" "theme toggle" "Toggle theme picker" false)
            (shellBind "CTRL + SUPER + SHIFT + D" "theme darkToggle" "Toggle dark mode" false)

            # Restart the shell: only one GlobalShortcut may own the name.
            (bind "CTRL + SUPER + R"
              (toLua ''hl.dsp.exec_cmd("pkill -x qs; pkill -x quickshell; sleep 0.5; setsid " .. QS .. " >/dev/null 2>&1 &")'')
              { description = "Shell: Restart shell"; }
            )

            # Volume / brightness go through the shell's OSD first.
            (execBind "XF86MonBrightnessUp" "${ipc}osd brightnessUp || brightnessctl s 5%+" {
              locked = true;
              repeating = true;
            })
            (execBind "XF86MonBrightnessDown" "${ipc}osd brightnessDown || brightnessctl s 5%-" {
              locked = true;
              repeating = true;
            })
            (execBind "XF86AudioRaiseVolume"
              "${ipc}osd volumeUp || wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+ -l 1.5"
              {
                locked = true;
                repeating = true;
              }
            )
            (execBind "XF86AudioLowerVolume" "${ipc}osd volumeDown || wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"
              {
                locked = true;
                repeating = true;
              }
            )

            # Utilities.
            (execBind "SUPER + SHIFT + S" ''${ipc}region screenshot || grim -g \"$(slurp)\" - | wl-copy'' {
              description = "Utilities: Screen snip";
            })
            (execBind "CTRL + SUPER + SHIFT + S" "${ipc}region save" {
              description = "Utilities: Screen snip >> file";
            })
            (execBind "SUPER + SHIFT + X" "${ipc}region ocr" {
              description = "Utilities: Character recognition >> clipboard";
            })
            (execBind "SUPER + SHIFT + A" "${ipc}region search" { description = "Utilities: Google Lens"; })
            (execBind "SUPER + SHIFT + R" "${ipc}region toggleRecord" {
              locked = true;
              description = "Utilities: Record region (no sound)";
            })
            (execBind "SUPER + SHIFT + ALT + R" "${ipc}region recordSound" {
              locked = true;
              description = "Utilities: Record region (with sound)";
            })
            (execBind "SUPER + SHIFT + C" "hyprpicker -a" {
              description = "Utilities: Pick color #RRGGBB >> clipboard";
            })
            (execBind "SUPER + V" "${ipc}launcherphone toggleMode clip" {
              description = "Utilities: Clipboard history";
            })
            (execBind "SUPER + Period" "${ipc}launcherphone toggleMode emoji" {
              description = "Utilities: Emoji >> clipboard";
            })
            (execBind "Print" ''grim -o \"$(hyprctl activeworkspace -j | jq -r '.monitor')\" - | wl-copy'' {
              locked = true;
              description = "Utilities: Screenshot >> clipboard";
            })
            (execBind "CTRL + Print"
              ''mkdir -p $(xdg-user-dir PICTURES)/Screenshots && grim -o \"$(hyprctl activeworkspace -j | jq -r '.monitor')\" - | tee $(xdg-user-dir PICTURES)/Screenshots/Screenshot_\"$(date '+%Y-%m-%d_%H.%M.%S')\".png | wl-copy''
              {
                locked = true;
                description = "Utilities: Screenshot >> clipboard & file";
              }
            )

            # Screen zoom: inline Lua replaces keybinds.lua's zoomfunction().
            (bind "SUPER + Minus"
              (toLua ''
                function()
                  local z = hl.get_config("cursor:zoom_factor") - 0.3
                  hl.config({ cursor = { zoom_factor = math.max(1.0, math.min(3.0, z)) } })
                end
              '')
              {
                repeating = true;
                description = "Screen: Zoom out";
              }
            )
            (bind "SUPER + Equal"
              (toLua ''
                function()
                  local z = hl.get_config("cursor:zoom_factor") + 0.3
                  hl.config({ cursor = { zoom_factor = math.max(1.0, math.min(3.0, z)) } })
                end
              '')
              {
                repeating = true;
                description = "Screen: Zoom in";
              }
            )

            # Media.
            (execBind "SUPER + SHIFT + N"
              ''playerctl next || playerctl position `bc <<< \"100 * $(playerctl metadata mpris:length) / 1000000 / 100\"`''
              {
                locked = true;
                description = "Media: Next track";
              }
            )
            (execBind "XF86AudioNext"
              ''playerctl next || playerctl position `bc <<< \"100 * $(playerctl metadata mpris:length) / 1000000 / 100\"`''
              { locked = true; }
            )
            (execBind "XF86AudioPrev" "playerctl previous" { locked = true; })
            (execBind "SUPER + SHIFT + ALT + mouse:275" "playerctl previous" {
              description = "Media (more): Previous track";
            })
            (execBind "SUPER + SHIFT + ALT + mouse:276"
              ''playerctl next || playerctl position `bc <<< \"100 * $(playerctl metadata mpris:length) / 1000000 / 100\"`''
              { description = "Media (more): Next track"; }
            )
            (execBind "SUPER + SHIFT + B" "playerctl previous" {
              locked = true;
              description = "Media: Previous track";
            })
            (execBind "SUPER + SHIFT + P" "playerctl play-pause" {
              locked = true;
              description = "Media: Play/pause media";
            })
            (execBind "XF86AudioPlay" "playerctl play-pause" { locked = true; })
            (execBind "XF86AudioPause" "playerctl play-pause" { locked = true; })
            (execBind "XF86AudioMute" "${ipc}osd toggleMute || wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle" {
              locked = true;
            })
            (execBind "SUPER + SHIFT + M" "${ipc}osd toggleMute || wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle" {
              locked = true;
              description = "Media: Toggle mute";
            })
            (execBind "XF86AudioMicMute"
              "${ipc}osd toggleMicMute || wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
              { locked = true; }
            )
            (execBind "ALT + XF86AudioMute"
              "${ipc}osd toggleMicMute || wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
              {
                locked = true;
                description = "Media (more): Toggle mic";
              }
            )
            (execBind "SUPER + ALT + M"
              "${ipc}osd toggleMicMute || wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
              {
                locked = true;
                description = "Media: Toggle mic";
              }
            )

            # Windows: mouse, focus, move, close, positioning.
            (bind "SUPER + mouse:272" (toLua "hl.dsp.window.drag()") {
              mouse = true;
              description = "Windows: Move window";
            })
            (bind "SUPER + mouse:274" (toLua "hl.dsp.window.drag()") {
              mouse = true;
              description = "Windows (more): Move window";
            })
            (bind "SUPER + mouse:273" (toLua "hl.dsp.window.resize()") {
              mouse = true;
              description = "Windows: Resize window";
            })
          ]
          ++
            lib.concatMap
              (
                pair:
                let
                  key = builtins.elemAt pair 0;
                  dir = builtins.elemAt pair 1;
                in
                [
                  (win "SUPER + ${key}" ''hl.dsp.focus({ direction = "${dir}" })'' "Focus window in direction")
                  (bind "SUPER + SHIFT + ${key}" (toLua ''hl.dsp.window.move({ direction = "${dir}" })'') {
                    description = "Windows: Move window in direction";
                  })
                ]
              )
              [
                [
                  "Left"
                  "l"
                ]
                [
                  "Right"
                  "r"
                ]
                [
                  "Up"
                  "u"
                ]
                [
                  "Down"
                  "d"
                ]
              ]
          ++ [
            (bind "SUPER + BracketLeft" (toLua ''hl.dsp.focus({ direction = "l" })'') {
              description = "Windows (more): Focus window left/right";
            })
            (bind "SUPER + BracketRight" (toLua ''hl.dsp.focus({ direction = "r" })'') {
              description = "Windows (more): Focus window left/right";
            })
            (bind "ALT + F4"
              (toLua ''function() hl.exec_cmd("notify-send \"Wrong close keybind\" \"Super+Q to close. Use Alt+F4 for Windows VMs\" -a Hyprland") end'')
              {
                non_consuming = true;
                description = "Windows (more): Alt+F4 only shows a reminder (Super+Q closes)";
              }
            )
            (bind "SUPER + Q" (toLua "hl.dsp.window.close()") { description = "Windows: Close window"; })
            (execBind "SUPER + SHIFT + ALT + Q" "hyprctl kill" {
              description = "Windows: Forcefully zap a window";
            })
            (bind "SUPER + Semicolon" (toLua ''hl.dsp.layout("splitratio -0.1")'') {
              repeating = true;
              description = "Windows: Adjust split ratio";
            })
            (bind "SUPER + Apostrophe" (toLua ''hl.dsp.layout("splitratio +0.1")'') {
              repeating = true;
              description = "Windows: Adjust split ratio";
            })
            (bind "SUPER + ALT + Space" (toLua ''hl.dsp.window.float({ action = "toggle" })'') {
              description = "Windows: Float/Tile";
            })
            (bind "SUPER + D" (toLua ''hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })'') {
              description = "Windows: Maximize";
            })
            (bind "SUPER + F" (toLua ''hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" })'') {
              description = "Windows: Fullscreen";
            })
            (bind "SUPER + ALT + F"
              (toLua ''hl.dsp.window.fullscreen_state({ internal = 0, client = 3, action = "toggle" })'')
              { description = "Windows: Fullscreen spoof"; }
            )
            (bind "SUPER + P" (toLua "hl.dsp.window.pin()") { description = "Windows: Pin window"; })
            (bind "SUPER + ALT + S"
              (toLua ''hl.dsp.window.move({ workspace = "special:special", follow = false })'')
              { description = "Windows: Send to scratchpad"; }
            )
            (bind "CTRL + SUPER + S" (toLua ''hl.dsp.workspace.toggle_special("special")'') {
              description = "Workspaces (more): Toggle scratchpad";
            })
          ]
          ++ lib.concatMap (i: [
            (bind "SUPER + ALT + ${i}" (toLua ''
              function()
                hl.dispatch(hl.dsp.window.move({ workspace = ${i}, follow = false }))
              end
            '') { description = "Windows: Send to workspace # (1-10)"; })
            (bind "SUPER + ${i}" (toLua ''
              function()
                hl.dispatch(hl.dsp.focus({ workspace = ${i} }))
              end
            '') { description = "Workspaces: Focus workspace # (1-10)"; })
          ]) digits
          ++ [
            (bind "SUPER + SHIFT + Page_Down" (toLua ''hl.dsp.window.move({ workspace = "r+1" })'') {
              description = "Windows (more): Send to workspace left/right";
            })
            (bind "SUPER + SHIFT + Page_Up" (toLua ''hl.dsp.window.move({ workspace = "r-1" })'') {
              description = "Windows (more): Send to workspace left/right";
            })
            (bind "CTRL + SUPER + SHIFT + Right" (toLua ''hl.dsp.window.move({ workspace = "r+1" })'') {
              description = "Windows (more): Send to workspace left/right";
            })
            (bind "CTRL + SUPER + SHIFT + Left" (toLua ''hl.dsp.window.move({ workspace = "r-1" })'') {
              description = "Windows (more): Send to workspace left/right";
            })
            (bind "CTRL + SUPER + Left" (toLua ''hl.dsp.focus({ workspace = "r-1" })'') {
              description = "Workspaces: Focus workspace left/right";
            })
            (bind "CTRL + SUPER + Right" (toLua ''hl.dsp.focus({ workspace = "r+1" })'') {
              description = "Workspaces: Focus workspace left/right";
            })
            (bind "CTRL + SUPER + ALT + Left" (toLua ''hl.dsp.focus({ workspace = "m-1" })'') {
              description = "Workspaces (more): Focus workspace left/right (this monitor)";
            })
            (bind "CTRL + SUPER + ALT + Right" (toLua ''hl.dsp.focus({ workspace = "m+1" })'') {
              description = "Workspaces (more): Focus workspace left/right (this monitor)";
            })
            (bind "SUPER + Page_Down" (toLua ''hl.dsp.focus({ workspace = "r+1" })'') {
              description = "Workspaces: Focus workspace left/right";
            })
            (bind "SUPER + Page_Up" (toLua ''hl.dsp.focus({ workspace = "r-1" })'') {
              description = "Workspaces: Focus workspace left/right";
            })
            (bind "CTRL + SUPER + Page_Down" (toLua ''hl.dsp.focus({ workspace = "r+1" })'') {
              description = "Workspaces (more): Focus workspace left/right";
            })
            (bind "CTRL + SUPER + Page_Up" (toLua ''hl.dsp.focus({ workspace = "r-1" })'') {
              description = "Workspaces (more): Focus workspace left/right";
            })
            (bind "SUPER + mouse_down" (toLua ''hl.dsp.focus({ workspace = "+1" })'') {
              description = "Workspaces: Focus workspace left/right";
            })
            (bind "SUPER + mouse_up" (toLua ''hl.dsp.focus({ workspace = "-1" })'') {
              description = "Workspaces: Focus workspace left/right";
            })
            (bind "CTRL + SUPER + mouse_down" (toLua ''hl.dsp.focus({ workspace = "r+1" })'') {
              description = "Workspaces (more): Focus workspace left/right";
            })
            (bind "CTRL + SUPER + mouse_up" (toLua ''hl.dsp.focus({ workspace = "r-1" })'') {
              description = "Workspaces (more): Focus workspace left/right";
            })
            (bind "SUPER + S" (toLua ''hl.dsp.workspace.toggle_special("special")'') {
              description = "Workspaces: Toggle scratchpad";
            })
            (bind "SUPER + mouse:275" (toLua ''hl.dsp.workspace.toggle_special("special")'') {
              description = "Workspaces (more): Toggle scratchpad";
            })
            (bind "CTRL + SUPER + BracketLeft" (toLua ''hl.dsp.focus({ workspace = "-1" })'') {
              description = "Workspaces (more): Focus previous/next workspace";
            })
            (bind "CTRL + SUPER + BracketRight" (toLua ''hl.dsp.focus({ workspace = "+1" })'') {
              description = "Workspaces (more): Focus previous/next workspace";
            })
            (bind "CTRL + SUPER + Up" (toLua ''hl.dsp.focus({ workspace = "r-5" })'') {
              description = "Workspaces (more): Jump 5 workspaces";
            })
            (bind "CTRL + SUPER + Down" (toLua ''hl.dsp.focus({ workspace = "r+5" })'') {
              description = "Workspaces (more): Jump 5 workspaces";
            })

            # Session.
            (execBind "SUPER + L" "${ipc}lock lock || loginctl lock-session" {
              description = "Session: Lock screen";
            })
            (execBind "SUPER + SHIFT + L" "systemctl suspend || loginctl suspend" {
              locked = true;
              description = "Session: Sleep";
            })
            (execBind "CTRL + SHIFT + ALT + SUPER + Delete" "systemctl poweroff || loginctl poweroff" {
              description = "Session: Power off";
            })

            # Apps.
            (bind "SUPER + Return" (toLua "hl.dsp.exec_cmd(terminal)") { description = "Apps: Terminal"; })
            (bind "SUPER + T" (toLua "hl.dsp.exec_cmd(terminal)") { description = "Apps (more): Terminal"; })
            (bind "CTRL + ALT + T" (toLua "hl.dsp.exec_cmd(terminal)") {
              description = "Apps (more): Terminal";
            })
            (bind "SUPER + E" (toLua "hl.dsp.exec_cmd(fileManager)") { description = "Apps: File manager"; })
            (bind "SUPER + W" (toLua "hl.dsp.exec_cmd(browser)") { description = "Apps: Browser"; })
            (bind "SUPER + C" (toLua "hl.dsp.exec_cmd(codeEditor)") { description = "Apps: Code editor"; })
            (bind "CTRL + SUPER + SHIFT + ALT + W" (toLua "hl.dsp.exec_cmd(officeSoftware)") {
              description = "Apps: Office software";
            })
            (bind "SUPER + X" (toLua "hl.dsp.exec_cmd(textEditor)") { description = "Apps: Text editor"; })
            (bind "CTRL + SUPER + V" (toLua "hl.dsp.exec_cmd(volumeMixer)") {
              description = "Apps: Volume mixer";
            })
            (bind "CTRL + SHIFT + Escape" (toLua "hl.dsp.exec_cmd(taskManager)") {
              description = "Apps: Task manager";
            })
          ];

          # ---- keybinds.lua: virtual-machine submap --------------------------
          define_submap = {
            _args = [
              "virtual-machine"
              (toLua ''
                function()
                  hl.bind("SUPER + ALT + F1", function()
                    local current = hl.get_current_submap()
                    if current == "virtual-machine" then
                      hl.dispatch(hl.dsp.exec_cmd("notify-send 'Exited Virtual Machine submap' 'Keybinds re-enabled' -a 'Hyprland'"))
                      hl.dispatch(hl.dsp.submap("reset"))
                    elseif current == "" then
                      hl.dispatch(hl.dsp.exec_cmd("notify-send 'Entered Virtual Machine submap' 'Keybinds disabled. hit SUPER+ALT+F1 to escape' -a 'Hyprland'"))
                      hl.dispatch(hl.dsp.submap("virtual-machine"))
                    end
                  end, { submap_universal = true })
                end
              '')
            ];
          };

          # ---- execs.lua -----------------------------------------------------
          on = {
            _args = [
              "hyprland.start"
              (toLua ''
                function()
                  hl.exec_cmd("dbus-update-activation-environment --all")
                  hl.exec_cmd("sleep 1 && dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
                  hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
                  hl.exec_cmd("hyprctl setcursor " .. cursorTheme .. " " .. cursorSize)
                  hl.exec_cmd(QS)
                  hl.exec_cmd("hypridle")
                  hl.exec_cmd("easyeffects --hide-window --service-mode")
                end
              '')
            ];
          };
        };

        # Files the shell / nwg-displays / the user rewrite at runtime, plus
        # the shell's Settings overrides (sekaipop_overrides.lua), loaded last
        # so in-shell changes win over the static settings above.
        extraConfig = ''
          -- ${feature}: runtime/user files written into ~/.config/hypr.
          local function _sp_optional(name)
            local ok, err = pcall(require, name)
            if not ok and not tostring(err):find("module '" .. name .. "' not found", 1, true) then
              -- A broken user override is logged by the shell; keep loading.
            end
          end
          _sp_optional("custom.variables")
          _sp_optional("custom.env")
          _sp_optional("custom.execs")
          _sp_optional("custom.general")
          _sp_optional("custom.rules")
          _sp_optional("custom.keybinds")
          _sp_optional("workspaces")
          _sp_optional("monitors")
          _sp_optional("sekaipop_overrides")
        '';
      };

      # hypridle.conf is the one shipped file the shell still needs: it sources
      # ~/.config/sekaipop/idle.conf, which the shell writes at runtime.
      xdg.configFile."hypr/hypridle.conf" = {
        source = "${
          inputs.sekai-pop-shell.packages.${pkgs.stdenv.hostPlatform.system}.hypr-config
        }/hypridle.conf";
      };
    };
}
