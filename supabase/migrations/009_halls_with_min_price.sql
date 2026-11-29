-- 009_halls_with_min_price.sql
-- View: every hall plus the lowest price_per_person among its
-- economy/standard/premium packages, computed live. security_invoker = true so
-- RLS on halls and packages still applies. Safe to run twice.

drop view if exists public.halls_with_min_price cascade;

create view public.halls_with_min_price
with (security_invoker = true)
as
  select h.*,
         (
           select min(p.price_per_person)
           from public.packages as p
           where p.hall_id = h.id
             and p.level in ('economy', 'standard', 'premium')
         ) as min_price_per_person
  from public.halls as h;

comment on view public.halls_with_min_price is
  'Approved and pending halls plus the live lowest fixed-package price_per_person. RLS applies via security_invoker.';

revoke all on table public.halls_with_min_price from public, anon, authenticated;
grant select on table public.halls_with_min_price to anon, authenticated;
