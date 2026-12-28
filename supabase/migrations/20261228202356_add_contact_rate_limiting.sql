-- Server-side contact submission with an atomic per-IP rate limit.
create table if not exists private.contact_rate_limits (
  ip_hash text not null,
  created_at timestamptz not null default pg_catalog.now()
);

create index if not exists contact_rate_limits_ip_created_idx
  on private.contact_rate_limits (ip_hash, created_at desc);

alter table private.contact_rate_limits enable row level security;
revoke all on table private.contact_rate_limits from public, anon, authenticated;

create or replace function public.submit_contact_message(
  p_ip_hash text,
  p_sender_name text,
  p_sender_email text,
  p_subject text,
  p_message text
)
returns void
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_recent_count integer;
begin
  if p_ip_hash is null or p_ip_hash !~ '^[0-9a-f]{64}$'
     or p_sender_name is null
     or pg_catalog.char_length(pg_catalog.btrim(p_sender_name)) < 2
     or pg_catalog.char_length(pg_catalog.btrim(p_sender_name)) > 120
     or p_sender_email is null
     or pg_catalog.char_length(p_sender_email) > 254
     or p_sender_email !~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'
     or p_subject is null
     or pg_catalog.char_length(pg_catalog.btrim(p_subject)) < 2
     or pg_catalog.char_length(pg_catalog.btrim(p_subject)) > 160
     or p_message is null
     or pg_catalog.char_length(pg_catalog.btrim(p_message)) < 10
     or pg_catalog.char_length(pg_catalog.btrim(p_message)) > 5000 then
    raise exception using errcode = '22023', message = 'invalid_contact_submission';
  end if;

  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(p_ip_hash, 0));

  delete from private.contact_rate_limits
  where created_at < pg_catalog.now() - interval '1 day';

  select pg_catalog.count(*)::integer
    into v_recent_count
    from private.contact_rate_limits
   where ip_hash = p_ip_hash
     and created_at > pg_catalog.now() - interval '1 hour';

  if v_recent_count >= 5 then
    raise exception using errcode = 'P0001', message = 'rate_limit_exceeded';
  end if;

  insert into private.contact_rate_limits (ip_hash) values (p_ip_hash);

  insert into public.messages (sender_name, sender_email, subject, message, status)
  values (
    pg_catalog.btrim(p_sender_name),
    pg_catalog.btrim(p_sender_email),
    pg_catalog.btrim(p_subject),
    pg_catalog.btrim(p_message),
    'unread'
  );
end;
$function$;

revoke all on function public.submit_contact_message(text, text, text, text, text) from public, anon, authenticated;
grant execute on function public.submit_contact_message(text, text, text, text, text) to service_role;
