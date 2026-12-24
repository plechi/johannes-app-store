Immich backs up photos and videos from your phone and lets you search your library and share albums. Allow at least 6 GB of RAM and keep PostgreSQL on local storage. On AMD64, machine learning requires x86-64-v2 or newer.

**Before installing**, provision the Pocket ID client and server configuration. Restrict access to the administrator until setup is complete. Anyone who can reach an unclaimed installation can register as administrator.

1. Open Immich through the restricted route or a tunnel to the server's loopback port 18103. Choose **Getting Started** and register with the exact Pocket ID email of an administrator in `home-users`. Set a unique random password even though local login is disabled.
2. Open the configured HTTPS address and choose **Sign in with Pocket ID**. Immich links the account by email. Verify administrator access before opening the route to others.
3. In the mobile app, enter that same HTTPS address and use Pocket ID. Other `home-users` members get an account on first sign-in.

Immich 3 reads system settings from the server configuration file, not the web editor. Back up both the media library and the database.
