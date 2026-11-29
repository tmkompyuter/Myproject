export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[];

export type AppRole = "customer" | "hall_admin" | "superadmin";
export type HallRegion = "ashgabat" | "ahal" | "balkan" | "dashoguz" | "lebap" | "mary";
export type HallStatus = "pending" | "approved";
export type MenuCategory = "starter" | "main" | "side" | "dessert" | "drink" | "other";
export type PackageLevel = "economy" | "standard" | "premium" | "custom";
export type BookingSlot = "day" | "evening";
export type AvailabilityStatus = "booked" | "blocked";
export type BookingStatus = "new" | "approved" | "rejected";

export type LocalizedText = {
  tk: string;
  en: string;
  ru: string;
};

export type HallSlotConfig = {
  label: LocalizedText;
  start: string;
  end: string;
};

export type HallSlots = Partial<Record<BookingSlot, HallSlotConfig>>;

export type ProfilesRow = {
  id: string;
  full_name: string;
  email: string | null;
  role: AppRole;
  hall_id: string | null;
  created_at: string;
  updated_at: string;
};

export type HallsRow = {
  id: string;
  name_tk: string;
  name_en: string;
  name_ru: string;
  description_tk: string;
  description_en: string;
  description_ru: string;
  region: HallRegion;
  city: string;
  address: string;
  capacity_min: number;
  capacity_max: number;
  phone: string | null;
  latitude: number | null;
  longitude: number | null;
  status: HallStatus;
  featured: boolean;
  photos: Json;
  amenities: Json;
  slot_count: 1 | 2;
  slots: HallSlots;
  created_at: string;
  updated_at: string;
};

export type HallPrivateRow = {
  hall_id: string;
  owner_name: string;
  admin_email: string;
  created_at: string;
  updated_at: string;
};

export type MenuItemsRow = {
  id: string;
  hall_id: string;
  category: MenuCategory;
  name_tk: string;
  name_en: string;
  name_ru: string;
  description_tk: string;
  description_en: string;
  description_ru: string;
  image: string | null;
  price_per_person: number;
  is_active: boolean;
  created_at: string;
  updated_at: string;
};

export type PackagesRow = {
  id: string;
  hall_id: string;
  level: PackageLevel;
  name_tk: string;
  name_en: string;
  name_ru: string;
  price_per_person: number;
  min_guests: number;
  services: LocalizedText[];
  created_at: string;
  updated_at: string;
};

export type PackageMenuItemsRow = {
  id: string;
  package_id: string;
  menu_item_id: string;
  created_at: string;
  updated_at: string;
};

export type HallAvailabilityRow = {
  id: string;
  hall_id: string;
  date: string;
  slot: BookingSlot;
  status: AvailabilityStatus;
  booking_request_id: string | null;
  note: string | null;
  created_at: string;
  updated_at: string;
};

export type BookingRequestsRow = {
  id: string;
  hall_id: string;
  customer_id: string;
  package_id: string | null;
  event_date: string;
  slot: BookingSlot;
  guest_count: number;
  phone: string;
  note: string | null;
  status: BookingStatus;
  selected_menu_item_ids: string[];
  selected_items_snapshot: Json;
  price_per_person_snapshot: number;
  total_price_snapshot: number;
  created_at: string;
  updated_at: string;
};

export type BookingPriceItem = {
  id: string;
  name_tk: string;
  name_en: string;
  name_ru: string;
  price_per_person: number;
  category: MenuCategory;
};

export type BookingPriceResult = {
  price_per_person: number;
  total_price: number;
  items: BookingPriceItem[];
};

export type CalculateBookingPriceArgs = {
  hall_id: string;
  package_id: string;
  guest_count: number;
  selected_menu_item_ids?: string[];
};

export type CreateBookingRequestArgs = {
  hall_id: string;
  package_id: string;
  event_date: string;
  slot: BookingSlot;
  guest_count: number;
  phone: string;
  note?: string | null;
  selected_menu_item_ids?: string[];
};

export type HallsWithMinPriceRow = HallsRow & {
  min_price_per_person: number | null;
};

type Table<Row, Insert, Update = Partial<Row>> = {
  Row: Row;
  Insert: Insert;
  Update: Update;
  Relationships: [];
};

type View<Row> = {
  Row: Row;
  Insert: never;
  Update: never;
  Relationships: [];
};

export type Database = {
  public: {
    Tables: {
      profiles: Table<
        ProfilesRow,
        Partial<ProfilesRow> & Pick<ProfilesRow, "id">
      >;
      halls: Table<
        HallsRow,
        Partial<HallsRow> &
          Pick<
            HallsRow,
            "name_tk" | "name_en" | "name_ru" | "region" | "city"
          >
      >;
      hall_private: Table<
        HallPrivateRow,
        Partial<HallPrivateRow> & Pick<HallPrivateRow, "hall_id" | "owner_name" | "admin_email">
      >;
      menu_items: Table<
        MenuItemsRow,
        Partial<MenuItemsRow> &
          Pick<MenuItemsRow, "hall_id" | "category" | "name_tk" | "name_en" | "name_ru">
      >;
      packages: Table<
        PackagesRow,
        Partial<PackagesRow> &
          Pick<PackagesRow, "hall_id" | "level" | "name_tk" | "name_en" | "name_ru">
      >;
      package_menu_items: Table<
        PackageMenuItemsRow,
        Partial<PackageMenuItemsRow> & Pick<PackageMenuItemsRow, "package_id" | "menu_item_id">
      >;
      hall_availability: Table<
        HallAvailabilityRow,
        Partial<HallAvailabilityRow> & Pick<HallAvailabilityRow, "hall_id" | "date" | "slot">
      >;
      booking_requests: Table<
        BookingRequestsRow,
        Partial<BookingRequestsRow> &
          Pick<
            BookingRequestsRow,
            "hall_id" | "customer_id" | "event_date" | "slot" | "guest_count" | "phone"
          >
      >;
    };
    Views: {
      hall_availability_public: View<
        Pick<HallAvailabilityRow, "hall_id" | "date" | "slot" | "status">
      >;
      halls_with_min_price: View<HallsWithMinPriceRow>;
    };
    Functions: {
      is_superadmin: {
        Args: Record<PropertyKey, never>;
        Returns: boolean;
      };
      is_hall_admin_of: {
        Args: { target_hall_id: string };
        Returns: boolean;
      };
      calculate_booking_price: {
        Args: CalculateBookingPriceArgs;
        Returns: BookingPriceResult;
      };
      create_booking_request: {
        Args: CreateBookingRequestArgs;
        Returns: BookingRequestsRow;
      };
      approve_booking_request: {
        Args: { request_id: string };
        Returns: BookingRequestsRow;
      };
      reject_booking_request: {
        Args: { request_id: string };
        Returns: BookingRequestsRow;
      };
      halls_available_on: {
        Args: { for_date: string; for_slot?: BookingSlot };
        Returns: string;
      };
    };
    Enums: {
      app_role: AppRole;
      hall_region: HallRegion;
      hall_status: HallStatus;
      menu_category: MenuCategory;
      package_level: PackageLevel;
      booking_slot: BookingSlot;
      availability_status: AvailabilityStatus;
      booking_status: BookingStatus;
    };
    CompositeTypes: Record<string, never>;
  };
};
