-- Enable RLS on all tables
alter table public.users enable row level security;
alter table public.spots enable row level security;
alter table public.reviews enable row level security;
alter table public.saves enable row level security;
alter table public.spot_aggregates enable row level security;

-- Users: anyone can read, only own row to update
create policy "Users are publicly readable" on public.users for select using (true);
create policy "Users can update own profile" on public.users for update using (auth.uid() = id);
create policy "Users can insert own profile" on public.users for insert with check (auth.uid() = id);

-- Spots: anyone can read, authenticated can insert
create policy "Spots are publicly readable" on public.spots for select using (true);
create policy "Authenticated users can submit spots" on public.spots for insert with check (auth.uid() is not null);

-- Reviews: anyone can read, authenticated can insert own
create policy "Reviews are publicly readable" on public.reviews for select using (true);
create policy "Users can insert own reviews" on public.reviews for insert with check (auth.uid() = user_id);
create policy "Users can update own reviews" on public.reviews for update using (auth.uid() = user_id);

-- Saves: users can manage own saves
create policy "Users can read own saves" on public.saves for select using (auth.uid() = user_id);
create policy "Users can insert own saves" on public.saves for insert with check (auth.uid() = user_id);
create policy "Users can delete own saves" on public.saves for delete using (auth.uid() = user_id);

-- Spot aggregates: publicly readable
create policy "Spot aggregates are publicly readable" on public.spot_aggregates for select using (true);
