-- Progres Brick Breaker per akun (statistik + sesi yang sedang berjalan).
-- Jalankan di Supabase: SQL Editor -> New query -> Run
create table if not exists public.game_progress (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  played integer not null default 0 check (played >= 0),
  bricks integer not null default 0 check (bricks >= 0),
  score bigint not null default 0 check (score >= 0),
  best integer not null default 0 check (best >= 0),
  session jsonb,                              -- null = tidak ada sesi tersimpan
  updated_at timestamptz not null default now()
);

alter table public.game_progress enable row level security;

create policy "Users read own game progress"
  on public.game_progress for select
  using (user_id = auth.uid());

create policy "Users insert own game progress"
  on public.game_progress for insert
  with check (user_id = auth.uid());

create policy "Users update own game progress"
  on public.game_progress for update
  using (user_id = auth.uid())
  with check (user_id = auth.uid());
