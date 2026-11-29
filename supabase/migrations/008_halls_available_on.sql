-- 008_halls_available_on.sql
-- Returns the ids of approved halls that have a free slot on a given date, or
-- a specific slot on that date, respecting each hall's slot configuration.
-- Callable by anyone. Safe to run twice.

create or replace function public.halls_available_on(
  for_date date,
  for_slot public.booking_slot default null
)
returns setof uuid
language plpgsql
security definer
set search_path = ''
as $$
begin
  return query
    select distinct h.id
    from public.halls as h
    cross join lateral jsonb_object_keys(h.slots) as k
    where h.status = 'approved'
      and (for_slot is null or k::public.booking_slot = for_slot)
      and not exists (
        select 1
        from public.hall_availability as a
        where a.hall_id = h.id
          and a.date = for_date
          and a.slot = k::public.booking_slot
          and a.status in ('booked', 'blocked')
      );
end;
$$;

revoke all on function public.halls_available_on(date, public.booking_slot)
  from public;
grant execute on function public.halls_available_on(date, public.booking_slot)
  to anon, authenticated, service_role;
