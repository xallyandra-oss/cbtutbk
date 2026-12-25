# Tryout UTBK-SNBT

Aplikasi tryout UTBK-SNBT: satu file `index.html`, database Supabase, situs di GitHub Pages.

## Pemasangan
1. Buat proyek Supabase baru yang kosong.
2. Buka SQL Editor, tempel seluruh isi `database/pasang.sql`, lalu Run. Setelah itu jalankan file bernomor secara berurutan (`001-...`, `002-...`), kecuali yang bernama `kembalikan`.
3. Simpan kata sandi admin dan kode pemulihan yang tampil. Keduanya hanya muncul sekali.
4. Isi Project URL dan publishable key di `SUPABASE_CONFIG` pada `index.html`.

Jangan pernah menaruh kata sandi database atau kunci `service_role` di repo ini.
