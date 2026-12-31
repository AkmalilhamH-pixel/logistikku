-- Tabel utama peminjaman barang organisasi/kampus
create table if not exists public.peminjaman (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  nama_barang text not null,
  nama_peminjam text not null,
  nim_kontak text not null,
  tanggal_pinjam date not null,
  tanggal_kembali date not null,
  status text not null default 'Dipinjam'
    check (status in ('Tersedia', 'Dipinjam', 'Jatuh Tempo', 'Kembali')),
  catatan text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint tanggal_kembali_valid check (tanggal_kembali >= tanggal_pinjam)
);

create index if not exists idx_peminjaman_user_id on public.peminjaman(user_id);
create index if not exists idx_peminjaman_status on public.peminjaman(status);
create index if not exists idx_peminjaman_tanggal_kembali on public.peminjaman(tanggal_kembali);

-- Aktifkan Row Level Security (RLS)
alter table public.peminjaman enable row level security;

-- Kebijakan akses: pengguna hanya bisa melihat & mengelola datanya sendiri
create policy "peminjaman_select_own"
  on public.peminjaman for select
  using (auth.uid() = user_id);

create policy "peminjaman_insert_own"
  on public.peminjaman for insert
  with check (auth.uid() = user_id);

create policy "peminjaman_update_own"
  on public.peminjaman for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "peminjaman_delete_own"
  on public.peminjaman for delete
  using (auth.uid() = user_id);
