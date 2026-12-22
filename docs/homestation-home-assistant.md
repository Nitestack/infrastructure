# Home Assistant on homestation

Home Assistant runs at `https://home.nhanph.am` using the official container
image (`ghcr.io/home-assistant/home-assistant`) in `network_mode: host` for
LAN auto-discovery (mDNS, SSDP, Cast, HomeKit, Matter). Configuration and
secrets wiring live in
[`home-assistant.nix`](../configurations/nixos/homestation/homelab/home-assistant.nix),
[`sops.nix`](../configurations/nixos/homestation/sops.nix), and
`secrets/hosts/homestation/home-assistant.yaml`.

## Architecture and declarative boundary

Traffic reaches Home Assistant through two paths:

- **LAN / Tailnet:** `https://home.nhanph.am` → Caddy (`172.22.0.2` on the
  `edge` bridge) → `192.168.178.20:8123` (permitted only from `br-*`
  interfaces by nftables; port `8123` is not exposed directly to the LAN).
- **Public (Cloudflare Tunnel):** Cloudflare → `cloudflared` → Caddy loopback
  tunnel listener (`127.0.0.1:8080`, configured with
  `trusted_proxies static private_ranges`) → `192.168.178.20:8123`.

Home Assistant uses a hybrid layout under `/var/lib/homelab/home-assistant/config`:

- **Declarative, read-only from Nix / sops:**
  - `/config/configuration.yaml` (`homeassistant:`, `default_config:`,
    `frontend.themes`, `recorder.purge_keep_days: 30`, `logger`, and
    `!include` entries for UI editors).
  - `/config/secrets.yaml` (rendered via `sops-nix` with `home_latitude`,
    `home_longitude`, and `home_elevation`).
- **One-time seeded via `systemd.tmpfiles.rules` (writable afterwards):**
  - `themes/`, `automations.yaml`, `scripts.yaml`, `scenes.yaml`.
  - `.storage/http` — seeded directly in the confirmed `stable` slot with
    `use_x_forwarded_for: true`, `trusted_proxies` (`172.16.0.0/12`,
    `127.0.0.1/32`, `::1/128`), `ip_ban_enabled: true`, and
    `login_attempts_threshold: 5`. Home Assistant 2026.11+ deprecates `http:`
    in `configuration.yaml` and automatically reverts unpromoted YAML migrations
    after 5 minutes; seeding `.storage/http` directly avoids both the revert
    and repair warnings.
- **Persistent UI-managed state:** `.storage/`, `home-assistant_v2.db`,
  `custom_components/`, `themes/`, and UI-edited YAML files.

## First-run onboarding

Open `https://home.nhanph.am` after activation and walk through the four-step
onboarding wizard:

1. **Create your smart home / Owner account**
   - Enter display name, username, and a strong generated password (save it in
     Vaultwarden at `https://vault.nhanph.am`).
   - Treat this account as the break-glass administrator. Additional household
     accounts with non-admin roles can be added later under
     **Settings → People**.
2. **Home location and units**
   - Home Assistant reads `name: Home`, `Europe/Berlin`, `metric`, `EUR`, `DE`,
     and `latitude`/`longitude`/`elevation` from `/config/configuration.yaml`
     and `/config/secrets.yaml`. Confirm the pre-filled location and click
     **Next**.
   - To change coordinates later, update
     `sops secrets/hosts/homestation/home-assistant.yaml` rather than editing in
     the UI (YAML values stay authoritative).
3. **Analytics**
   - Choose your preferred diagnostics/analytics sharing level (safe to leave
     disabled) and click **Next**.
4. **Discovered devices**
   - LAN devices discovered via `network_mode: host` (such as Google Cast TVs
     or FRITZ!Box) appear here. You can configure them right away or click
     **Finish** and set them up later under **Settings → Devices & Services**.

## Immediate post-onboarding hardening

Because `home.nhanph.am` is reachable through Cloudflare Tunnel:

1. **Enable TOTP MFA immediately**
   - Open your user profile (bottom-left avatar) → **Security** →
     **Multi-factor authentication modules** → **Authenticator app**.
   - Scan the QR code with Ente Auth (`https://2fa.nhanph.am`) and store backup
     codes in Vaultwarden.
2. **Verify external / internal URLs**
   - Check **Settings → System → Network → Home Assistant URL** shows
     `https://home.nhanph.am` for both Internet and Local network.
