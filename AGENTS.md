# Setting up a new Mac

When asked to provision this Mac from dotfiles, follow README.md under
“New Mac”. Check Homebrew and quit status for Vorssaint first. Preview with
`./install.sh --mac --tools --dry-run`, then run the same command without
`--dry-run`. For the full desktop set use `--mac-extras` in place of `--mac`.
After first launch, check Ghostty with `ghostty +validate-config`, check
`defaultbrowser` for `* chrome`, and report any remaining prompts or sign-ins.
Leave personal authorization, account sync and system permission prompts to
the owner. Never add preference dumps, account data or backups to Git.
