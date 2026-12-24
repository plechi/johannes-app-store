Pocket ID protects the web interface; it does not sign you in to Jellyfin or create Jellyfin accounts.

**Before installing**, restrict access to the Jellyfin site to the intended administrator until setup is complete. Any `home-users` member who reaches the unfinished wizard can claim the first administrator account.

1. Open the configured HTTPS site in a browser, sign in with Pocket ID as a member of `home-users`, and allow the groups scope.
2. In the Jellyfin wizard, choose a local administrator name and a strong, unique password. Add library folders under `/media` (the read-only Runtipi media directory), or add them later. Leave automatic port mapping off and finish the wizard.
3. Sign in with the new Jellyfin credentials. Create individual accounts under **Dashboard → Users** before sharing access.

Use a browser on phones and tablets. Native clients that cannot follow the Pocket ID redirect and retain the gateway cookie cannot connect, even with Quick Connect. No direct Jellyfin port is published.

On shared devices, sign out of Jellyfin, visit `/oauth2/sign_out` on the same site, and sign out of Pocket ID. Group changes take effect at the next gateway login; a gateway cookie lasts up to eight hours.
