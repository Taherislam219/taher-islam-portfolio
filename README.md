# Taher Islam — Developer Portfolio

Responsive Flutter Web portfolio using Supabase for published content, contact submissions, PostgreSQL, Row Level Security (RLS), and Storage.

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

The publishable key is intended for browser use. Never expose a Supabase service-role key in Flutter, Vercel public build arguments, or GitHub.

## Managing portfolio content

The public homepage has **no sign-in button or admin navigation**. Normal visitors see the portfolio only. Admin access is available through the unlisted `/admin-access` route:

1. Open `https://<your-domain>/admin-access` and enter the email address of the existing Supabase Auth account assigned the `admin` role.
2. The app requests a Magic Link with account creation disabled. The link redirects to `/admin`.
3. The app checks the signed-in user's row in `public.user_roles`. Only the `admin` role opens the dashboard; unauthenticated and non-admin visitors are returned to the public homepage.
4. The dashboard can read and update visitor messages, profile details and profile photo, and skills.

Add the exact production callback URL `https://<your-domain>/admin` under Supabase Authentication → URL Configuration → Redirect URLs. Add a preview callback separately when testing a Vercel preview deployment. Keep the existing RLS and Storage policies: the Flutter route check is only a user-interface gate, while Supabase policies enforce access to the underlying data.

Projects, education/experience and certificates can still be managed directly in Supabase Dashboard → Table Editor until those editors are added to the dashboard. Never place a Supabase service-role key in Flutter or any public client.

## Contact form security

The contact form submits through the Supabase Edge Function in `supabase/functions/contact-submit`. The function validates input, enforces a request-size limit, and applies a server-side rate limit of five submissions per source IP per hour.

The Edge Function uses Supabase's server-side `SUPABASE_SERVICE_ROLE_KEY`. Never place that key in Flutter or any public client.

The final migration `20261228202500_disable_direct_contact_inserts.sql` is intentionally not applied yet. Apply it only after the deployed contact form and Edge Function have been verified end-to-end; it removes the old direct INSERT path on `public.messages`. A server-verified CAPTCHA such as Cloudflare Turnstile can be added as a further anti-abuse layer later.
