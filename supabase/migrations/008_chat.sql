-- Chat per campaign + anggota campaign (akses baca bersama).
-- Jalankan di Supabase: SQL Editor -> New query -> Run

create table public.campaign_members (
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (campaign_id, user_id)
);
alter table public.campaign_members enable row level security;

-- security definer: dipakai di policy tabel lain tanpa rekursi RLS.
create or replace function public.is_campaign_member(p_campaign uuid)
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (select 1 from campaigns c where c.id = p_campaign and c.owner_id = auth.uid())
      or exists (select 1 from campaign_members m
                 where m.campaign_id = p_campaign and m.user_id = auth.uid());
$$;

create policy "Members see own membership"
  on public.campaign_members for select
  using (user_id = auth.uid() or public.is_campaign_member(campaign_id));

-- Anggota hanya boleh MEMBACA campaign & konten; edit tetap hanya pemilik.
create policy "Members read campaign"
  on public.campaigns for select
  using (public.is_campaign_member(id));

create policy "Members read content"
  on public.content_items for select
  using (public.is_campaign_member(campaign_id));

-- Pemilik menambah anggota lewat email akun yang sudah terdaftar.
create or replace function public.add_campaign_member(p_campaign uuid, p_email text)
returns void
language plpgsql security definer set search_path = public
as $$
declare uid uuid;
begin
  if not exists (select 1 from campaigns where id = p_campaign and owner_id = auth.uid()) then
    raise exception 'Hanya pemilik campaign yang bisa menambah anggota';
  end if;
  select id into uid from auth.users where lower(email) = lower(trim(p_email));
  if uid is null then
    raise exception 'Akun dengan email itu belum terdaftar';
  end if;
  insert into campaign_members (campaign_id, user_id) values (p_campaign, uid)
    on conflict do nothing;
end;
$$;

-- ===== PESAN =====
create table public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  sender_name text not null,
  body text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);
create index chat_messages_campaign_idx on public.chat_messages (campaign_id, created_at);

alter table public.chat_messages enable row level security;

create policy "Members read messages"
  on public.chat_messages for select
  using (public.is_campaign_member(campaign_id));

create policy "Members send messages"
  on public.chat_messages for insert
  with check (user_id = auth.uid() and public.is_campaign_member(campaign_id));

-- Realtime: pesan baru langsung muncul di semua perangkat.
alter publication supabase_realtime add table public.chat_messages;