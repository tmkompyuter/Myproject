alter table public.profiles enable row level security;
alter table public.halls enable row level security;
alter table public.hall_private enable row level security;
alter table public.menu_items enable row level security;
alter table public.packages enable row level security;
alter table public.package_menu_items enable row level security;
alter table public.hall_availability enable row level security;
alter table public.booking_requests enable row level security;

revoke all on table
  public.profiles,
  public.halls,
  public.hall_private,
  public.menu_items,
  public.packages,
  public.package_menu_items,
  public.hall_availability,
  public.booking_requests
from public, anon, authenticated;

grant usage on schema public to anon, authenticated;

grant select on table
  public.halls,
  public.menu_items,
  public.packages,
  public.package_menu_items
to anon, authenticated;

grant select on table public.profiles to authenticated;
grant update (full_name, email, role, hall_id)
  on table public.profiles to authenticated;

grant insert, update, delete on table public.halls to authenticated;
grant select, insert, update, delete on table public.hall_private to authenticated;
grant insert, update, delete on table public.menu_items to authenticated;
grant insert, update, delete on table public.packages to authenticated;
grant insert, update, delete on table public.package_menu_items to authenticated;
grant select, insert, update, delete on table public.hall_availability to authenticated;
grant select, insert, update, delete on table public.booking_requests to authenticated;
grant all on table
  public.profiles,
  public.halls,
  public.hall_private,
  public.menu_items,
  public.packages,
  public.package_menu_items,
  public.hall_availability,
  public.booking_requests
to service_role;

create policy profiles_select_own
  on public.profiles
  for select
  to authenticated
  using (id = (select auth.uid()));

create policy profiles_superadmin_select_all
  on public.profiles
  for select
  to authenticated
  using (public.is_superadmin());

create policy profiles_update_own
  on public.profiles
  for update
  to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

create policy profiles_superadmin_update_all
  on public.profiles
  for update
  to authenticated
  using (public.is_superadmin())
  with check (public.is_superadmin());

create policy halls_public_read_approved
  on public.halls
  for select
  to anon, authenticated
  using (status = 'approved');

create policy halls_admin_read_own
  on public.halls
  for select
  to authenticated
  using (public.is_hall_admin_of(id));

create policy halls_admin_update_own
  on public.halls
  for update
  to authenticated
  using (public.is_hall_admin_of(id))
  with check (public.is_hall_admin_of(id));

create policy halls_superadmin_all
  on public.halls
  for all
  to authenticated
  using (public.is_superadmin())
  with check (public.is_superadmin());

create policy hall_private_admin_and_superadmin
  on public.hall_private
  for all
  to authenticated
  using (public.is_superadmin() or public.is_hall_admin_of(hall_id))
  with check (public.is_superadmin() or public.is_hall_admin_of(hall_id));

create policy menu_items_public_read_active_approved
  on public.menu_items
  for select
  to anon, authenticated
  using (
    is_active
    and exists (
      select 1
      from public.halls as h
      where h.id = menu_items.hall_id
        and h.status = 'approved'
    )
  );

create policy menu_items_admin_and_superadmin
  on public.menu_items
  for all
  to authenticated
  using (public.is_superadmin() or public.is_hall_admin_of(hall_id))
  with check (public.is_superadmin() or public.is_hall_admin_of(hall_id));

create policy packages_public_read_approved
  on public.packages
  for select
  to anon, authenticated
  using (
    exists (
      select 1
      from public.halls as h
      where h.id = packages.hall_id
        and h.status = 'approved'
    )
  );

create policy packages_admin_and_superadmin
  on public.packages
  for all
  to authenticated
  using (public.is_superadmin() or public.is_hall_admin_of(hall_id))
  with check (public.is_superadmin() or public.is_hall_admin_of(hall_id));

create policy package_menu_items_public_read_approved
  on public.package_menu_items
  for select
  to anon, authenticated
  using (
    exists (
      select 1
      from public.packages as p
      join public.menu_items as m
        on m.id = package_menu_items.menu_item_id
       and m.hall_id = p.hall_id
      join public.halls as h
        on h.id = p.hall_id
      where p.id = package_menu_items.package_id
        and m.is_active
        and h.status = 'approved'
    )
  );

create policy package_menu_items_admin_and_superadmin
  on public.package_menu_items
  for all
  to authenticated
  using (
    public.is_superadmin()
    or (
      exists (
        select 1
        from public.packages as p
        where p.id = package_menu_items.package_id
          and public.is_hall_admin_of(p.hall_id)
      )
      and exists (
        select 1
        from public.menu_items as m
        where m.id = package_menu_items.menu_item_id
          and public.is_hall_admin_of(m.hall_id)
      )
    )
  )
  with check (
    public.is_superadmin()
    or (
      exists (
        select 1
        from public.packages as p
        where p.id = package_menu_items.package_id
          and public.is_hall_admin_of(p.hall_id)
      )
      and exists (
        select 1
        from public.menu_items as m
        where m.id = package_menu_items.menu_item_id
          and public.is_hall_admin_of(m.hall_id)
      )
    )
  );

create policy hall_availability_admin_read_own
  on public.hall_availability
  for select
  to authenticated
  using (public.is_hall_admin_of(hall_id));

create policy hall_availability_admin_insert_blocked
  on public.hall_availability
  for insert
  to authenticated
  with check (
    public.is_hall_admin_of(hall_id)
    and status = 'blocked'
    and booking_request_id is null
  );

create policy hall_availability_admin_update_blocked
  on public.hall_availability
  for update
  to authenticated
  using (public.is_hall_admin_of(hall_id) and status = 'blocked')
  with check (
    public.is_hall_admin_of(hall_id)
    and status = 'blocked'
    and booking_request_id is null
  );

create policy hall_availability_admin_delete_blocked
  on public.hall_availability
  for delete
  to authenticated
  using (public.is_hall_admin_of(hall_id) and status = 'blocked');

create policy hall_availability_superadmin_all
  on public.hall_availability
  for all
  to authenticated
  using (public.is_superadmin())
  with check (public.is_superadmin());

create or replace view public.hall_availability_public
with (security_invoker = false)
as
  select a.hall_id, a.date, a.slot, a.status
  from public.hall_availability as a
  join public.halls as h on h.id = a.hall_id
  where h.status = 'approved';

comment on view public.hall_availability_public is
  'Public availability projection; exposes only hall_id, date, slot, and status for approved halls.';

revoke all on table public.hall_availability_public from public, anon, authenticated;
grant select on table public.hall_availability_public to anon, authenticated;

create policy booking_requests_customer_read_own
  on public.booking_requests
  for select
  to authenticated
  using (customer_id = (select auth.uid()));

create policy booking_requests_hall_admin_read_own_hall
  on public.booking_requests
  for select
  to authenticated
  using (public.is_hall_admin_of(hall_id));

create policy booking_requests_superadmin_all
  on public.booking_requests
  for all
  to authenticated
  using (public.is_superadmin())
  with check (public.is_superadmin());
