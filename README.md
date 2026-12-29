# Taher Islam — Developer Portfolio

Responsive Flutter Web portfolio with Supabase Auth, PostgreSQL, Row Level Security and Storage.

## Local development
Install Flutter stable with web support, then run:

```bash
flutter pub get
flutter run -d chrome --dart-define=SUPABASE_URL="$SUPABASE_URL" --dart-define=SUPABASE_PUBLISHABLE_KEY="$SUPABASE_PUBLISHABLE_KEY"
```

## Vercel
Build command: `bash scripts/vercel-build.sh`
Output directory: `build/web`
Set `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` as Vercel environment variables for Production, Preview and Development.

The publishable key is intended for browser use. Never expose a Supabase service-role key in Flutter.

## Admin setup
Create an admin user through Supabase Authentication. Then assign that user's UUID the `admin` role in `public.user_roles` using the Supabase SQL editor. Do not allow public self-registration for admin accounts.

## Security deployment

The contact form submits through the Supabase Edge Function in `supabase/functions/contact-submit`.

For the currently connected production Supabase project, the preparatory rate-limit migrations have already been applied and the Edge Function has already been deployed. The updated Flutter frontend is still awaiting PR review/deployment.

**Important deployment order:** do not run `supabase db push` while the old production frontend is still live. That command can apply the final migration that removes direct INSERT access to `public.messages`, which would break the old contact form.

After the updated frontend is deployed and the Edge Function has been verified, apply the final migration `20261228202500_disable_direct_contact_inserts.sql`. For a fresh environment, review and apply migrations in the documented order rather than blindly applying all pending migrations before deploying the frontend.

The function uses Supabase's server-side `SUPABASE_SERVICE_ROLE_KEY` environment variable. Never copy that key into Flutter, Vercel's public build arguments, or GitHub.

The public contact endpoint is limited to five submissions per source IP per hour. Add a server-verified CAPTCHA (for example, Cloudflare Turnstile) as an additional anti-abuse layer before relying on the form for high-volume traffic.

## Private admin access

The `/admin` route does not appear in the public navigation. It uses a Supabase email magic link instead of a password form. The client requests a link with account creation disabled, then the dashboard independently checks `public.user_roles` and only loads admin data when the signed-in user's role is `admin`. Keep the `user_roles` RLS policies in place.

In Supabase Dashboard → Authentication → URL Configuration, add the exact production callback URL `https://taher-islam-portfolio.vercel.app/admin` to the Redirect URLs allow list. Keep the Site URL set to the production portfolio origin. The magic-link email must be sent to an existing Supabase Auth user who has the `admin` role; do not enable public sign-ups for this dashboard.
