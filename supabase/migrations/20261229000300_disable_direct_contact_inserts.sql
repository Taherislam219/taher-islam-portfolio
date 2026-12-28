-- Run only after the frontend is deployed and the contact-submit Edge Function is active.
-- This closes the legacy direct-insert path so submissions must use the rate-limited function.
drop policy if exists "Visitors can submit contact messages" on public.messages;
revoke insert on table public.messages from anon, authenticated;
