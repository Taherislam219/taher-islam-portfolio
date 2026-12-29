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

## Contact form email verification

The contact form uses Supabase Auth email OTP. A visitor must receive and enter the six-digit code before the message can be submitted. The Edge Function additionally verifies the access token with Supabase Auth, checks that the email is confirmed and matches the submitted sender address, and then applies the existing five-per-IP-per-hour database rate limit.

### Required Supabase Dashboard email-template setup

Before deploying the OTP flow, configure **both** templates so every visitor receives a numeric code rather than a magic link:

1. Open Authentication → Email Templates → **Magic Link** (sometimes labelled “Magic link or OTP”). Use the `{{ .Token }}` variable and do not include `{{ .ConfirmationURL }}`.
2. Open Authentication → Email Templates → **Confirm signup**. Also use `{{ .Token }}` and do not include `{{ .ConfirmationURL }}`.

Suggested HTML for either template:

```html
<h2>Verify your email</h2>
<p>Enter this six-digit code in the contact form:</p>
<p style="font-size:28px;font-weight:700;letter-spacing:6px">{{ .Token }}</p>
<p>If you did not request this code, you can ignore this email.</p>
```

Email OTP and email confirmation must remain enabled in Authentication → Sign In / Providers → Email. For reliable production delivery, configure a custom SMTP provider under Authentication → SMTP Settings and verify its sender domain. Supabase's default email service has restrictive sending limits and is intended for testing.

The first OTP request for a new email can create an unconfirmed Supabase Auth user; the email is not considered verified until the visitor successfully enters the code. Verified visitors can be retained as confirmed Auth users. This is Supabase Auth's built-in passwordless flow; it does not create a public admin page.

### Safe deployment order

1. Configure both templates and production email delivery.
2. Deploy the Flutter contact form and the `contact-submit` Edge Function together. The function now requires a valid JWT and independently checks the verified email.
3. Test with a real inbox and confirm a message is saved only after successful OTP verification.
4. Only after that end-to-end test, apply `supabase/migrations/20261228202500_disable_direct_contact_inserts.sql` to revoke the legacy direct-insert path.

Do not enable the new Edge Function's JWT requirement on production before the OTP-enabled frontend is deployed, or the existing contact form will stop working.

### Contact form abuse protection

The Edge Function validates input, enforces a request-size limit, and applies a server-side rate limit of five submissions per source IP per rolling hour. The rate limit remains in force after email verification.

Never place the Supabase service-role key in Flutter or any public client.
