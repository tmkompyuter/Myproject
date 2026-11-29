-- 006_create_booking_request.sql
-- Inserts a customer booking request. Prices and snapshots are computed on the
-- server; the caller never passes a price. Write function: authenticated only.
-- Safe to run twice.

create or replace function public.create_booking_request(
  hall_id uuid,
  package_id uuid,
  event_date date,
  slot public.booking_slot,
  guest_count integer,
  phone text,
  note text default null,
  selected_menu_item_ids uuid[] default array[]::uuid[]
)
returns public.booking_requests
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id     uuid := auth.uid();
  v_hall        public.halls%rowtype;
  v_pkg         public.packages%rowtype;
  v_price       jsonb;
  v_price_pp    numeric(12, 2);
  v_total       numeric(14, 2);
  v_items_snap  jsonb;
  v_slots       jsonb;
  v_slot_exists boolean;
  v_pending_today integer;
  v_dup         integer;
  v_taken       integer;
  v_new_row     public.booking_requests%rowtype;
begin
  -- Auth required.
  if v_user_id is null then
    raise exception 'You must be signed in to request a booking'
      using errcode = '42501';
  end if;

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

  -- Event date must be in the future.
  if event_date is null or event_date <= current_date then
    raise exception 'Event date must be a future date' using errcode = 'P0003';
  end if;

  -- Slot key must exist in the hall's slot configuration.
  v_slots := v_hall.slots;
  select (v_slots ? slot::text) into v_slot_exists;
  if not v_slot_exists then
    raise exception 'The selected slot is not offered by this hall'
      using errcode = 'P0003';
  end if;

  -- Guest count within the hall's capacity range.
  if guest_count is null
    or guest_count < v_hall.capacity_min
    or guest_count > v_hall.capacity_max then
    raise exception 'Guest count must be between % and %',
      v_hall.capacity_min, v_hall.capacity_max
      using errcode = 'P0003';
  end if;

  -- Phone not empty.
  if phone is null or btrim(phone) = '' then
    raise exception 'A contact phone number is required' using errcode = 'P0003';
  end if;

  -- Slot must not already be booked or blocked.
  select count(*) into v_taken
  from public.hall_availability as a
  where a.hall_id = hall_id
    and a.date = event_date
    and a.slot = slot
    and a.status in ('booked', 'blocked');
  if v_taken > 0 then
    raise exception 'That slot is already booked or blocked for this date'
      using errcode = 'P0003';
  end if;

  -- Reject a duplicate pending request by the same user for same hall/date/slot.
  select count(*) into v_dup
  from public.booking_requests as r
  where r.hall_id = hall_id
    and r.customer_id = v_user_id
    and r.event_date = event_date
    and r.slot = slot
    and r.status = 'new';
  if v_dup > 0 then
    raise exception
      'You already have a pending request for this hall, date and slot'
      using errcode = 'P0003';
  end if;

  -- At most 10 pending requests per user per day.
  select count(*) into v_pending_today
  from public.booking_requests as r
  where r.customer_id = v_user_id
    and r.status = 'new'
    and r.created_at >= date_trunc('day', now());
  if v_pending_today >= 10 then
    raise exception 'You cannot submit more than 10 pending requests per day'
      using errcode = 'P0003';
  end if;

  -- Compute price and snapshot server-side.
  v_price := public.calculate_booking_price(
    hall_id, package_id, guest_count, selected_menu_item_ids
  );
  v_price_pp   := (v_price ->> 'price_per_person')::numeric(12, 2);
  v_total      := (v_price ->> 'total_price')::numeric(14, 2);
  v_items_snap := coalesce(v_price -> 'items', '[]'::jsonb);

  -- Insert and return the new request.
  insert into public.booking_requests (
    hall_id, customer_id, package_id, event_date, slot, guest_count,
    phone, note, status, selected_menu_item_ids, selected_items_snapshot,
    price_per_person_snapshot, total_price_snapshot
  )
  values (
    hall_id, v_user_id, package_id, event_date, slot, guest_count,
    phone, note, 'new', coalesce(selected_menu_item_ids, array[]::uuid[]),
    v_items_snap, v_price_pp, v_total
  )
  returning * into v_new_row;

  return v_new_row;
end;
$$;

revoke all on function public.create_booking_request(
  uuid, uuid, date, public.booking_slot, integer, text, text, uuid[]
) from public, anon;
grant execute on function public.create_booking_request(
  uuid, uuid, date, public.booking_slot, integer, text, text, uuid[]
) to authenticated, service_role;
