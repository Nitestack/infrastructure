# Renovate Setup

Dependency updates (Nix flake inputs, OpenTofu providers, GitHub Actions,
OpenCode npm plugins, and OCI images referenced in Nix modules) are handled by
[Renovate](https://docs.renovatebot.com). The update policy itself lives in
[`renovate.json`](../renovate.json); this doc only covers the one-time GitHub
App setup.

## Install the app

Install the [Renovate GitHub App](https://github.com/apps/renovate) on this
repository (or your fork).

## Repository settings

Under the repo's **Settings > Dependencies** tab:

- **Silent Mode** — Disable, so Renovate opens PRs instead of just logging.
- **Renovate > Automated PRs** — Enable.
- **Renovate > Require config file** — Enable, so Renovate only runs because
  `renovate.json` is present, not on its own defaults.

## Database and sidecar majors

Renovate does not propose major updates for `postgres`, `redis`, `valkey`, or
`gotenberg` images. These sidecars stay on the version each app's upstream
compose file uses, and a Postgres major needs a dump and restore anyway. Bump
them by hand when the app's upstream docs move. Minor and patch updates still
arrive as PRs.
