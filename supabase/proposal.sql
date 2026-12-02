-- =====================================================================
-- Menu Proposal (penawaran ke instansi) — tambahan 2026-12-03
-- Jalankan sekali di Supabase: SQL Editor -> New query -> tempel -> Run
-- Butuh schema.sql (fungsi is_admin, tabel pelanggan & dokumen) sudah ada.
-- =====================================================================

create table if not exists public.proposal (
  id             uuid primary key default gen_random_uuid(),
  nomor          text,                       -- 001/MSC/PNW/XII/2026; boleh kosong selama draf
  tanggal        date,
  instansi       text not null,              -- mis. BPBD
  kabupaten      text,                       -- mis. Kabupaten Bengkulu Utara
  aplikasi       text,                       -- nama aplikasi yang ditawarkan
  perihal        text,
  nilai          bigint not null default 0,  -- biaya pembangunan (sekali bayar)
  nilai_tahunan  bigint not null default 0,  -- biaya operasional tahun ke-1
  durasi_bulan   integer,
  status         text not null default 'draf'
                 check (status in ('draf','dikirim','presentasi','negosiasi','diterima','ditolak')),
  tindak_lanjut  date,                       -- kapan perlu dihubungi lagi
  pelanggan_id   uuid references public.pelanggan(id) on delete set null,
  dokumen_id     uuid references public.dokumen(id) on delete set null,  -- PDF di menu Dokumen
  catatan        text,
  dibuat         timestamptz not null default now()
);

create unique index if not exists proposal_nomor_unik on public.proposal (nomor) where nomor is not null and nomor <> '';
create index if not exists proposal_pelanggan on public.proposal (pelanggan_id);
create index if not exists proposal_dokumen on public.proposal (dokumen_id);

alter table public.proposal enable row level security;
drop policy if exists admin_all on public.proposal;
create policy admin_all on public.proposal for all to authenticated using (public.is_admin()) with check (public.is_admin());

revoke all on public.proposal from anon;
grant select, insert, update, delete on public.proposal to authenticated;
