# Homestation Pocket ID

Pocket ID is the identity provider at `id.nhanph.am`. It is declared in
[`pocket-id.nix`](../configurations/nixos/homestation/homelab/pocket-id.nix).

## State

| Path | Purpose | Backup |
| --- | --- | --- |
| `/var/lib/homelab/pocket-id/data` | `pocket-id.db`, `francis.db`, `uploads/` | Yes, `pocket-id-data` stage |
| `/var/lib/homelab/pocket-id/cache` | GeoLite database, default avatars, upgrade tool | No, regenerated |

The `pocket-id/encryption-key` sops secret is required to read the data.
A restored `data` folder without that key cannot start.

Since v3 the container runs as `65532:65532`. Both folders must be owned by
that user. The module creates them with that owner, but it does not change the
owner of existing files.

## Upgrading from v2 to v3

There is no in-place rollback from v3. Upstream guide:
<https://pocket-id.org/docs/setup/upgrade-to-v3>.

1. Take a backup of `/var/lib/homelab/pocket-id/data` before switching.
2. Stop the app and hand the existing data to the new user:

   ```sh
   sudo systemctl stop homelab-pocket-id.service
   sudo chown -R 65532:65532 /var/lib/homelab/pocket-id/data
   ```

3. Switch to the configuration with the v3 image. On first start Pocket ID
   downloads its upgrade tool from GitHub and returns `503` until the
   migration finishes. Check `journalctl -u homelab-pocket-id.service` for
   duplicate e-mail addresses, which v3 reports as errors.
4. After a successful start, remove `EMAIL_API_KEY_EXPIRATION_ENABLED` from
   the app environment if it is still set. v3 only reads it on the first start
   to carry the setting into each user's preferences.

v3 refuses plain `http://` callback URLs except loopback. Check registered
clients for `http://` callbacks before the upgrade.
