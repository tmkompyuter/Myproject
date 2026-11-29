-- step2b_tests.sql
-- Manual test script for Step 2B part 1 (functions 005-009).
--
-- PostgreSQL cannot run in this build environment, so these tests are NOT
-- executed here. They are written to be pasted into the Supabase SQL Editor
-- after the seed data (Step 2B part 2) is present, in the order given.
-- Each block is self-contained and prints a labelled result or a clear error.
--
-- Prerequisites (created by the seed migration, not by this file):
--   - two approved halls H1, H2 with day/evening slots and capacity 10..300
--   - H1 admin profile A1 (role hall_admin, hall_id = H1) and its auth user
--   - customer profile C1 and its auth user
--   - H1 fixed package PKG_FIXED (economy/standard/premium, price 100, min 10)
--   - H1 custom package PKG_CUSTOM (custom, base fee 20, min 10)
--   - H1 active menu items MI1 (price 30), MI2 (price 25)
--   - PKG_CUSTOM links none; PKG_FIXED links MI1 and MI2 (optional)
--
-- Run each request as the named user (Supabase SQL Editor "Run as" or anon).

begin;
-- ===========================================================================
-- A. Price calculation
-- ===========================================================================

-- A1. Fixed package: price_per_person x guests. Expect price 100, total 1500.
select public.calculate_booking_price(:H1, :PKG_FIXED, 15, array[]::uuid[]) as a1;

-- A2. Custom package with two selected items: (20 + 30 + 25) x 15 = 1125.
select public.calculate_booking_price(:H1, :PKG_CUSTOM, 15, array[:MI1, :MI2]::uuid[]) as a2;

-- A3. Custom package with no items: must raise (at least one item required).
-- Expect: 'A custom package requires at least one menu item'.
select public.calculate_booking_price(:H1, :PKG_CUSTOM, 15, array[]::uuid[]) as a3_should_fail;

-- A4. Guest count below package minimum: must raise.
-- Expect: 'Guest count must be at least 10'.
select public.calculate_booking_price(:H1, :PKG_FIXED, 5, array[]::uuid[]) as a4_should_fail;

-- A5. Selected item belongs to another hall: must raise.
-- Expect: '... invalid, inactive, or belong to another hall'.
select public.calculate_booking_price(:H1, :PKG_CUSTOM, 15, array[:MI_OTHER_HALL]::uuid[]) as a5_should_fail;

-- ===========================================================================
-- B. create_booking_request
-- ===========================================================================

-- B1. Past event date: must raise 'Event date must be a future date'.
-- Run as C1.
select public.create_booking_request(:H1, :PKG_FIXED, current_date, 'day', 15, '+99360000001') as b1_should_fail;

-- B2. Invalid slot key (hall only offers day/evening): must raise.
-- Run as C1. Use a future date.
select public.create_booking_request(:H1, :PKG_FIXED, current_date + interval '30 days', 'morning', 15, '+99360000001') as b2_should_fail;

-- B3. Guest count outside hall capacity: must raise.
-- Run as C1.
select public.create_booking_request(:H1, :PKG_FIXED, current_date + interval '30 days', 'day', 9999, '+99360000001') as b3_should_fail;

-- B4. Anon (no auth): must raise 'You must be signed in to request a booking'.
-- Run as anon.
select public.create_booking_request(:H1, :PKG_FIXED, current_date + interval '30 days', 'day', 15, '+99360000001') as b4_should_fail;

-- B5. Successful creation. Run as C1. Record the returned id as :REQ1.
select public.create_booking_request(:H1, :PKG_FIXED, current_date + interval '30 days', 'day', 15, '+99360000001', 'note', array[]::uuid[]) as b5_ok;

-- B6. Duplicate pending request by the same user for same hall/date/slot: fail.
-- Run as C1.
select public.create_booking_request(:H1, :PKG_FIXED, current_date + interval '30 days', 'day', 15, '+99360000002') as b6_should_fail;

-- ===========================================================================
-- C. approve_booking_request
-- ===========================================================================

-- C1. Anon cannot approve. Run as anon.
select public.approve_booking_request(:REQ1) as c1_should_fail;

-- C2. Customer cannot approve. Run as C1.
select public.approve_booking_request(:REQ1) as c2_should_fail;

-- C3. Hall admin cannot approve another hall's request. Run as A2 (admin of H2).
select public.approve_booking_request(:REQ1) as c3_should_fail;

-- C4. Successful approval. Run as A1. Expect status 'approved'.
select public.approve_booking_request(:REQ1) as c4_ok;

-- C5. Approving a second request for the same slot must fail clearly.
-- Run as C1: create a second request for the same slot, then run as A1.
select public.create_booking_request(:H1, :PKG_FIXED, current_date + interval '30 days', 'day', 20, '+99360000003') as c5_req2;
-- Run as A1. Expect 'That slot is already booked or blocked for this date'.
select public.approve_booking_request(:REQ2) as c5_should_fail;

-- ===========================================================================
-- D. halls_available_on
-- ===========================================================================

-- D1. Before approval of REQ1 the hall is available on that date.
-- Run as anon (before C4 in order, but listed here for clarity).
select public.halls_available_on(:EVENT_DATE, 'day') as d1_available;

-- D2. After approval (C4) the hall is hidden for that date/slot.
-- Run as anon. Expect H1 NOT in the result.
select public.halls_available_on(:EVENT_DATE, 'day') as d2_hidden;

-- ===========================================================================
-- E. reject_booking_request and slot freeing
-- ===========================================================================

-- E1. Reject the approved REQ1. Run as A1. Expect status 'rejected'.
select public.reject_booking_request(:REQ1) as e1_rejected;

-- E2. After rejection the hall is available again for that date/slot.
-- Run as anon. Expect H1 in the result.
select public.halls_available_on(:EVENT_DATE, 'day') as e2_available_again;

-- E3. Reject an already-rejected request: must raise.
-- Run as A1. Expect 'This request is already rejected'.
select public.reject_booking_request(:REQ1) as e3_should_fail;

-- ===========================================================================
-- F. halls_with_min_price view
-- ===========================================================================

-- F1. View lists approved halls with min fixed-package price. Run as anon.
-- Expect H1 with min_price_per_person = 100.
select id, min_price_per_person from public.halls_with_min_price where id = :H1;

rollback;
-- Using rollback keeps these tests from polluting the database. Remove the
-- begin/rollback wrapper if you want the changes to persist for manual review.
