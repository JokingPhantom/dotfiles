#!/usr/bin/env bash
# Exercise the installer with a fake Mac and no real preference or app changes.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
unset ZDOTDIR
export HOME="$tmp/home" PATH="$tmp/bin:$PATH"
mkdir -p "$HOME/Applications/Existing.app" "$tmp/bin"
cp -R install.sh macos "$tmp/"
cd "$tmp"
cat > macos/apps <<'APPS'
core existing Existing
core missing Dotfiles Test Missing
extra optional Dotfiles Test Optional
APPS
cat > bin/mock <<'MOCK'
#!/usr/bin/env bash
set -eu
case ${0##*/} in
  uname) echo Darwin ;;
  pgrep) exit 1 ;;
  brew) echo "$*" >> "$HOME/brew" ;;
  defaultbrowser)
    if [ "$#" = 0 ]; then cat "$HOME/browser"; else echo "* $1" > "$HOME/browser"; fi ;;
  defaults)
    case $1 in
      read) cat "$HOME/${3:-existing}" ;;
      export) cp "$HOME/existing" "$3" ;;
      write) echo "$5" > "$HOME/$3"; echo "$*" >> "$HOME/writes" ;;
    esac ;;
esac
MOCK
chmod +x bin/mock
for name in uname pgrep brew defaultbrowser defaults; do ln -s mock "bin/$name"; done
echo '* safari' > "$HOME/browser"
echo local > "$HOME/existing"
./install.sh --mac --dry-run > preview
grep -q 'brew install --cask missing' preview
[ ! -e "$HOME/brew" ] && [ ! -e "$HOME/writes" ] && [ ! -e "$HOME/Library" ] || exit 1
grep -Fxq '* safari' "$HOME/browser"
./install.sh --mac >/dev/null
[ "$(cat "$HOME/brew")" = "install --cask missing" ]
grep -Fxq '* chrome' "$HOME/browser"
grep -q 'menuBarCPU -bool 1$' "$HOME/writes"
grep -q 'monitorIntervalSeconds -int 2$' "$HOME/writes"
grep -q 'menuBarUsageBarNormalColor -string #64D2FF$' "$HOME/writes"
grep -q local "$HOME/Library/Application Support/dotfiles/backups/"*.plist
cmp macos/ghostty/config.ghostty "$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty"
cmp macos/ghostty/vercel-dark.ghostty "$HOME/.config/ghostty/themes/vercel-dark.ghostty"
rm "$HOME/writes"
./install.sh --mac-extras > second
grep -q 'install --cask optional' "$HOME/brew"
[ ! -e "$HOME/writes" ]
if grep -q 'backup ' second; then exit 1; fi
echo 'mac: ok'
