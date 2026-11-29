-- storage.objects is owned by Supabase: never ALTER or GRANT it here.
-- Safe to run twice.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('hall-photos', 'hall-photos', true, 5242880,
   array['image/jpeg', 'image/png', 'image/webp', 'image/avif']),
  ('menu-images', 'menu-images', true, 5242880,
   array['image/jpeg', 'image/png', 'image/webp', 'image/avif'])
on conflict (id) do update
set name = excluded.name,
    public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists hall_photos_public_read on storage.objects;
create policy hall_photos_public_read
  on storage.objects for select to anon, authenticated
  using (bucket_id = 'hall-photos');

drop policy if exists menu_images_public_read on storage.objects;
create policy menu_images_public_read
  on storage.objects for select to anon, authenticated
  using (bucket_id = 'menu-images');

drop policy if exists hall_images_admin_upload_own_hall on storage.objects;
create policy hall_images_admin_upload_own_hall
  on storage.objects for insert to authenticated
  with check (
    bucket_id in ('hall-photos', 'menu-images')
    and (
      public.is_superadmin()
      or exists (
        select 1 from public.profiles as p
        where p.id = (select auth.uid())
          and p.role = 'hall_admin'
          and p.hall_id::text = (storage.foldername(name))[1]
      )
    )
  );

drop policy if exists hall_images_admin_update_own_hall on storage.objects;
create policy hall_images_admin_update_own_hall
  on storage.objects for update to authenticated
  using (
    bucket_id in ('hall-photos', 'menu-images')
    and (
      public.is_superadmin()
      or exists (
        select 1 from public.profiles as p
        where p.id = (select auth.uid())
          and p.role = 'hall_admin'
          and p.hall_id::text = (storage.foldername(name))[1]
      )
    )
  )
  with check (
    bucket_id in ('hall-photos', 'menu-images')
    and (
      public.is_superadmin()
      or exists (
        select 1 from public.profiles as p
        where p.id = (select auth.uid())
          and p.role = 'hall_admin'
          and p.hall_id::text = (storage.foldername(name))[1]
      )
    )
  );

drop policy if exists hall_images_admin_delete_own_hall on storage.objects;
create policy hall_images_admin_delete_own_hall
  on storage.objects for delete to authenticated
  using (
    bucket_id in ('hall-photos', 'menu-images')
    and (
      public.is_superadmin()
      or exists (
        select 1 from public.profiles as p
        where p.id = (select auth.uid())
          and p.role = 'hall_admin'
          and p.hall_id::text = (storage.foldername(name))[1]
      )
    )
  );