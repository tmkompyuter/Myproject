-- 005_calculate_booking_price.sql
-- Server-side price calculation. Callable by anon and authenticated so the
-- website can show a live total. Prices are never trusted from the caller.
-- Safe to run twice.

create or replace function public.calculate_booking_price(
  hall_id uuid,
  package_id uuid,
  guest_count integer,
  selected_menu_item_ids uuid[] default array[]::uuid[]
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_hall        public.halls%rowtype;
  v_pkg         public.packages%rowtype;
  v_base_fee    numeric(12, 2);
  v_items_total numeric(12, 2) := 0;
  v_price       numeric(12, 2);
  v_total       numeric(14, 2);
  v_items       jsonb;
  v_count       integer;
  v_selected    uuid[];
begin
  v_selected := coalesce(selected_menu_item_ids, array[]::uuid[]);

  -- Hall must exist and be approved.
  select * into v_hall from public.halls where id = hall_id;
  if not found then
    raise exception 'Hall not found' using errcode = 'P0002';
  end if;
  if v_hall.status <> 'approved' then
    raise exception 'Hall is not approved' using errcode = 'P0003';
  end if;

  -- Package must belong to the hall.
  select * into v_pkg
  from public.packages
  where id = package_id and hall_id = hall_id;
  if not found then
    raise exception 'Package not found for this hall' using errcode = 'P0002';
  end if;

  -- Guest count must meet the package minimum.
  if guest_count is null or guest_count < v_pkg.min_guests then
    raise exception 'Guest count must be at least %', v_pkg.min_guests
      using errcode = 'P0003';
  end if;

  v_base_fee := v_pkg.price_per_person;

  if v_pkg.level = 'custom' then
    -- A custom package requires at least one selected menu item.
    if coalesce(array_length(v_selected, 1), 0) = 0 then
      raise exception 'A custom package requires at least one menu item'
        using errcode = 'P0003';
    end if;

    -- Selected items must be active and belong to the same hall.
    select count(*), coalesce(sum(m.price_per_person), 0)
      into v_count, v_items_total
    from public.menu_items as m
    where m.id = any(v_selected)
      and m.hall_id = hall_id
      and m.is_active;

    if v_count <> coalesce(array_length(v_selected, 1), 0) then
      raise exception
        'One or more selected menu items are invalid, inactive, or belong to another hall'
        using errcode = 'P0003';
    end if;

    -- Snapshot of the selected items.
    select coalesce(jsonb_agg(
      jsonb_build_object(
        'id', m.id,
        'name_tk', m.name_tk,
        'name_en', m.name_en,
        'name_ru', m.name_ru,
        'price_per_person', m.price_per_person,
        'category', m.category
      )
      order by m.category, m.name_tk
    ), '[]'::jsonb)
      into v_items
    from public.menu_items as m
    where m.id = any(v_selected)
      and m.hall_id = hall_id
      and m.is_active;

    v_price := v_base_fee + v_items_total;
  else
    -- Fixed package (economy/standard/premium): snapshot of its linked items.
    select coalesce(jsonb_agg(
      jsonb_build_object(
        'id', m.id,
        'name_tk', m.name_tk,
        'name_en', m.name_en,
        'name_ru', m.name_ru,
        'price_per_person', m.price_per_person,
        'category', m.category
      )
      order by m.category, m.name_tk
    ), '[]'::jsonb)
      into v_items
    from public.menu_items as m
    join public.package_menu_items as pm on pm.menu_item_id = m.id
    where pm.package_id = package_id
      and m.hall_id = hall_id
      and m.is_active;

    v_price := v_base_fee;
  end if;

  v_total := v_price * guest_count;

  return jsonb_build_object(
    'price_per_person', v_price,
    'total_price', v_total,
    'items', v_items
  );
end;
$$;

revoke all on function public.calculate_booking_price(uuid, uuid, integer, uuid[])
  from public, anon;
grant execute on function public.calculate_booking_price(uuid, uuid, integer, uuid[])
  to anon, authenticated, service_role;