3. **Login ban recovery (`ip_ban_enabled`)**
   - Five consecutive failed logins ban the client IP (forwarded through Caddy
     via `X-Forwarded-For`). To unban an IP from a `homestation` shell, remove
     the entry from `/var/lib/homelab/home-assistant/config/ip_bans.yaml` and
     restart the service:
     ```sh
     sudo systemctl restart homelab-home-assistant.service
     ```

## Outgoing mail (SMTP)

Home Assistant 2026.11+ deprecates `notify: platform: smtp` in
`configuration.yaml` in favour of UI config entries (`notify.send_message`
entities). On `homestation`, the SMTP config entry (`smtp.protonmail.ch`, port
`587`, `STARTTLS`, sender `noreply@npham.de`) is stored under
`/var/lib/homelab/home-assistant/config/.storage/`.

If you ever re-create `/var/lib/homelab/home-assistant/config` from scratch, add
the **SMTP** integration under **Settings → Devices & Services → Add Integration
→ SMTP** using `homelab.smtp` settings and the `smtp/password` secret from
`secrets/hosts/homestation/infra.yaml`.

To test outgoing mail after onboarding:

- Go to **Developer Tools → Actions** → select **`notify.send_message`** →
  pick the `notify.email_*` target entity, enter a test message, and run
  **Perform action**.

## Companion App (iOS and Android)

1. Install the official **Home Assistant** app on your phone.
2. Connect to `https://home.nhanph.am` and sign in with your account and TOTP
   code.
3. After signing in, enable push notifications and location/geofencing sensors
   as desired. Home Assistant's mobile app integration automatically uses
   `https://home.nhanph.am` both inside the LAN (resolved via AdGuard Home to
   Caddy) and remotely (via Cloudflare Tunnel).

## Community extensions (Marketplace)

Home Assistant 2026.11+ replaces HACS with the built-in
[Marketplace](https://www.home-assistant.io/integrations/marketplace) system
integration, which is already active out of the box via `default_config:` — no
manual installation is needed:

- **Catalog installs:** Browsing and installing community integrations (under
  `/config/custom_components/`), dashboard cards (`/config/www/community/`),
  and themes (`/config/themes/`, already wired via `frontend.themes` in
  `configuration.yaml`) from the catalog works without a GitHub account.
- **Optional GitHub connection:** To add custom repositories outside the
  catalog or raise GitHub API rate limits, connect GitHub under
  **Settings → Devices & Services → Marketplace → Reconfigure / Connect GitHub**
  using the device code flow.
- **Optional OIDC SSO:** If Pocket ID (`https://id.nhanph.am`) SSO is ever
  desired, `hass-oidc-auth` can be installed as a custom integration through
  the Marketplace.

## Operational notes and caveats

- **Sops secret types:** Keep `latitude`, `longitude`, and `elevation` in
  `secrets/hosts/homestation/home-assistant.yaml` double-quoted as YAML strings
  (`type:str`). `sops-install-secrets` rejects numeric YAML scalars during
  NixOS activation, whereas `templates."home-assistant-secrets.yaml"` renders
  their contents unquoted so Home Assistant parses them as numbers.
- **Bluetooth startup message:** `default_config:` enables Bluetooth
  auto-discovery. Because `homestation` currently has no Bluetooth adapter and
  the container does not grant `NET_ADMIN`/`NET_RAW`, Home Assistant logs a
  single `habluetooth.manager` permission error on startup; this is harmless.
- **USB Zigbee / Thread dongles and HomeKit Bridge:** When adding a USB radio
  stick later, pass its stable `/dev/serial/by-id/...` symlink via
  `services.app.privileges.devices`. Avahi mDNS (`UDP 5353`) is already active on
  `homestation`; exposing a HomeKit Bridge later only requires opening its
  configured TCP port (default `21063`) in `networking.firewall`.

## Backup and recovery

The local Restic pipeline stops `homelab-home-assistant.service` (with a 30s stop
grace period so SQLite cleanly flushes its WAL) and stages
`/var/lib/homelab/home-assistant/config` as `home-assistant-config` before
replicating offsite to OneDrive. This covers `.storage/`, `home-assistant_v2.db`,
custom components, dashboard resources, themes, and UI automations. See
[Homestation backup and recovery](homestation-backup-recovery.md).
