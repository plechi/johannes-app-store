# Johannes app store

A curated Runtipi 4.13+ catalogue for a LAN with Pocket ID and Caddy. **Not a standalone public deployment.** The app definitions are public, but each server supplies its own private configuration.

| App | Access | First use |
| --- | --- | --- |
| Mealie | `home-users` | Pocket ID with a verified email. Administrators also need `server-admins`. |
| Paperless-ngx | `server-admins` | Pocket ID with the groups scope; members administer the archive. |
| Immich | `home-users` | Claim the first administrator over a private tunnel before opening LAN access. |
| Jellyfin | `home-users` | Pocket ID browser gateway, then Jellyfin's own accounts. Not native TV sign-in. |
| ownCloud Infinite Scale | `home-users` | Browser OIDC with automatic account creation. Native sync clients are not configured. |

## Install

1. The administrator must provision the clients, server overrides and HTTPS routes first. Adding this Git URL alone is not enough.
2. In Runtipi, choose the **Johannes** store, not an identically named official app. Keep custom configuration enabled and the port unchanged. Do not enable external or local Traefik exposure.
3. Read the app's first-run instructions. Open `https://<app-id>.<your-domain>` after startup. Direct ports are bound only to the server's loopback interface.

## Maintain

Each `apps/<id>/oidc.yaml` declares the access group, callbacks, public/confidential client type and optional generated password names. `terraform/` discovers these manifests, looks up existing groups and manages one client per app. Clients remain registered when an app is uninstalled. No login-time registration service is necessary.

Use a separate private Terraform state file outside this checkout, an API key scoped to client writes and group reads, and `TF_VAR_domain` for your deployment. The issuer is `https://login.<your-domain>`. Never commit state, plans, tokens, rendered templates or environment files.

After reviewing and applying the plan, pipe `terraform -chdir=terraform output -json deployment` directly over SSH to the reviewed `scripts/home-store-sync` installed on Debian. It writes `/opt/runtipi/user-config/johannes/<id>` and `/opt/pocket-id/store/apps.caddy`. It expects a Docker network called `johannes-login` with HTTPS access to the host, plus a Caddy `public_cert` snippet and a read-only mount of the store directory at `/etc/caddy/store`. Validate and reload Caddy. Only create `immich-ready` in the mounted directory after claiming Immich; remove it before resetting the library.

Use the store slug `johannes`. For updates, review the upstream release and configuration, change the pinned images and `config.json` version, and increment `tipi_version`. Test with the Runtipi Compose builder and the local overrides before publication. Review new OAuth redirects and group assignments before applying Terraform.
