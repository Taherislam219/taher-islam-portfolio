# Security policy

## Secrets

- The Flutter web client may contain the Supabase project URL and publishable key. These are public client configuration, not secrets.
- Never place a Supabase service-role key, secret API key, database password, JWT signing secret, or other privileged credential in Flutter code, Git history, or any `.env.example` file.
- Keep local environment files out of Git. The repository's `.gitignore` excludes `.env` and `.env.*`, while allowing the placeholder-only `.env.example`.
- If a privileged credential is ever committed or exposed, rotate it immediately. Removing the file in a later commit does not remove it from Git history.

## Database access

- Keep Row Level Security enabled on every exposed table.
- Public visitors submit contact messages through the `contact-submit` Edge Function. Direct anonymous INSERT access to the messages table should remain disabled after the frontend migration is deployed.
- Admin operations must be authorized by database policies, not only by hiding routes or controls in the Flutter UI.
- Never allow public users to assign themselves an administrator role.

## Contact form

The hardened submission path validates data on the server and applies an atomic limit of five submissions per source IP hash per hour. IP addresses are HMAC-hashed with the server-side Supabase service-role key before being stored in the private rate-limit table; raw IP addresses are not stored.

A CAPTCHA such as Cloudflare Turnstile is still recommended as an additional layer. Its token must be verified server-side; never trust a client-only CAPTCHA result.

## Authentication

Enable Supabase Auth leaked-password protection in the project Auth password-security settings. Consider MFA for administrator accounts and restrict administrator account creation to a trusted process.

## Deployment

The Vercel configuration applies baseline transport, framing, MIME-sniffing, referrer, and browser-permission headers. Test any future Content Security Policy in report-only mode first and verify Flutter, Google Fonts, Supabase requests, storage images, and authentication flows before enforcing it.

## Dependency management

Commit the application's `pubspec.lock` after generating it with the project's supported Flutter SDK. Pin the Flutter SDK used by CI and deployment, and review dependency updates before production builds.
