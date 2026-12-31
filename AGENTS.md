# Repository Guidelines

## Project Structure

Keep standalone Bash and Zsh utilities in the repository root. Many scripts expect this checkout at `~/.scripts` and use its executables through `PATH`.

- `config/` contains application settings, including Sway, Waybar, and Zsh.
- `dotFiles/` holds Bash, Vim, and Tmux settings. Store icons and wallpapers under `dotFiles/res/`.
- `lists/` contains generated package inventories. Keep machine-specific inventory changes separate from script edits.
- `yubico/` contains YubiKey resources.

## Development and Testing

There is no build step, automated test suite, coverage threshold, or test naming convention. Run syntax checks from the repository root using the script’s interpreter.

- `bash -n pacmanscript` parses the maintenance script without running it.
- `zsh -n wifiPassword.zsh` checks Zsh syntax without retrieving credentials.
- `git diff --check` flags whitespace errors in unstaged changes.

For safe utilities, run the changed script directly with `./script-name`. Check a normal case and a failure case, such as a missing input. Record expected and observed behavior in the pull request.

## Shell Style and Naming

Match the surrounding indentation. For example, `pacmanscript` uses four spaces and `wifiPassword.zsh` uses two. Quote path expansions, prefer `$HOME` over hardcoded home directories, and use descriptive function names such as `extract_creds`. Preserve existing command names because shell aliases and desktop keybindings may reference them. Use `.zsh` for new Zsh-specific helpers.

## System Changes and Credentials

Review side effects before testing. `setup.sh` replaces configuration paths, `pacmanscript` upgrades the system and invokes `syncup`, and `syncup` pushes to Git. Test these workflows in a disposable environment with a local Git remote. Keep Wi-Fi passwords and authentication secrets out of commits, logs, and screenshots.

## Commits and Pull Requests

Follow recent history with short subjects such as `feat: add a Sway keybinding` or `fix: handle missing network interfaces`. Review `git diff --cached` for unrelated local settings before committing.

Describe the affected scripts or applications, list checks performed, and flag any elevated privileges or migration steps. Link relevant issues and include screenshots for visible desktop changes.
