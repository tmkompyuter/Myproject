create type public.app_role as enum ('customer', 'hall_admin', 'superadmin');
create type public.hall_region as enum (
  'ashgabat',
  'ahal',
  'balkan',
  'dashoguz',
  'lebap',
  'mary'
);
create type public.hall_status as enum ('pending', 'approved');
create type public.menu_category as enum (
  'starter',
  'main',
  'side',
  'dessert',
  'drink',
  'other'
);
create type public.package_level as enum (
  'economy',
  'standard',
  'premium',
  'custom'
);
create type public.booking_slot as enum ('day', 'evening');
create type public.availability_status as enum ('booked', 'blocked');
create type public.booking_status as enum ('new', 'approved', 'rejected');

create table public.halls (
  id uuid primary key default gen_random_uuid(),
  name_tk text not null,
  name_en text not null,
  name_ru text not null,
  description_tk text not null default '',
  description_en text not null default '',
  description_ru text not null default '',
  region public.hall_region not null,
  city text not null,
  address text not null default '',
  capacity_min integer not null default 1 check (capacity_min >= 0),
  capacity_max integer not null default 1 check (capacity_max >= 0),
  phone text,
  latitude numeric(9, 6) check (latitude between -90 and 90),
  longitude numeric(9, 6) check (longitude between -180 and 180),
  status public.hall_status not null default 'pending',
  featured boolean not null default false,
  photos jsonb not null default '[]'::jsonb
    check (jsonb_typeof(photos) = 'array'),
  amenities jsonb not null default '{}'::jsonb
    check (jsonb_typeof(amenities) = 'object'),
  slot_count smallint not null default 2 check (slot_count in (1, 2)),
  slots jsonb not null default
    '{
      "day": {
        "label": {"tk": "Gündiz", "en": "Day", "ru": "День"},
        "start": "12:00",
        "end": "16:00"
      },
      "evening": {
        "label": {"tk": "Agşam", "en": "Evening", "ru": "Вечер"},
        "start": "18:00",
        "end": "23:00"
      }
    }'::jsonb
    check (jsonb_typeof(slots) = 'object'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint halls_capacity_range check (capacity_min <= capacity_max)
);

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  email text unique,
  role public.app_role not null default 'customer',
  hall_id uuid references public.halls(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint profiles_hall_admin_requires_hall check (
    role <> 'hall_admin' or hall_id is not null
  )
);

create table public.hall_private (
  hall_id uuid primary key references public.halls(id) on delete cascade,
  owner_name text not null,
  admin_email text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.menu_items (
  id uuid primary key default gen_random_uuid(),
  hall_id uuid not null references public.halls(id) on delete cascade,
  category public.menu_category not null,
  name_tk text not null,
  name_en text not null,
  name_ru text not null,
  description_tk text not null default '',
  description_en text not null default '',
  description_ru text not null default '',
  image text,
  price_per_person numeric(12, 2) not null default 0
    check (price_per_person >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.packages (
  id uuid primary key default gen_random_uuid(),
  hall_id uuid not null references public.halls(id) on delete cascade,
  level public.package_level not null,
  name_tk text not null,
  name_en text not null,
  name_ru text not null,
  price_per_person numeric(12, 2) not null default 0
    check (price_per_person >= 0),
  min_guests integer not null default 1 check (min_guests > 0),
  services jsonb not null default '[]'::jsonb
    check (jsonb_typeof(services) = 'array'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.package_menu_items (
  id uuid primary key default gen_random_uuid(),
  package_id uuid not null references public.packages(id) on delete cascade,
  menu_item_id uuid not null references public.menu_items(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint package_menu_items_unique_pair unique (package_id, menu_item_id)
);

create table public.booking_requests (
  id uuid primary key default gen_random_uuid(),
  hall_id uuid not null references public.halls(id) on delete restrict,
  customer_id uuid not null references public.profiles(id) on delete restrict,
  package_id uuid references public.packages(id) on delete set null,
  event_date date not null,
  slot public.booking_slot not null,
  guest_count integer not null check (guest_count > 0),
  phone text not null,
  note text,
  status public.booking_status not null default 'new',
  selected_menu_item_ids uuid[] not null default array[]::uuid[],
  selected_items_snapshot jsonb not null default '[]'::jsonb
    check (jsonb_typeof(selected_items_snapshot) = 'array'),
  price_per_person_snapshot numeric(12, 2) not null default 0
    check (price_per_person_snapshot >= 0),
  total_price_snapshot numeric(14, 2) not null default 0
    check (total_price_snapshot >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.hall_availability (
  id uuid primary key default gen_random_uuid(),
  hall_id uuid not null references public.halls(id) on delete cascade,
  date date not null,
  slot public.booking_slot not null,
  status public.availability_status not null,
  booking_request_id uuid references public.booking_requests(id) on delete set null,
  note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint hall_availability_booked_request check (
    (status = 'booked' and booking_request_id is not null)
    or (status = 'blocked' and booking_request_id is null)
  ),
  constraint hall_availability_hall_date_slot_unique unique (hall_id, date, slot)
);

create index profiles_hall_id_idx
  on public.profiles (hall_id)
  where hall_id is not null;
create index halls_region_idx on public.halls (region);
create index menu_items_hall_id_idx on public.menu_items (hall_id);
create index packages_hall_id_idx on public.packages (hall_id);
create index package_menu_items_menu_item_id_idx
  on public.package_menu_items (menu_item_id);
create index booking_requests_hall_id_idx on public.booking_requests (hall_id);
create index booking_requests_customer_id_idx
  on public.booking_requests (customer_id);
create index booking_requests_event_date_idx
  on public.booking_requests (event_date);
