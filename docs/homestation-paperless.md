# Paperless-ngx on homestation

Paperless-ngx is the household document archive at `https://docs.nhanph.am`.
The app stores documents in PostgreSQL and its `media` directory. OCR is local
and configured for German, English, and Vietnamese; German is the search
language. Vietnamese is installed as an extra OCR language at container start,
so mixed-language OCR uses more CPU than a single-language setup.

LLM features are explicitly disabled. Paperless's built-in classifier remains
available; it runs locally and does not send documents to a cloud model. See
the [Paperless AI documentation](https://docs.paperless-ngx.com/advanced_usage/).

Outgoing mail (password reset, workflow notifications) uses the shared
`homelab.smtp` settings, like the other homestation apps.

## Authentication and Pocket ID

Paperless-ngx is exposed publicly at `https://docs.nhanph.am` with Pocket ID
OIDC SSO enabled and regular frontend login redirected to Pocket ID. Keep the
local superuser recovery credentials: Paperless retains local authentication
for the Django admin (`/admin`) and API.

Required keys in `secrets/hosts/homestation/paperless.yaml`:

- `db-password`, `secret-key`
- `oidc-client-id`, `oidc-client-secret` (confidential Pocket ID client with
  PKCE enabled and redirect URI
  `https://docs.nhanph.am/accounts/oidc/pocketid/login/callback/`)

Edit secrets with `sops secrets/hosts/homestation/paperless.yaml`. The OIDC
settings follow Paperless's
[OpenID Connect configuration](https://docs.paperless-ngx.com/advanced_usage/).

## Adding documents

- From a phone, scan with its built-in document scanner or a scan app, then
  upload the resulting PDF or image through the Paperless web interface.
- Upload downloaded PDFs or other supported files through the web interface.
- No scanner or watched-folder mount is configured. `consume` is intentionally
  absent; use the web interface for manual imports.

Apache Tika and Gotenberg are enabled for Office files and `.eml` parsing.
The setup follows Paperless's
[official PostgreSQL, Tika, and Gotenberg Compose configuration](https://github.com/paperless-ngx/paperless-ngx/blob/dev/docker/compose/docker-compose.postgres-tika.yml).

## Backup and recovery

The local backup stops `homelab-paperless.service` while it stages Paperless's
`data` and `media` directories. It also creates a compressed PostgreSQL dump
at `postgres/paperless.sql.gz`. The Valkey queue is disposable and is not
backed up. See the
[homestation backup and recovery guide](homestation-backup-recovery.md).
