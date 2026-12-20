# Homestation Service Inventory

This inventory is a human-oriented map of the services currently configured for
`homestation`. The Nix configuration is authoritative; update this table in the
same change whenever an app is added, removed, renamed, or its exposure changes.

`Public` means the homelab module includes the app in Cloudflare Tunnel ingress.
It does not imply anonymous access: each service may still require its own
authentication. `Private` apps are available through the local HTTPS ingress
but are excluded from generated tunnel ingress. `Internal` apps have no app
hostname.

| Service | Exposure | Purpose | Configuration |
| --- | --- | --- | --- |
| AdGuard Home | Special Caddy host `dns.nhanph.am` | LAN DNS and filtering | [`adguard-home.nix`](../configurations/nixos/homestation/homelab/adguard-home.nix) |
| AdventureLog | Public `travel.nhanph.am` | Travel journal | [`adventure-log.nix`](../configurations/nixos/homestation/homelab/adventure-log.nix) |
| AudioMuse-AI | Private `muse.nhanph.am` | Music analysis and processing | [`audiomuse-ai.nix`](../configurations/nixos/homestation/homelab/audiomuse-ai.nix) |
| Beets | Internal | Music-library management | [`beets/default.nix`](../configurations/nixos/homestation/homelab/beets/default.nix) |
| Beszel | Public `status.nhanph.am` | Host and container monitoring | [`beszel.nix`](../configurations/nixos/homestation/homelab/beszel.nix) |
| BookOrbit | Public `lib.nhanph.am` | E-book library, reader, and Book Dock | [`bookorbit.nix`](../configurations/nixos/homestation/homelab/bookorbit.nix) |
| Cockpit | Special Caddy host `cockpit.nhanph.am` (LAN only) | systemd web console: unit status, live journals, starting the backup pipeline | [`cockpit.nix`](../configurations/nixos/homestation/cockpit.nix) |
| Ente | Public `2fa.nhanph.am`; Museum at `ente.nhanph.am` | Ente web application and Museum API | [`ente/default.nix`](../configurations/nixos/homestation/homelab/ente/default.nix) |
| FreshRSS | Public `feed.nhanph.am` | Feed reader | [`freshrss.nix`](../configurations/nixos/homestation/homelab/freshrss.nix) |
| Glance | Public `dash.nhanph.am` | Dashboard | [`glance/default.nix`](../configurations/nixos/homestation/homelab/glance/default.nix) |
| Home Assistant | Public `home.nhanph.am` | Smart home automation (host network) | [`home-assistant.nix`](../configurations/nixos/homestation/homelab/home-assistant.nix), [runbook](homestation-home-assistant.md) |
| Immich | Public `media.nhanph.am` | Photo and video management | [`immich.nix`](../configurations/nixos/homestation/homelab/immich.nix) |
| IT-Tools | Public `it.nhanph.am` | Browser-based technical utilities | [`it-tools.nix`](../configurations/nixos/homestation/homelab/it-tools.nix) |
| Navidrome | Public `music.nhanph.am` | Music streaming | [`navidrome.nix`](../configurations/nixos/homestation/homelab/navidrome.nix) |
| Nextcloud AIO | Private `cloud.nhanph.am` | File collaboration and sync | [`nextcloud.nix`](../configurations/nixos/homestation/homelab/nextcloud.nix) |
| Obsidian LiveSync | Public `obsidian.nhanph.am` | CouchDB endpoint for Obsidian sync | [`obsidian-livesync.nix`](../configurations/nixos/homestation/homelab/obsidian-livesync.nix) |
| Paperless-ngx | Private `docs.nhanph.am` until Pocket ID setup; then public | Household document archive; optional Proton Mail intake through native Proton Bridge | [`paperless.nix`](../configurations/nixos/homestation/homelab/paperless.nix), [`protonmail-bridge.nix`](../configurations/nixos/homestation/protonmail-bridge.nix), [runbook](homestation-paperless.md) |
| Pocket ID | Public `id.nhanph.am` | Identity provider | [`pocket-id.nix`](../configurations/nixos/homestation/homelab/pocket-id.nix), [runbook](homestation-pocket-id.md) |
| Prowlarr | Public `index.nhanph.am` | Indexer management | [`prowlarr.nix`](../configurations/nixos/homestation/homelab/prowlarr.nix) |
| RdtClient | Public `magnets.nhanph.am` | Download-client bridge | [`rdtclient.nix`](../configurations/nixos/homestation/homelab/rdtclient.nix) |
| Shelfmark | Public `books.nhanph.am` | Book discovery and download workflow; delivers into BookOrbit's Book Dock | [`shelfmark.nix`](../configurations/nixos/homestation/homelab/shelfmark.nix) |
| Vaultwarden | Public `vault.nhanph.am` | Password-manager server | [`vaultwarden.nix`](../configurations/nixos/homestation/homelab/vaultwarden.nix) |
| Vikunja | Public `tasks.nhanph.am` | Task management | [`vikunja.nix`](../configurations/nixos/homestation/homelab/vikunja.nix) |
| Wealthfolio | Public `wealth.nhanph.am` | Portfolio tracking | [`wealthfolio.nix`](../configurations/nixos/homestation/homelab/wealthfolio.nix) |
| Floppy | Public `track.nhanph.am` | Media tracking | [`floppy.nix`](../configurations/nixos/homestation/homelab/floppy.nix) |
| Forgejo | Public `git.nhanph.am` | Git forge (Actions disabled; Pocket ID SSO, Git over SSH on port 2222) | [`forgejo.nix`](../configurations/nixos/homestation/homelab/forgejo.nix), [runbook](homestation-forgejo.md) |

