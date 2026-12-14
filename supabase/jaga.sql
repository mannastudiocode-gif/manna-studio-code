-- =====================================================================
-- Detak jantung untuk penjaga Supabase — tambahan 2026-12-15
-- Jalankan sekali di Supabase: SQL Editor -> New query -> tempel -> Run
--
-- Kenapa: project gratis dijeda jika dianggap tidak dipakai. Sapaan lama
-- (SELECT ke tabel pelanggan) selalu ditolak "permission denied", dan
-- ternyata tidak dihitung sebagai pemakaian: project tetap dijeda 3 hari
-- setelah sapaan yang "berhasil". Sekarang workflow memanggil fungsi ini,
-- yang benar-benar MENULIS satu baris (waktu sapaan terakhir).
--
-- Aman: hanya satu baris di tabel tersendiri, tidak menyentuh data lain;
-- tabel tidak bisa dibaca/ditulis langsung oleh anon, hanya lewat fungsi.
-- =====================================================================

create table if not exists public.detak (
  id      smallint primary key default 1 check (id = 1),
  waktu   timestamptz not null default now(),
  jumlah  bigint not null default 0
);

alter table public.detak enable row level security;
revoke all on public.detak from anon, authenticated;
grant select on public.detak to authenticated;   -- boleh dilihat admin bila perlu
drop policy if exists admin_baca on public.detak;
create policy admin_baca on public.detak for select to authenticated using (public.is_admin());

create or replace function public.detak()
returns timestamptz
language sql volatile security definer set search_path = public as $$
  insert into public.detak (id, waktu, jumlah) values (1, now(), 1)
  on conflict (id) do update set waktu = now(), jumlah = public.detak.jumlah + 1
  returning waktu;
$$;

revoke execute on function public.detak() from public;
grant execute on function public.detak() to anon, authenticated;
