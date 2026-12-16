# Loom on NixOS

Loom runs on the three NixOS hosts through `services.loom`, the NixOS module
of the `loom` flake input (`Nitestack/loom`). None of its units is written by
hand. The declarations are:

| File | Host | Role |
| --- | --- | --- |
| `modules/nixos/loom.nix` | all | Imports the module, sets `services.loom.user` to the owner account, and gives Nix the read token of the private `loom` input. |
| `configurations/nixos/homestation/loom.nix` | `homestation` | Control host: `loom-serve`, the host listener, `loom-line`, the daily backup and the poll of `main`. |
| `configurations/nixos/nixstation/loom.nix` | `nixstation` | Joined host: `loom-join`. |
| `configurations/nixos/wslstation/loom.nix` | `wslstation` | Joined host: `loom-join`. |

The module creates the units as systemd user units of the owner account, with
lingering, so they start at boot without a login. Check them with
`systemctl --user` as that account.

## Access to the private input

`Nitestack/loom` is private. Nix fetches it with a fine-grained GitHub token
that can only read that repository (Contents: read-only). It is stored in
`secrets/shared/nix.yaml` (key `access-tokens`, one `nix.conf` line
`access-tokens = github.com=<token>`) and included into `nix.conf` from
`/run/secrets/nix-access-tokens`. The CI check reads the same token from the
repository secret `NIX_LOOM_READ_TOKEN`.

The secret exists on a host only after its first switch with this module, and
that switch already has to fetch `loom`. Pass a token once by hand for it:

```sh
sudo env NIX_CONFIG="access-tokens = github.com=$(gh auth token)" nixos-rebuild switch --flake .#<host>
```

Rotate the token with `sops secrets/shared/nix.yaml` and
`gh secret set NIX_LOOM_READ_TOKEN -R Nitestack/infrastructure`, then switch
every host.

## Files the units read

These files are not in Git. Create them on the host before a switch.

| Path | Host | Use |
| --- | --- | --- |
| `~/.local/state/loom/` | `homestation` | State dir: versions, the database and the web UI. The module's default. |
| `~/.config/loom/github-token` | `homestation` | GitHub token for the reads of `loom-serve` and the poll (`control.tokenFile`). |
| `~/.config/loom/backup-passphrase` | `homestation` | Encrypts the backup. Mode `0600`, owned by the owner account. |
| `~/.local/share/loom-backups/` | `homestation` | Backup target. |
| `~/.config/loom/host-token` | joined hosts | Written once by enrolment, not by Nix. |
| `~/loom-runs/` | joined hosts | Worktrees of the runs placed on the host. |

## Verify

On `homestation`:

```sh
systemctl --user status loom-serve loom-line loom-backup.timer loom-update-poll.timer
curl -fsS http://127.0.0.1:7412/api/projects
```

On a joined host:

```sh
systemctl --user status loom-join
journalctl --user -u loom-join -n 50
```

`loom-join` fails at each start, with Loom's own message, until the host is
enrolled. The enrolment and the pin come from the Loom README, section
"Set up Loom on your hosts (NixOS)".

## Upkeep

- The control host's firewall opens its host listener port (7415) on `eno1`
  only. Joined hosts reach it on the LAN.
- The joined hosts take their Loom version from this flake's lock. The control
  host also updates itself through `loom update poll`, so after the control
  moves to a newer Loom, update the input and switch the joined hosts too:
  `nix flake update loom`, then `nix-switch` on each. Otherwise the runs placed
  there are held as `version_mismatch`.
- `loom-line` runs the engine on `127.0.0.1:38233` (`TEMPORAL_ADDRESS`) and the
  repo `Nitestack/loom`. Its GitHub reads use the owner account's own
  `gh auth login`, not the token file.
