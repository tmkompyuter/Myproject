# Toý Mekany - project spec
Stack: React + Vite + TypeScript + Tailwind, react-router, i18next, Supabase (Postgres, Auth, Storage, Edge Functions). Deploy on Vercel or Netlify. Currency: TMT.
Languages: Turkmen (default, tk), English (en), Russian (ru). Turkmen letters: ä ž ň ö ü ç ş ý must render correctly.
Regions: Ashgabat (city), Ahal, Balkan, Dashoguz, Lebap, Mary. Hall has a region plus a separate city/town text (e.g. Turkmenabat is in Lebap).

## Roles
- customer: browse, send booking requests, see only own requests.
- hall_admin: manages exactly ONE hall (own info, photos, menu items, packages, availability calendar, booking requests of that hall). Cannot see or change other halls.
- superadmin: full access, manages all halls and users.
A user must NEVER be able to change their own role or hall link.

## Data model (Postgres)
- profiles: id (= auth user id), full_name, email, role (customer | hall_admin | superadmin, default customer), hall_id nullable.
- halls: name_tk/en/ru, description_tk/en/ru, region, city, address, capacity_min, capacity_max, phone, latitude, longitude, status (pending | approved), featured, photos, amenities (tk/en/ru), slot_count (1 or 2), slots (key day/evening with label tk/en/ru, start, end; default day 12:00-16:00, evening 18:00-23:00).
- hall_private: hall_id, owner_name, admin_email. Readable only by that hall's admin and superadmin (never public).
- menu_items: hall_id, category (starter | main | side | dessert | drink | other), name_tk/en/ru, description_tk/en/ru, image, price_per_person, is_active.
- packages: hall_id, level (economy | standard | premium | custom), name_tk/en/ru, price_per_person (fixed for economy/standard/premium; optional base fee for custom, default 0), min_guests, services (list with tk/en/ru text), updated_at.
- package_menu_items: package_id, menu_item_id.
- hall_availability: hall_id, date, slot (day | evening), status (booked | blocked), booking_request_id, note. UNIQUE(hall_id, date, slot).
- booking_requests: hall_id, customer_id, package_id, event_date, slot, guest_count, phone, note, status (new | approved | rejected), selected_menu_item_ids, selected_items_snapshot, price_per_person_snapshot, total_price_snapshot, created_at.

## Business rules
- Price is calculated on the server (database function), never trusted from the browser. Fixed packages: price_per_person x guests (guests >= min_guests). Custom: (base fee + sum of selected menu item prices) x guests. Snapshots keep old requests unchanged when prices change.
- Pending requests do not block a slot. Approving a request books its slot in one atomic database function and fails if the slot is already booked or blocked. Rejecting frees the slot.
- Public can read approved halls, active menu items, packages, and availability (date, slot, status only). Customers read only their own requests. Hall admins read/write only their own hall's data.
- Superadmin creates a hall with the hall admin's email; a server-side Edge Function invites that email as hall_admin. No shared passwords.

## Pages
Home (search), halls list (filters: region, guests, max budget per person, package level, date and slot), hall detail (gallery, amenities, map, packages with photo menus, custom menu builder with live price, slot calendar with sun/moon indicators green/red/gray and legend, booking form), login/register, my requests, /manage (hall admin), /admin (superadmin).

## Out of scope for now
Payments, reviews, notifications.
