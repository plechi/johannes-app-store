Open the configured HTTPS address and choose **Pocket ID**. Paperless creates your account at first sign-in and grants full archive administration from the `server-admins` group claim. No manual promotion is required.

A separate `local-recovery` administrator prevents public first-user setup. Its generated password stays in the server configuration. Regular password login is hidden; the Django admin and API can still accept local credentials. For mobile clients, use an API token from **My Profile**.

Upload PDFs and scans through the web interface or place them in `data/consume` under the app's data directory. Paperless removes files after import. Office document conversion is not included.
