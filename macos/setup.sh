# Sourced by install.sh. Uses its backup, link and dry-run helpers.
mac_preflight() {
  if [ "$(uname -s)" != Darwin ]; then
    echo "--mac requires macOS" >&2
    return 1
  fi
  if ! command -v brew >/dev/null; then
    export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
  fi
  if ! command -v brew >/dev/null && [ "$DRY_RUN" = 0 ]; then
    echo "Install Homebrew from https://brew.sh and retry." >&2
    return 1
  fi
  if [ "$DRY_RUN" = 0 ] && pgrep -x Vorssaint >/dev/null; then
    echo "Quit Vorssaint before syncing its preferences, then retry." >&2
    return 1
  fi
}

install_mac_apps() {
  local group cask app
  while read -r group cask app; do
    if [ "$group" != "$1" ]; then continue; fi
    if [ -d "/Applications/$app.app" ] || [ -d "$HOME/Applications/$app.app" ]; then
      say ok "$app already installed"
    else
      run brew install --cask "$cask" </dev/null
    fi
  done < "$DOTFILES/macos/apps"
}

sync_vorssaint() {
  local domain=com.vorssaint.utils key kind value current saved=0
  local dir="$HOME/Library/Application Support/dotfiles/backups"
  while read -r key kind value; do
    current=$(defaults read "$domain" "$key" 2>/dev/null || true)
    if [ "$current" = "$value" ]; then continue; fi
    if [ "$saved" = 0 ]; then
      if defaults read "$domain" >/dev/null 2>&1; then
        run mkdir -p -m 700 "$dir"
        run defaults export "$domain" "$dir/$domain.$STAMP.$$.plist"
        say backup "$dir/$domain.$STAMP.$$.plist"
      fi
      saved=1
    fi
    run defaults write "$domain" "$key" "-$kind" "$value"
  done < "$DOTFILES/macos/vorssaint.conf"
  say todo "Open Vorssaint, finish onboarding and verify Launch at Login."
}

chrome_is_default() {
  defaultbrowser 2>/dev/null | grep -Fx '* chrome' >/dev/null
}

install_mac() {
  install_mac_apps core
  local ghostty="$DOTFILES/macos/ghostty"
  link "$ghostty/vercel-dark.ghostty" "$HOME/.config/ghostty/themes/vercel-dark.ghostty"
  link "$ghostty/config.ghostty" "$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty"
  sync_vorssaint
  if ! command -v defaultbrowser >/dev/null; then
    run brew install defaultbrowser
  fi
  if ! chrome_is_default; then
    say todo "Confirm Chrome in the macOS default browser prompt."
    if ! run defaultbrowser chrome || { [ "$DRY_RUN" = 0 ] && ! chrome_is_default; }; then
      say todo "Check System Settings > Desktop & Dock > Default web browser and choose Google Chrome."
    fi
  fi
  if [ "$MAC_EXTRAS" = 1 ]; then install_mac_apps extra; fi
}
