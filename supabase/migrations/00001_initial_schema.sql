-- SQL Sch-- Profil pengguna, terhubung ke tabel auth.users bawaan Supabase
          create table public.profiles (
            id uuid primary key references auth.users(id) on delete cascade,
            full_name text,
            avatar_url text,
            created_at timestamptz not null default now()
          );

          -- Row Level Security: user hanya bisa akses profilnya sendiri
          alter table public.profiles enable row level security;

          create policy "Read own profile"
            on public.profiles for select
            using (auth.uid() = id);

          create policy "Insert own profile"
            on public.profiles for insert
            with check (auth.uid() = id);

          create policy "Update own profile"
            on public.profiles for update
            using (auth.uid() = id);

          -- Otomatis buat baris profil setiap ada user baru mendaftar
          create or replace function public.handle_new_user()
          returns trigger
          language plpgsql
          security definer set search_path = ''
          as $$
          begin
            insert into public.profiles (id, full_name)
            values (new.id, new.raw_user_meta_data ->> 'full_name');
            return new;
          end;
          $$;

          create trigger on_auth_user_created
            after insert on auth.users
            for each row execute function public.handle_new_user();ema Migration Placeholder
