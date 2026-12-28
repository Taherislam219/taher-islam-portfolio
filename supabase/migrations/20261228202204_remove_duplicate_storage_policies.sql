-- Remove redundant storage policies while preserving one policy per operation.
-- The retained policies have the same predicates and roles as the duplicates.
drop policy if exists "Admins delete portfolio media" on storage.objects;
drop policy if exists "Admins upload portfolio media" on storage.objects;
drop policy if exists "Admins update portfolio media" on storage.objects;
