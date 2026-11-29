Violet — Ayu portable candidate

Debian 13, exact recorded Plasma package version, Breeze/Breeze Dark.
Run as the desktop user, not root.

Check:     ./install.sh --component ayu --dry-run
Install:   ./install.sh --component ayu
Remove:    ./install.sh --component ayu --uninstall

The installer refuses to overwrite an existing local theme. It copies only the
stock look-and-feel package and replaces its logout component. Removing a theme
created by this installer moves it to a private recovery directory. If you
changed global theme after installation, specify the original ID using --theme.

The taiyaki is interactive without sound. No voice recordings are distributed.
Optional voice: install the QtMultimedia QML module, supply authorized WAV files
as assets/voice/uguu-01.wav and assets/voice/uguu-02.wav in the installed logout
folder, and change the ayuVoice Loader's active setting to true. The existing
AyuVoice.qml implements playback. This changes installed files, not the bundle.

Development candidate: not tested on another real machine. Review inherited KDE
and third-party artwork licenses before sharing. No hardware tuning, global
appearance changes, or power actions are performed by the installer.
