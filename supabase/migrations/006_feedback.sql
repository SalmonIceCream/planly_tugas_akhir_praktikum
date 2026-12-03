-- Saran & Kesan untuk mata kuliah / aplikasi.
create table public.feedback (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  rating smallint not null check (rating between 1 and 5),
  impression text not null default '',
  suggestion text not null default '',
  created_at timestamptz not null default now()
);

create index feedback_user_idx on public.feedback (user_id, created_at desc);

alter table public.feedback enable row level security;

create policy "Users read own feedback"
  on public.feedback for select
  using (user_id = auth.uid());

create policy "Users send own feedback"
  on public.feedback for insert
  with check (user_id = auth.uid());