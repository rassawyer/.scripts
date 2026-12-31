# Migration to master and current

**Goal** — Run the same checkout on both machines. Use `master` for stable releases and `current` for development. Select hardware and session behavior through local configuration. Switching branches should preserve each machine's settings.

**Next step** — Refresh remote references and audit branch differences before choosing the base for `current`.

| Machine | CPU | GPU | Display server | Window manager |
|---|---|---|---|---|
| Laptop | AMD | AMD | Wayland | Sway |
| Desktop | AMD | NVIDIA | X11 | i3 |

## How to track progress

Check off completed tasks and append a progress entry with the commit, checks run, and remaining issues. Record decisions when settled. Keep a task open if it still needs testing on another machine.

## 1. Audit and preserve existing work

- [x] Record the starting checkout and target environments.
- [ ] Run `git fetch origin` and `git branch -avv`. Check for unpublished changes on both machines. Local `master` was behind `origin/master` at planning time.
- [ ] Compare `origin/Laptop-Configs` with `origin/master`, `origin/Desktop`, and `origin/machine-issue-create`. Use `git log --left-right --cherry-pick --oneline A...B` for unique patches and `git diff --name-status A B` for file differences.
- [ ] Record which changes to keep, port, or retire. Review desktop utilities such as `gitclean`, `fehbg`, `normalize`, and `server_ssh` alongside the desktop configs.
- [ ] Record original branch tips and a rollback procedure. Choose a base and create `current`. Keep existing branches available through validation.

## 2. Generate machine settings

- [x] Add `machine.env.example` and ignore the local `machine.env`.
- [ ] Build `configure-machine` as the first utility after the audit. Add a Bash/Zsh-compatible loader in `lib/environment.sh`.
- [ ] Suggest the hostname for `MACHINE_ID`. Validate it as a unique, safe inventory directory name and keep it stable across hostname changes.
- [ ] Detect `MACHINE_TYPE` from DMI, `CPU_VENDOR` from CPU information, and `GPU_VENDORS` from PCI display devices. Ask which `GPU_VENDOR` to use when ambiguous. Allow manual overrides and optional feature preferences.
- [ ] Preview values before saving. Support accept, edit, and cancel. Validate and safely quote values before writing. Preserve existing files unless explicitly reconfiguring.
- [ ] Support read-only `--detect` and `--show`, plus `--reconfigure` with confirmation. Test missing DMI, multiple GPUs, cancellation, and repeat runs with a temporary home directory.
- [ ] Call `configure-machine` from `setup.sh` as the regular user. Verify setup works from a TTY without a graphical session.

## 3. Keep both desktop configurations installed

All machines boot to a TTY. Keep both complete configurations in the checkout and expose both under `~/.config`. The command entered at the TTY selects the session. No display manager, selector script, or WM flags are needed.

| TTY command | Startup path | Configuration under `~/.config/` |
|---|---|---|
| `startx` | `~/.xinitrc` runs `exec i3` | `i3/config`, `i3status/config` |
| `sway` | Sway reads its own config | `sway/config`, `waybar/config` |

- [ ] Mirror these paths under the repository's `config/` directory. Link `~/.xinitrc` to `dotFiles/xinitrc`. Check for older config files that take precedence.
- [ ] Scope Wayland exports to the Sway launcher. Share environment loading across Bash and Zsh, remove hardcoded home directories, and preserve PATH.
- [ ] Start graphical helpers from their respective WM configs. Reserve `startup` for shared applications and invoke it once per session. Remove duplicate launches from `xinitrc`. Detect the session only if a shared command needs it.
- [ ] Detect connected monitors, peripherals, network state, and battery status at runtime as needed.
- [ ] Review and port `dotFiles/i3`, `i3status`, `xinitrc`, and relevant parts of `bashrc_i3` from the desktop branch. Update `config/.gitignore` to allow intended files.
- [ ] Separate shared startup applications from session-specific clipboard, notification, bar, and wallpaper commands. Add optional peripheral flags only where needed.
- [ ] Review `sway-run`, `startup`, `lockscreen`, and hibernate aliases. Verify locking before sleep and on resume in both sessions.
- [ ] Move monitor identifiers, positions, and scaling into optional local configuration. Check startup without an override.

## 4. Isolate package inventories

- [x] Publish inventory changes only from `current` to its matching upstream.
- [x] Retire shared snapshots and regenerate under `lists/<hostname>/` using `MACHINE_ID` from `machine.env`.
- [x] Update `pacmanscript`, `pkglsts`, and `syncup` together. Reject missing or invalid IDs before writing files. Reconcile inventory filenames and document which lists are committed.
- [x] Test both IDs against a disposable local remote. Verify each run leaves the other inventory unchanged and never publishes unrelated commits.

## 5. Update installation and documentation

- [ ] Fix `setup.sh` links for `config/`, `dotFiles/`, and `config/zsh/zshenv`. Preserve existing settings and local overrides on repeated runs.
- [ ] Test fresh installation, upgrade, and rollback in a disposable environment.
- [ ] Update `README.md` and `AGENTS.md` with setup, session selection, inventory paths, and branch workflow.

## 6. Validate and release

Run `bash -n` or `zsh -n` on each changed script and `git diff --check` before committing. Record the tested commit in each column. Replace pending entries with results and link failures to follow-up tasks.

| Check | Laptop | Desktop |
|---|---|---|
| Tested commit | Pending | Pending |
| Shell startup, PATH, and completion | Pending | Pending |
| Session launch, monitors, and application startup | Pending | Pending |
| Clipboard, notifications, and wallpaper | Pending | Pending |
| Lock, suspend, and resume | Pending | Pending |
| Package inventory isolation | Pending | Pending |
| Local settings survive branch switches | Pending | Pending |

- [ ] Resolve failures and verify the same release candidate on both machines.
- [ ] Promote tested changes from `current` to `master`. Verify both machines can use the stable branch.
- [ ] Confirm all unique work is preserved and both machines have switched branches before retiring obsolete local and remote branches.

## Decision log

| Topic | Decision or open question |
|---|---|
| Branch roles | Use `master` for stable releases and `current` for development. |
| Machine differences | Generate local hardware and identity settings during setup. Allow manual overrides. |
| Session selection | Boot to TTY. Keep both configs installed. Run `startx` for i3 or `sway` for Sway. No WM or display server settings in `machine.env`. |
| Base for `current` | Open pending branch audit. |
| Inventory publishing | Track all three lists per hostname. Only `current` publishes them. |

## Progress log

| Date | Branch / commit | Change and verification | Follow-up |
|---|---|---|---|
| 2026-12-30 | `Laptop-Configs` / `dd2c42a` | Recorded baseline. Working tree was clean and matched the local tracking ref. | Refresh remote refs and complete the audit. |
| 2026-12-30 | Planning | Added machine detection and override workflow. Confirmed manual TTY startup and documented config paths for both WMs. | Verify config discovery and startup order during the audit. |
| 2026-12-30 | Phase 4 | Regenerated laptop inventories. Tested two machine IDs with a disposable remote and mocked maintenance commands. | Regenerate on desktop during rollout. |
