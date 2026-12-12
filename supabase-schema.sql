-- Selah: per-user saves, notes and progress. Each user only ever sees their own rows.
create table if not exists public.selah_items (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  saved boolean not null default false,
  note text check (char_length(note) <= 4000),
  b int, c int, v int, v2 int,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);
create index if not exists selah_items_user_updated on public.selah_items (user_id, updated_at);
create table if not exists public.selah_state (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.selah_items enable row level security;
alter table public.selah_state enable row level security;
drop policy if exists "own items" on public.selah_items;
create policy "own items" on public.selah_items for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
drop policy if exists "own state" on public.selah_state;
create policy "own state" on public.selah_state for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
revoke all on public.selah_items, public.selah_state from anon;
grant select, insert, update, delete on public.selah_items, public.selah_state to authenticated;
