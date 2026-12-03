-- Content Change & Approval Ledger: rantai blok SHA-256 per campaign.
-- Tabel ini append-only: tidak ada policy UPDATE / DELETE, jadi klien tidak
-- bisa mengubah blok yang sudah ditulis (perubahan lewat SQL editor akan
-- terdeteksi oleh validasi rantai di aplikasi).
create table public.blockchain_logs (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  block_index integer not null check (block_index >= 0),
  ts text not null,                       -- ISO-8601 UTC, bagian dari input hash
  user_id uuid not null default auth.uid() references auth.users(id),
  user_name text not null,
  action text not null,
  content_id uuid,                        -- tanpa FK agar riwayat tetap ada setelah konten dihapus
  content_title text not null default '',
  prev_hash text not null,
  hash text not null,
  created_at timestamptz not null default now(),
  unique (campaign_id, block_index)       -- mencegah dua blok dengan indeks sama
);

create index blockchain_logs_campaign_idx
  on public.blockchain_logs (campaign_id, block_index);

alter table public.blockchain_logs enable row level security;

create policy "Owner reads ledger"
  on public.blockchain_logs for select
  using (exists (
    select 1 from public.campaigns c
    where c.id = blockchain_logs.campaign_id and c.owner_id = auth.uid()
  ));

create policy "Owner appends ledger"
  on public.blockchain_logs for insert
  with check (
    user_id = auth.uid()
    and exists (
      select 1 from public.campaigns c
      where c.id = blockchain_logs.campaign_id and c.owner_id = auth.uid()
    )
  );