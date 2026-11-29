-- 007_approve_reject.sql
-- Server-side approval and rejection of booking requests. Only the hall's
-- admin or a superadmin may call these. Approval books the slot atomically and
-- fails if the slot is already taken; rejection frees a previously booked slot.
-- Write functions: authenticated only. Safe to run twice.

create or replace function public.approve_booking_request(request_id uuid)
returns public.booking_requests
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_req         public.booking_requests%rowtype;
  v_hall_id     uuid;
  v_existing    integer;
  v_updated     public.booking_requests%rowtype;
begin
  if auth.uid() is null then
    raise exception 'You must be signed in to approve a booking'
      using errcode = '42501';
  end if;

  -- Lock the request row for the duration of the transaction.
  select * into v_req
  from public.booking_requests
  where id = request_id
  for update;
  if not found then
    raise exception 'Booking request not found' using errcode = 'P0002';
  end if;

  v_hall_id := v_req.hall_id;

  -- Caller must be that hall's admin or a superadmin.
  if not (public.is_hall_admin_of(v_hall_id) or public.is_superadmin()) then
    raise exception 'Only the hall admin or a superadmin can approve bookings'
      using errcode = '42501';
  end if;

  -- Only 'new' requests can be approved.
  if v_req.status <> 'new' then
    raise exception 'Only a new request can be approved (current status: %)',
      v_req.status using errcode = 'P0003';
  end if;

  -- The slot must not already be booked or blocked.
  select count(*) into v_existing
  from public.hall_availability as a
  where a.hall_id = v_hall_id
    and a.date = v_req.event_date
    and a.slot = v_req.slot
    and a.status in ('booked', 'blocked');
  if v_existing > 0 then
    raise exception 'That slot is already booked or blocked for this date'
      using errcode = 'P0003';
  end if;

  -- Book the slot atomically.
  insert into public.hall_availability (hall_id, date, slot, status, booking_request_id)
  values (v_hall_id, v_req.event_date, v_req.slot, 'booked', request_id);

  -- Set the request status to approved.
  update public.booking_requests
    set status = 'approved'
    where id = request_id
    returning * into v_updated;

  return v_updated;
end;
$$;

revoke all on function public.approve_booking_request(uuid)
  from public, anon;
grant execute on function public.approve_booking_request(uuid)
  to authenticated, service_role;


create or replace function public.reject_booking_request(request_id uuid)
returns public.booking_requests
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_req         public.booking_requests%rowtype;
  v_hall_id     uuid;
  v_was_approved boolean;
  v_updated     public.booking_requests%rowtype;
begin
  if auth.uid() is null then
    raise exception 'You must be signed in to reject a booking'
      using errcode = '42501';
  end if;

  -- Lock the request row.
  select * into v_req
  from public.booking_requests
  where id = request_id
  for update;
  if not found then
    raise exception 'Booking request not found' using errcode = 'P0002';
  end if;

  v_hall_id := v_req.hall_id;

  -- Caller must be that hall's admin or a superadmin.
  if not (public.is_hall_admin_of(v_hall_id) or public.is_superadmin()) then
    raise exception 'Only the hall admin or a superadmin can reject bookings'
      using errcode = '42501';
  end if;

  -- 'new' and 'approved' requests may be rejected; 'rejected' cannot.
  if v_req.status = 'rejected' then
    raise exception 'This request is already rejected' using errcode = 'P0003';
  end if;

  v_was_approved := (v_req.status = 'approved');

  -- If it was approved, delete its booked availability row to free the slot.
  if v_was_approved then
    delete from public.hall_availability
    where hall_id = v_hall_id
      and date = v_req.event_date
      and slot = v_req.slot
      and status = 'booked'
      and booking_request_id = request_id;
  end if;

  -- Set the request status to rejected.
  update public.booking_requests
    set status = 'rejected'
    where id = request_id
    returning * into v_updated;

  return v_updated;
end;
$$;

revoke all on function public.reject_booking_request(uuid)
  from public, anon;
grant execute on function public.reject_booking_request(uuid)
  to authenticated, service_role;
