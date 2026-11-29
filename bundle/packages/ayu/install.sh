#!/usr/bin/env bash
set -euo pipefail
umask 077
[[ $EUID -ne 0 ]] || { echo 'Run as your desktop user, not root.' >&2; exit 1; }
BASE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}"
DRY=0; REMOVE=0; COMPONENT=''; THEME=''
while (($#)); do
    case "$1" in
        --component) COMPONENT="${2:?component required}"; shift 2;;
        --theme) THEME="${2:?theme required}"; shift 2;;
        --dry-run) DRY=1; shift;;
        --uninstall) REMOVE=1; shift;;
        *) echo "Unknown option: $1" >&2; exit 1;;
    esac
done
[[ $COMPONENT == ayu ]] || { echo 'Usage: ./install.sh --component ayu [--dry-run|--uninstall] [--theme ID]'; exit 1; }
if [[ -z $THEME ]]; then
    THEME="$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage --default org.kde.breeze.desktop)"
fi
case "$THEME" in
    org.kde.breeze.desktop|org.kde.breezedark.desktop) ;;
    *) echo "Unsupported theme: $THEME (Breeze or Breeze Dark required)." >&2; exit 1;;
esac
LOCAL="$DATA/plasma/look-and-feel"
DEST="$LOCAL/$THEME"
STOCK="/usr/share/plasma/look-and-feel/$THEME"
MARKER="$DEST/.violet-deployment-ayu"
printf 'Component: Ayu\nTheme: %s\nDestination: %s\n' "$THEME" "$DEST"
if (( REMOVE )); then
    if [[ ! -e "$DEST" && ! -L "$DEST" ]]; then echo 'Ayu is not installed by this installer.'; exit 0; fi
    [[ ! -L "$DEST" && -f "$MARKER" ]] || { echo 'Refusing to remove a theme not owned by this installer.' >&2; exit 1; }
    BACKUP="$STATE/violet/backups/ayu-$(date +%Y%m%d-%H%M%S)-$$"
    echo "Will move local theme to: $BACKUP/$THEME"
    (( DRY )) && exit 0
    mkdir -p "$BACKUP"
    mv -T -- "$DEST" "$BACKUP/$THEME"
    echo 'Ayu removed. Stock KDE theme will be used again; backup retained.'
    exit 0
fi
(cd "$BASE" && sha256sum -c SHA256SUMS)
EXPECTED="$(cat "$BASE/PLASMA-VERSION")"
ACTUAL="$(dpkg-query -W -f='${Version}' plasma-workspace)"
[[ "$EXPECTED" == "$ACTUAL" ]] || { echo "Plasma version mismatch: expected $EXPECTED; found $ACTUAL" >&2; exit 1; }
[[ "$(dpkg --print-architecture)" == "$(cat "$BASE/ARCHITECTURE")" ]] || { echo 'Architecture not validated.' >&2; exit 1; }
test -f "$STOCK/metadata.json"
if [[ -e "$DEST" || -L "$DEST" ]]; then
    if [[ ! -L "$DEST" && -f "$MARKER" ]] && diff -qr "$BASE/payload" "$DEST/contents/logout"; then
        echo 'Ayu already installed and identical.'; exit 0
    fi
    echo 'Existing local theme: no changes made. Existing installation must be migrated explicitly.' >&2
    exit 2
fi
echo "Compatible Plasma: $ACTUAL"
if (( DRY )); then echo 'Dry run OK. No changes made.'; exit 0; fi
mkdir -p "$LOCAL"
TMP="$(mktemp -d "$LOCAL/.ayu-install-XXXXXX")"
trap 'rm -rf -- "$TMP"' EXIT
cp -aL "$STOCK/." "$TMP/"
rm -rf -- "$TMP/contents/logout"
mkdir -p "$TMP/contents/logout"
cp -a "$BASE/payload/." "$TMP/contents/logout/"
printf '%s\n' "$EXPECTED" > "$TMP/.violet-deployment-ayu"
# Do not replace a theme which appeared during staging.
mv -nT -- "$TMP" "$DEST"
[[ ! -e "$TMP" ]] || { echo 'Destination appeared during installation; aborted.' >&2; exit 1; }
trap - EXIT
echo 'Ayu installed. Open the native session menu to test. No session or service was restarted.'
