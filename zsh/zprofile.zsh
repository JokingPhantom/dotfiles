# Sourced from ~/.zprofile, which login zsh reads after /etc/zprofile. macOS's
# path_helper there rebuilds PATH with the system directories first, so
# Homebrew, rbenv, nvm and ~/.local/bin would lose to /usr/bin. Restore the
# order zshenv.zsh set; entries path_helper added stay, at the end.
if [[ -n ${__dotfiles_path_before_login-} ]]; then
  path=(${(s.:.)__dotfiles_path_before_login} $path)
  typeset -U path
  unset __dotfiles_path_before_login
fi
(( $+functions[__dotfiles_brew_path] )) && __dotfiles_brew_path
