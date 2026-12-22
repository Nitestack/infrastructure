# Forgejo on homestation

Forgejo runs at `https://git.nhanph.am` with PostgreSQL 18, Forgejo Actions
disabled, Pocket ID SSO-only web login (`ENABLE_INTERNAL_SIGNIN = false`),
built-in Git over SSH on port `2222`, and outgoing mail via `homelab.smtp`.
Runtime settings and secrets live declaratively in
[`forgejo.nix`](../configurations/nixos/homestation/homelab/forgejo.nix),
[`sops.nix`](../configurations/nixos/homestation/sops.nix), and
`secrets/hosts/homestation/forgejo.yaml`.

Everything that Forgejo stores in PostgreSQL rather than `app.ini` is
configured once after activation and preserved by backups.

## One-time Pocket ID OIDC setup

Forgejo stores OAuth2/OIDC authentication sources in PostgreSQL, so the Pocket
ID client is registered once via CLI.

1. In Pocket ID (`https://id.nhanph.am`), create an OIDC client:
   - **Name:** `Forgejo`
   - **Callback URL:** `https://git.nhanph.am/user/oauth2/pocket-id/callback`
   - **Access:** restrict to your intended user or group.
   - **PKCE:** optional (Forgejo v17 sends S256 PKCE automatically).
2. Activate the NixOS configuration on `homestation` (`nix-switch`), then register
   the authentication source once from a `homestation` shell:

```sh
docker exec forgejo-web forgejo admin auth add-oauth \
  --name pocket-id \
  --provider openidConnect \
  --key '<CLIENT_ID>' \
  --secret '<CLIENT_SECRET>' \
  --auto-discover-url https://id.nhanph.am/.well-known/openid-configuration \
  --skip-local-2fa \
  --scopes openid --scopes email --scopes profile
```

3. Open `https://git.nhanph.am` and sign in via Pocket ID. Because no local
   account is created beforehand, the first user created through Pocket ID is
   automatically promoted to site admin.

To rotate the OIDC client secret later, look up the source ID and update it in
place on `homestation`:

```sh
docker exec forgejo-web forgejo admin auth list
docker exec forgejo-web forgejo admin auth update-oauth \
  --id <ID> \
  --name pocket-id \
  --provider openidConnect \
  --key '<CLIENT_ID>' \
  --secret '<CLIENT_SECRET>' \
  --auto-discover-url https://id.nhanph.am/.well-known/openid-configuration \
  --scopes openid --scopes email --scopes profile
```

## SSH, GPG keys, and Git over SSH

User SSH keys and GPG commit-signing keys are stored per account in PostgreSQL
and added in Forgejo under **Settings → SSH / GPG Keys** after signing in.

Cloudflare Tunnel proxies HTTP/HTTPS only (with Cloudflare's 100 MB per-request
upload limit). Built-in Git over SSH therefore listens on port `2222` over LAN
and Tailscale (`192.168.178.20`). [`modules/home/git.nix`](../modules/home/git.nix)
configures `Host git.nhanph.am` with `User git` and `Port 2222` so standard SSH
clone URLs work without specifying a port.

## Backup and recovery

The local Restic pipeline stops `homelab-forgejo.service` to stage
`/var/lib/homelab/forgejo/data` (`forgejo-data`, including Git repositories and
LFS objects) and creates a logical PostgreSQL dump at
`postgres/forgejo.sql.gz` before replicating offsite to OneDrive. See
[Homestation backup and recovery](homestation-backup-recovery.md).
