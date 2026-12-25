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
