-- Migrasi awal tabel public.kos dan kebijakan Row Level Security (RLS)

create table if not exists public.kos (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  address text not null,
  price integer not null check (price >= 0),
  facilities text not null default '',
  whatsapp text not null,
  available_rooms integer not null default 1 check (available_rooms >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Aktifkan Row Level Security pada tabel public.kos
alter table public.kos enable row level security;

-- Hak akses tingkat tabel untuk role anon dan authenticated
grant usage on schema public to anon, authenticated;
grant select on table public.kos to anon, authenticated;
grant insert, update, delete on table public.kos to authenticated;

-- Policy SELECT: siapa saja (pengunjung/mahasiswa & pemilik) dapat membaca daftar kos
create policy "Semua orang dapat melihat daftar kos"
  on public.kos
  for select
  to anon, authenticated
  using (true);

-- Policy INSERT: hanya user terautentikasi yang dapat menambah kos atas owner_id miliknya
create policy "Pemilik dapat menambah kos miliknya"
  on public.kos
  for insert
  to authenticated
  with check (auth.uid() = owner_id);

-- Policy UPDATE: hanya pemilik asli (auth.uid() = owner_id) yang dapat mengubah datanya
create policy "Pemilik hanya dapat mengubah kos miliknya"
  on public.kos
  for update
  to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

-- Policy DELETE: hanya pemilik asli (auth.uid() = owner_id) yang dapat menghapus datanya
create policy "Pemilik hanya dapat menghapus kos miliknya"
  on public.kos
  for delete
  to authenticated
  using (auth.uid() = owner_id);
