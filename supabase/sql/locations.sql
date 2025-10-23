-- User locations history table
create table if not exists public.locations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamp with time zone not null default now(),
  lat double precision not null,
  lng double precision not null,
  accuracy double precision,
  source text default 'gps',
  label text
);

alter table public.locations enable row level security;

-- Policies
create policy "Users can insert own locations" on public.locations
  for insert with check (auth.uid() = user_id);

create policy "Users can read own locations" on public.locations
  for select using (auth.uid() = user_id);

-- Helpful index
create index if not exists locations_user_time_idx on public.locations(user_id, created_at desc);