Glance also links to `backup.nhanph.am`, but no corresponding homelab app is
declared in this repository. Its ownership and operation are therefore outside
this inventory.

Glance auth secrets (user, password hash, secret key) and the GitHub token are
not passed as environment variables: Docker Compose interpolates `$` sequences
in `env_file` values, which corrupts bcrypt password hashes. They are rendered
as individual sops templates and bind-mounted into the container under
`/run/secrets/`, consumed via Glance's `${secret:NAME}` config syntax.

BookOrbit serves its library at `lib.nhanph.am`. Its books live in
`/var/lib/homelab/bookorbit/books`; Shelfmark writes incoming downloads to the
shared Book Dock at `/var/lib/homelab/bookorbit/book-dock` for review and import
in BookOrbit. Complete BookOrbit's first-run setup with the token rendered in
the protected `bookorbit-app.env` template, then create a library rooted at
`/books`. Shelfmark's environment sets `/bookorbit-bookdock` as its initial
download destination and links back to BookOrbit. If Shelfmark already has
saved download settings, update **Settings → Downloads → Destination** to
`/bookorbit-bookdock`; its saved settings can override environment defaults.
Update Shelfmark's library link to BookOrbit as well if an older URL remains
saved there.

Forgejo runs at `git.nhanph.am` with Forgejo Actions disabled, Pocket ID OIDC
SSO, and built-in Git over SSH on port `2222`; see the
[Forgejo runbook](homestation-forgejo.md) for the one-time OIDC registration
and key setup.

Home Assistant runs at `home.nhanph.am` in host network mode (`network_mode: host`)
for LAN auto-discovery behind Caddy and Cloudflare Tunnel. `/config/configuration.yaml`
and `/config/secrets.yaml` (rendered via sops) are mounted read-only from Nix,
while `.storage/` (including the `http` reverse-proxy store seeded once by
`systemd.tmpfiles` and the imported `smtp` config entry), SQLite state,
UI-edited `automations.yaml`/`scripts.yaml`/`scenes.yaml`, `themes/`, and
`custom_components/` persist in `/var/lib/homelab/home-assistant/config`; see
the [Home Assistant runbook](homestation-home-assistant.md) for onboarding,
MFA, SMTP testing, and Marketplace extensions.
