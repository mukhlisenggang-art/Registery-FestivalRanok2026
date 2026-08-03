# Kehadiran Festival — Sistem Daftar Kehadiran (Scan IC)

Static webpage (tiada build step) — scan IC di banyak kaunter, sync live via Supabase,
dashboard live, dan export Excel.

## Struktur fail

```
index.html    <- seluruh aplikasi (HTML/CSS/JS dalam satu fail)
schema.sql    <- jalankan sekali dalam Supabase untuk sediakan database
README.md     <- fail ini
```

## Langkah 1 — Sediakan Supabase (± 5 minit)

1. Daftar/log masuk di [supabase.com](https://supabase.com) → **New project**.
2. Bagi nama projek, set password database (simpan elok-elok), pilih region paling dekat (cth. Singapore).
3. Bila projek siap dibuat, pergi ke **SQL Editor** (sidebar kiri) → **New query**.
4. Buka fail `schema.sql`, salin **semua** isi, tampal dalam SQL Editor → tekan **Run**.
   - Ini akan cipta table `attendance`, `event_settings`, security policies, dan aktifkan Realtime.
5. Pergi ke **Project Settings → API**. Salin dua nilai ini:
   - **Project URL** (cth: `https://abcdefgh.supabase.co`)
   - **anon public** key (key panjang bermula `eyJ...`)

   > Anon key ni memang direka untuk didedahkan dalam kod client-side — ia dilindungi oleh
   > Row Level Security policy yang kita set dalam `schema.sql`, bukan disembunyikan.

## Langkah 2 — Masukkan kredential ke dalam index.html

Buka `index.html` dalam VS Code, cari bahagian ini (dekat awal tag `<script>`):

```js
const SUPABASE_URL = 'https://YOUR-PROJECT-REF.supabase.co';
const SUPABASE_ANON_KEY = 'YOUR-ANON-PUBLIC-KEY';
```

Gantikan dengan **Project URL** dan **anon public key** dari Langkah 1. Simpan fail.

## Langkah 3 — Test tempatan (VS Code)

Sebab `fetch` ke Supabase perlukan http(s) (bukan buka fail terus dari `file://`), guna
salah satu:

- Extension **Live Server** dalam VS Code → klik kanan `index.html` → "Open with Live Server"
- Atau dalam terminal: `npx serve .` kemudian buka `http://localhost:3000`

Cuba scan IC, daftar, buka dashboard, download Excel — pastikan semua jalan sebelum deploy.

## Langkah 4 — Push ke GitHub

```bash
cd nama-folder-ini
git init
git add .
git commit -m "Sistem kehadiran festival"
git branch -M main
git remote add origin https://github.com/USERNAME/NAMA-REPO.git
git push -u origin main
```

## Langkah 5 — Deploy ke Vercel

1. Di [vercel.com](https://vercel.com), **Add New → Project** → import repo GitHub tadi.
2. Framework Preset: pilih **Other** (tiada build command diperlukan, ini static HTML).
3. Root Directory: biarkan default (`.`).
4. Klik **Deploy**.
5. Selepas siap, Vercel bagi URL macam `https://nama-repo.vercel.app` — ini link untuk
   dikongsi ke semua kaunter.

Setiap kali `git push` ke `main`, Vercel auto re-deploy.

## Nota penting

- **Anon key + RLS policy terbuka** dalam `schema.sql` bermakna sesiapa yang ada link
  webpage ni boleh baca/tulis data kehadiran (sesuai untuk alat dalaman staff event).
  Kalau nak lebih ketat (contoh perlu login staff), boleh tambah Supabase Auth kemudian —
  beritahu saya kalau nak sambung bahagian tu.
- **Gambar IC tidak disimpan** dalam database — ia cuma digunakan sekejap dalam browser
  untuk proses OCR (baca teks), kemudian dibuang. Kalau nak simpan gambar sebagai bukti,
  boleh tambah Supabase Storage (bucket) — ini boleh ditambah kemudian, cuma akan
  besarkan penggunaan storan (3000+ gambar).
- **OCR** guna Tesseract.js (baca teks cetak pada kad melalui kamera) — bukan baca chip
  MyKad. Ketepatan bergantung pencahayaan & kejelasan kad; staff sentiasa sahkan sebelum
  submit.
- Free tier Supabase: 500MB database, cukup selesa untuk beribu-ribu rekod teks
  (anggaran <1MB untuk 3000 rekod tanpa gambar).
- Excel export akan `range()` melalui data 1000 baris setiap kali (had PostgREST),
  jadi automatik handle 3000+ rekod tanpa masalah.
