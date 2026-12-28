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
Deploy it after applying the SQL migrations:

```bash
supabase db push
supabase functions deploy contact-submit --no-verify-jwt
```

The function uses Supabase's server-side `SUPABASE_SERVICE_ROLE_KEY` environment variable. Never copy that key into Flutter, Vercel's public build arguments, or GitHub.

After the updated frontend is deployed and the Edge Function is working, apply the follow-up migration that removes direct INSERT access to `public.messages`. This prevents callers from bypassing the rate-limited endpoint.

The public contact endpoint is limited to five submissions per source IP per hour. Add a server-verified CAPTCHA (for example, Cloudflare Turnstile) as an additional anti-abuse layer before relying on the form for high-volume traffic.
