-- ============================================================
-- Kehadiran Festival — Supabase schema
-- Jalankan seluruh fail ini dalam Supabase Dashboard > SQL Editor > New query > Run
-- ============================================================

-- Table: rekod kehadiran (satu baris = satu peserta, IC sebagai primary key
-- supaya scan IC yang sama akan overwrite, bukan duplicate)
create table if not exists attendance (
  ic text primary key,
  name text not null,
  address text,
  counter text,
  created_at timestamptz not null default now()
);

-- Indeks untuk dashboard, senarai pendaftaran terkini dan laporan 10 kaunter.
create index if not exists attendance_created_at_idx on attendance (created_at desc);
create index if not exists attendance_counter_idx on attendance (counter);

-- Table: tetapan event (nama event, sasaran peserta) — satu baris sahaja
create table if not exists event_settings (
  id integer primary key default 1,
  event_name text,
  target integer,
  constraint single_row check (id = 1)
);
insert into event_settings (id, event_name, target)
values (1, 'Festival Ranok', 4000)
on conflict (id) do nothing;

-- Row Level Security — wajib di Supabase sebelum anon key boleh baca/tulis
alter table attendance enable row level security;
alter table event_settings enable row level security;

-- Dasar terbuka (sesuai untuk alat dalaman/event, semua yang ada pautan webpage
-- boleh baca & tulis). Kalau nak lebih ketat kemudian, boleh tambah auth staff.
create policy "allow select attendance" on attendance for select using (true);
create policy "allow insert attendance" on attendance for insert with check (true);
create policy "allow update attendance" on attendance for update using (true);
create policy "allow delete attendance" on attendance for delete using (true);

create policy "allow select event_settings" on event_settings for select using (true);
create policy "allow update event_settings" on event_settings for update using (true);

-- Aktifkan Realtime supaya dashboard live update automatik bila kaunter lain daftar
alter publication supabase_realtime add table attendance;
