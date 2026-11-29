VIOLET / ORACLE
Run as the desktop user. Requires Kitty 0.41.1, Python 3, fontconfig and ComicShannsMono Nerd Font Mono. No fonts included. Fastfetch optional.
./install.sh --component oracle --dry-run
./install.sh --component oracle
./install.sh --component oracle --uninstall
Launch Oracle from your application menu or ~/.local/bin/oracle (unless XDG_BIN_HOME is set).
To use the optional welcome, run "$VIOLET_ORACLE_HOME/oracle-fetch" inside Oracle. For automatic welcome, optionally add to your interactive shell startup:
if [ -n "${VIOLET_ORACLE_HOME:-}" ] && [ -z "${SSH_CONNECTION:-}" ]; then "$VIOLET_ORACLE_HOME/oracle-fetch"; fi
Set VIOLET_ORACLE_LOGO to your own image path, VIOLET_ORACLE_TAGLINE to your own caption (e.g. Certified Bottom Workstation).
GPU selection inherited from environment. No graphics driver changes. Custom tab API tested on source Kitty version only. Uninstall refuses modified files and retains a recovery backup. No automatic restore command yet.
Review licenses before redistribution. No personal Futaba image or fonts included.
