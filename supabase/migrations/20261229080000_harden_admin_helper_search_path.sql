-- Harden the SECURITY DEFINER admin helper against search_path shadowing.
-- The helper must bypass user_roles RLS, but it still verifies the caller's auth.uid().
create or replace function private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $function$
  select exists (
    select 1
    from public.user_roles
    where user_id = (select auth.uid())
      and role = 'admin'
  );
$function$;

revoke all on function private.is_admin() from public, anon;
grant execute on function private.is_admin() to authenticated;
