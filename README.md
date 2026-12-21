Dotfiles for my home pc & work laptop managed using chezmoi.

# Setup
- Install chezmoi using any package manager.  
- Run `chezmoi init https://github.com/r5ne/.dotfiles.git --depth 1` to clone the dotfiles to the current directory.  
    - Exclude `--depth 1` to clone the entire repo history.  
- Fill out the initial variables (these can always be redefined in `.chezmoi.toml.tmpl`).  
- Run `chezmoi apply` to resolve the templates and copy the dotfiles to your machine.  
# Documentation
Any configs not mentioned are self-explanatory (generic theme/behaviour config).  

```
├── dot_config  
│   ├── khal
│   │   └── config - Radicale integration
│   ├── librewolf  
│   │   └── librewolf  
│   │       └── main - Requires your default profile to be called 'main'  
│   │           └── chrome  
│   │               └── websites - Transparent website themes  
│   ├── matugen  
│   │   ├── templates - Themes for each application  
│   │   │   ├── colors.css - Generic theme for any css supporting apps  
│   │   │   ├── qtct.conf - Generic theme for any qt apps  
│   │   │   └── tty-sequences - Generic theme for tty terminal colors  
│   │   └── themes - Specific theme overrides  
│   ├── mise - Installs dev tools  
│   │   └── config.toml.tmpl  
│   ├── npm  
│   │   └── npmrc - XDG compliancy config  
│   ├── pimsync
│   │   └── pimsync.conf.tmpl - Radicale integration
│   ├── pipewire  
│   │   └── pipewire-pulse.conf.d  
│   │       └── 10-pioneer-tunnel.conf - Exposes my home server connected to my Pioneer
│   │           receiver as a valid sink  
│   ├── python  
│   │   └── pythonrc.py - XDG compliancy script  
│   ├── qt5ct  
│   │   └── qt5ct.conf.tmpl - XDG compliancy config  
│   ├── sablier
│   │   └── themes
│   │       └── touhou.html - Theme for use when starting sablier managed frontends
│   ├── shell  
│   │   └── aliases - Cross-compatible shell aliases for command defaults & XDG compliancy  
│   ├── swayimg
│   │   └── init.lua - Utilities for quickly selecting & deleting a grid of images
│   ├── systemd  
│   │   └── user  
│   │       ├── pimsync.service - Synchronises calDev from a radicale remote server to local
│   │       ├── switch-wallpapers.service.tmpl - Service to switch to a random wallpaper  
│   │       └── switch-wallpapers.timer - Timer to switch wallpapers daily  
│   ├── xdg-desktop-portal  
│   │   └── niri-portals.conf - Required for xdg-desktop-portal-termfilechooser to function  
│   ├── xdg-desktop-portal-termfilechooser  
│   │   ├── config - Call the yazi wrapper to replace all file pickers with yazi  
│   │   └── executable_yazi-wrapper.sh  
│   ├── alsoft.conf - XDG compliancy config  
│   └── user-dirs.dirs.tmpl - XDG compliancy config (& used by other scripts for resolving   
│       directories)
├── dot_local  
│   ├── bin  
│   │   ├── scripts  
│   │   │   ├── executable_convert-base16-theme-to-matugen.sh - Generate the above mentioned   
│   │   │   │   matugem theme .json overrides
│   │   │   ├── executable_mv-to-digikam.sh - Helper for moving any .jxl files to a digikam
│   │   │   │   album & copying over a sidecar from a .jpg of the same name (after editing a
│   │   │   │   picture of the same name and exporting from .jpg to .jxl)  
│   │   │   ├── executable_printer-scan.sh - Helper for scanning images to a balanced high
│   │   │   │   quality  
│   │   │   ├── executable_set-wallpaper.sh.tmpl - Sets the wallpaper & updates matugen themes
│   │   │   │   (use with -r for a random wallpaper in the specified folder)  
│   │   │   ├── executable_test-matugen-schemes.sh - A TUI helper for generating .meta files
│   │   │   │   specifying the preferred matugen scheme & overrides  
│   │   │   ├── executable_test-random-no-scheme-wallpaper.sh.tmpl - A helper for randomly
│   │   │   │   testing all wallpapers with no .meta defaults defined until all wallpapers
│   │   │   │   have one  
│   │   │   └── executable_update-osc-sequences.sh - Updates tty sequences for use with the
│   │   │       tty-sequences matugen template  
│   │   ├── executable_ros - A wrapper for launching ros utilities in an apptainer  
│   │   ├── executable_touhou6 - Launch script for Touhou 6 with a thcrap patch & thprac  
│   │   └── executable_xdg-open - Mirrors xdg-open with handlr which is a faster & more
│   │       featureful replacement  
│   └── share  
│       └── applications - Defines manual desktop files with tags defined in the Keywords
│           section. Also overrides & hides unnecessary .desktop files listed in
│           /usr/share/applications. Finally also defines some custom openers for wrapper
│           scripts (e.g. touhou6) & floating-window TUI utilities via the tui-open binary  
├── setup-deps  
│   ├── server
│   │   └── hosts.dnsmasq - Configures hostnames to be resolved by the server
│   └── tui-launch.c - Compiles to a fast tui-launch binary in .local/bin for use in
│       .desktop files that launch TUI utilities as a floating foot window  
├── run_onchange_setup-root-configs.sh.tmpl - Requires sudo and writes configs found in root
│   owned directories  
├── run_onchange_tui-launch.sh.tmpl - Compiles tui-launch.c  
└── run_post-apply-setup.sh - Runs any commands that need to be reran after files are replaced
    by `chezmoi apply` (e.g. re-symlinking, or installing defined tools with mise)  
```
