# Entry point for interactive bash. ~/.bashrc sources this file; see README.md.
#
# Load order matters: env sets PATH before tools look for binaries, and the
# prompt goes last so its PROMPT_COMMAND hook runs before any other tool's and
# can still read the previous command's exit status.

DOTFILES="${DOTFILES:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
export DOTFILES

# kb- commands are on PATH even in non-interactive shells (ssh host cmd,
# scripts, AI agents). Appended, so they never shadow anything.
case ":$PATH:" in
  *":$DOTFILES/bin:"*) ;;
  *) export PATH="$PATH:$DOTFILES/bin" ;;
esac

# Homebrew ahead of the system's copies, just before the first system directory
# so ~/.local/bin, rbenv and nvm still win. Same as zsh/zshenv.zsh.
__dotfiles_brew_path() {
  local d brew='' out='' placed='' IFS=:
  for d in /opt/homebrew/opt/make/libexec/gnubin /opt/homebrew/opt/curl/bin \
    /opt/homebrew/opt/python@3/libexec/bin /opt/homebrew/bin /opt/homebrew/sbin; do
    [ -d "$d" ] && brew="$brew${brew:+:}$d"
  done
  [ -n "$brew" ] || return 0
  for d in $PATH; do
    case ":$brew:" in *":$d:"*) continue ;; esac
    if [ -z "$placed" ]; then
      case $d in /usr/local/bin | /usr/bin | /bin) out="$out${out:+:}$brew" placed=1 ;; esac
    fi
    out="$out${out:+:}$d"
  done
  [ -n "$placed" ] || out="$out${out:+:}$brew"
  export PATH="$out"
}
__dotfiles_brew_path

case $- in
  *i*) ;;
  *) return ;;
esac

for __dotfiles_module in env history defaults functions tools prompt; do
  # shellcheck source=/dev/null
  . "$DOTFILES/bash/$__dotfiles_module.bash"
done
unset __dotfiles_module

# Machine-local drop-ins (not in the repo): work aliases, secrets-free host tweaks.
if [ -d "$HOME/.bashrc.d" ]; then
  for __dotfiles_local in "$HOME"/.bashrc.d/*.bash; do
    # shellcheck source=/dev/null
    [ -r "$__dotfiles_local" ] && . "$__dotfiles_local"
  done
  unset __dotfiles_local
fi
