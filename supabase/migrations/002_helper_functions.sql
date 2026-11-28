create or replace function public.is_superadmin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles as p
    where p.id = (select auth.uid())
      and p.role = 'superadmin'
  );
$$;

create or replace function public.is_hall_admin_of(target_hall_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles as p
    where p.id = (select auth.uid())
      and p.role = 'hall_admin'
      and p.hall_id = target_hall_id
  );
$$;

revoke all on function public.is_superadmin() from public;
revoke all on function public.is_hall_admin_of(uuid) from public;
grant execute on function public.is_superadmin() to authenticated, service_role;
grant execute on function public.is_hall_admin_of(uuid) to authenticated, service_role;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, email, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    new.email,
    'customer'
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

create trigger on_auth_user_created_create_profile
  after insert on auth.users
  for each row
  execute function public.handle_new_user();

create or replace function public.protect_profile_privileges()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null or public.is_superadmin() then
    return new;
  end if;

  if new.role is distinct from old.role
    or new.hall_id is distinct from old.hall_id then
    raise exception 'Only a superadmin can change a profile role or hall assignment'
      using errcode = '42501';
  end if;

  if new.id is distinct from old.id
    or new.email is distinct from old.email
    or new.created_at is distinct from old.created_at then
    raise exception 'Users may update only their own full name'
      using errcode = '42501';
  end if;

  return new;
end;
$$;

create trigger profiles_00_protect_privileges
  before update on public.profiles
  for each row
  execute function public.protect_profile_privileges();

create or replace function public.protect_hall_publication_fields()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null or public.is_superadmin() then
    return new;
  end if;

  if new.status is distinct from old.status
    or new.featured is distinct from old.featured then
    raise exception 'Only a superadmin can change hall status or featured state'
      using errcode = '42501';
  end if;

  return new;
end;
$$;

create trigger halls_00_protect_publication_fields
  before update on public.halls
  for each row
  execute function public.protect_hall_publication_fields();

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger profiles_90_set_updated_at
  before update on public.profiles
  for each row
  execute function public.set_updated_at();
create trigger halls_90_set_updated_at
  before update on public.halls
  for each row
  execute function public.set_updated_at();
create trigger hall_private_90_set_updated_at
  before update on public.hall_private
  for each row
  execute function public.set_updated_at();
create trigger menu_items_90_set_updated_at
  before update on public.menu_items
  for each row
  execute function public.set_updated_at();
create trigger packages_90_set_updated_at
  before update on public.packages
  for each row
  execute function public.set_updated_at();
create trigger package_menu_items_90_set_updated_at
  before update on public.package_menu_items
  for each row
  execute function public.set_updated_at();
create trigger booking_requests_90_set_updated_at
  before update on public.booking_requests
  for each row
  execute function public.set_updated_at();
create trigger hall_availability_90_set_updated_at
  before update on public.hall_availability
  for each row
  execute function public.set_updated_at();
