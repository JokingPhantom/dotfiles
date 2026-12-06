# Sourced from ~/.zshenv, which every zsh reads (interactive or not, including
# `ssh host cmd`, scripts, and AI agents), so the kb- commands are always on PATH.
# Keep it small and silent. Interactive settings are in init.zsh.

DOTFILES=${DOTFILES:-${${(%):-%x}:A:h:h}}
export DOTFILES

# Appended, so kb- commands never shadow anything. macOS's /etc/zprofile
# (path_helper) reorders PATH for login shells but keeps this entry.
case ":$PATH:" in
  *":$DOTFILES/bin:"*) ;;
  *) export PATH="$PATH:$DOTFILES/bin" ;;
esac

# Homebrew ahead of the system's copies: macOS ships git, python3, bash 3.2,
# make 3.81, curl and rsync that lag years behind. Keg-only curl, GNU make as
# `make`, and unversioned `python`/`pip` come from their opt/ directories.
# They go just before the first system directory, not first, so ~/.local/bin,
# rbenv and nvm (Node, Ruby) still win over Homebrew's copies.
__dotfiles_brew_path() {
  local -a brew rest
  local d i
  for d in /opt/homebrew/opt/make/libexec/gnubin /opt/homebrew/opt/curl/bin \
    /opt/homebrew/opt/python@3/libexec/bin /opt/homebrew/bin /opt/homebrew/sbin; do
    [[ -d $d ]] && brew+=("$d")
  done
  (( $#brew )) || return 0
  rest=(${path:|brew})
  i=${rest[(i)(/usr/local/bin|/usr/bin|/bin)]}
  path=(${rest[1,i-1]} $brew ${rest[i,-1]})
}
__dotfiles_brew_path
# A login shell's /etc/zprofile (path_helper) moves inherited entries behind the
# system ones; zprofile.zsh puts this order back.
[[ -o login ]] && typeset -g __dotfiles_path_before_login=$PATH

# Debian/Ubuntu's /etc/zsh/zshrc runs compinit before ~/.zshrc unless this is
# set. completion.zsh runs it once, cached, so skip the system's extra run.
skip_global_compinit=1
