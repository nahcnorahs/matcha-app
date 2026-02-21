-- Enable PostGIS for geo queries
create extension if not exists postgis;

-- Users (extends Supabase auth.users)
create table public.users (
  id uuid references auth.users(id) on delete cascade primary key,
  username text unique not null,
  avatar_url text,
  city text,
  taste_profile text[] default '{}',
  created_at timestamptz default now()
);

-- Spots
create table public.spots (
  id uuid default gen_random_uuid() primary key,
  name text not null,
  address text,
  city text not null,
  lat double precision not null,
  lng double precision not null,
  location geography(point, 4326) generated always as (
    st_point(lng, lat)::geography
  ) stored,
  google_place_id text,
  foursquare_id text,
  submitted_by uuid references public.users(id),
  verified boolean default false,
  social_url text,
  last_refreshed_at timestamptz default now(),
  created_at timestamptz default now()
);

create index spots_location_idx on public.spots using gist(location);
create index spots_city_idx on public.spots(city);
create index spots_verified_idx on public.spots(verified);

-- Reviews
create table public.reviews (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references public.users(id) on delete cascade not null,
  spot_id uuid references public.spots(id) on delete cascade not null,
  drink_name text,
  price_rating int check (price_rating between 1 and 5),
  taste_rating int check (taste_rating between 1 and 5),
  presentation_rating int check (presentation_rating between 1 and 5),
  taste_tags text[] default '{}',
  notes text,
  photo_urls text[] default '{}',
  created_at timestamptz default now()
);

create index reviews_spot_id_idx on public.reviews(spot_id);
create index reviews_user_id_idx on public.reviews(user_id);
create index reviews_created_at_idx on public.reviews(created_at desc);

-- Saves (wishlist)
create table public.saves (
  user_id uuid references public.users(id) on delete cascade,
  spot_id uuid references public.spots(id) on delete cascade,
  created_at timestamptz default now(),
  primary key (user_id, spot_id)
);

-- Spot aggregates (maintained by triggers)
create table public.spot_aggregates (
  spot_id uuid references public.spots(id) on delete cascade primary key,
  avg_price double precision default 0,
  avg_taste double precision default 0,
  avg_presentation double precision default 0,
  review_count int default 0,
  trending_score double precision default 0,
  updated_at timestamptz default now()
);

-- Trigger to keep spot_aggregates in sync
create or replace function update_spot_aggregates()
returns trigger as $$
begin
  insert into public.spot_aggregates (spot_id, avg_price, avg_taste, avg_presentation, review_count)
  select
    spot_id,
    avg(price_rating),
    avg(taste_rating),
    avg(presentation_rating),
    count(*)
  from public.reviews
  where spot_id = coalesce(new.spot_id, old.spot_id)
  group by spot_id
  on conflict (spot_id) do update set
    avg_price = excluded.avg_price,
    avg_taste = excluded.avg_taste,
    avg_presentation = excluded.avg_presentation,
    review_count = excluded.review_count,
    updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger reviews_aggregate_trigger
after insert or update or delete on public.reviews
for each row execute function update_spot_aggregates();
