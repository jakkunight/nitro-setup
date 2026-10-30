# Nixie Shell — Project Context

A NixOS desktop setup: Hyprland compositor with a Quickshell shell skinned as a
retro Windows 95 desktop, while keeping modern compositing (transparency,
shadows). Theming flows through Stylix Base16.

Stack: Den Framework aspect (optionally extractable as its own package/flake),
Hyprland, Quickshell, Stylix.

Expensive decisions: none.

## Backlog

1. As a NixOS user, I want the named "Nixie Shell" aspect (Hyprland +
   Quickshell) applied to my host with standard keybinds on the Windows key
   (Super) as MOD — MOD+SPACE / MOD+D launcher, MOD+SHIFT+Q power menu, MOD+Q
   close window, MOD+ENTER Kitty, MOD+A Zen Browser, MOD+S VLC — so that the
   desktop is fully usable and navigable out of the box.
2. As a NixOS user, I want a Quickshell-based Win95-styled display manager, so
   that I get an authentic graphical login into Nixie Shell.
3. As a NixOS user, I want a Quickshell taskbar pinned to the top with workspace
   switcher, active window tasks, clock, and system resource usage (CPU/RAM), so
   that I can navigate workspaces and monitor my system Win95-style.
4. As a NixOS user, I want the taskbar to show the current network SSID and live
   network speed (download/upload in kiB/MiB), so that I can monitor my
   connection at a glance. Requires: #3
5. As a NixOS user, I want a Win95-styled system tray in the taskbar, so that
   tray applications integrate into the retro shell. Requires: #3
6. As a NixOS user, I want a Win95-styled notification center, so that
   notifications stay in-theme and are reviewable from the taskbar. Requires: #3
7. As a NixOS user, I want a custom Quickshell Win95-styled app launcher, so
   that I can launch apps without a Start menu or desktop icons. Requires: #1.
   Note: story 1 defers the MOD+SPACE / MOD+D binds to this story — wire them to
   open the launcher here.
8. As a NixOS user, I want a Win95-styled logout/poweroff menu, so that I can
   end or power off my session in-theme. Requires: #1. Note: story 1 defers the
   MOD+SHIFT+Q bind to this story — wire it to open the power menu here.
9. As a NixOS user, I want Hyprland configured with the "master" layout, so that
   windows are tiled in a master/stack arrangement.
10. As a NixOS user, I want Quickshell-drawn Win95-style window decorations and
    title bars on my windows, so that windows look period-correct.
11. As a NixOS user, I want transparency and drop shadows enabled on windows, so
    that the retro skin keeps modern compositing polish.
12. As a NixOS user, I want Stylix Base16 colors driving Nixie Shell's palette,
    so that the theme adapts if I change the base scheme.
13. As a NixOS user, I want my existing font package as the shell's main font,
    so that the shell matches the rest of my system.
14. As a NixOS user, I want Win95-style icons and cursor wired in, so that the
    shell feels authentic beyond colors and fonts.
15. As a NixOS user, I want a Win95-styled Nixie Shell lockscreen, so that
    locking my session stays in-theme and secures it. Requires: #1
16. As a NixOS user, I want the aspect packaged for reuse outside this repo, so
    that others can consume Nixie Shell.
