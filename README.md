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

There is intentionally **no admin page or sign-in page on the public website**. Manage the site directly in the Supabase Dashboard using your own Supabase account:

- **Profile, projects, skills, education and certificates:** Database → Table Editor. Edit the relevant rows and preserve the publish flags.
- **Profile and project images:** Storage → the `portfolio-media` bucket. Upload the image, copy its public URL, then update the matching image URL field in the relevant table.
- **Contact messages:** Database → Table Editor → `messages`. Read submissions and update their status there.

Keep the existing RLS policies. Do not make portfolio tables publicly writable. The public site should only read published content and send contact messages through the server-side Edge Function.

## Contact form security

The contact form submits through the Supabase Edge Function in `supabase/functions/contact-submit`. The function validates input, enforces a request-size limit, and applies a server-side rate limit of five submissions per source IP per hour.

The Edge Function uses Supabase's server-side `SUPABASE_SERVICE_ROLE_KEY`. Never place that key in Flutter or any public client.

The final migration `20261228202500_disable_direct_contact_inserts.sql` is intentionally not applied yet. Apply it only after the deployed contact form and Edge Function have been verified end-to-end; it removes the old direct INSERT path on `public.messages`. A server-verified CAPTCHA such as Cloudflare Turnstile can be added as a further anti-abuse layer later.
