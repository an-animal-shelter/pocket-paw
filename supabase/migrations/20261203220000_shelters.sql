-- Shelters: each one runs its own animals, care requests and volunteer
-- reports. Anyone may read the list (the app shows it before sign-in);
-- only the service role writes for now.
-- Twist "everything lowercase": names are stored lowercase too.
create table public.shelters (
  id uuid primary key default gen_random_uuid(),
  name text not null check (name = lower(name)),
  city text not null check (city = lower(city)),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.shelters enable row level security;

create policy "Shelters are readable by everyone"
  on public.shelters for select
  using (true);

insert into public.shelters (name, city)
values ('green hills shelter', 'київ');
