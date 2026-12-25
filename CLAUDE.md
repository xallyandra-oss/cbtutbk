# Tryout UTBK-SNBT

Aplikasi tryout berbayar untuk siswa SMA. Penyelenggara menjual akun login, jadi yang tampil adalah nama organisasi, bukan sekolah.
Balas pemilik proyek dalam Bahasa Indonesia yang sederhana; pemilik menjalankan SQL sendiri lewat Supabase SQL Editor.

## Susunan
- `index.html`: seluruh antarmuka (admin, pengawas, siswa). Semua permintaan lewat satu fungsi database, `cbt_api(p_action, p_args)`.
- `database/pasang.sql`: pemasangan database dari nol. Perubahan setelah situs dipakai ditulis sebagai file baru bernomor
  (`001-...sql` dan `001-kembalikan.sql`): aman diulang, dalam satu transaksi, dan batal otomatis bila tidak cocok.
- Situs terbit lewat GitHub Pages dari `main`. Aplikasi ini terpisah dari EduCBT (SD/SMP): repo, proyek Supabase, dan pelanggannya berbeda.

## Aturan penting
- Repo ini publik. Jangan menaruh kata sandi, kunci `service_role`, data pelanggan, atau ekspor fungsi yang memuat rahasia.
- Publik hanya boleh memanggil `cbt_api` dan `izin_unggah_berlaku`. Fungsi dan tabel baru harus ditutup dari `anon`, dan tabel memakai RLS.
- Situs GitHub Pages satu akun berbagi localStorage. Kunci penyimpanan wajib berawalan `UTBK_CBT_`, dan nama cache di `sw.js` harus unik.
- `cbt_rahasia` menyimpan kunci pengacak kata sandi. Mengubahnya membuat semua kata sandi tidak berlaku.
- Pengawas ruang boleh melihat monitoring, tetapi ditolak oleh `cbt_require_admin`.
  `001-batasi-pengawas.sql` menambah daftar aksi yang diizinkan untuk pengawas di awal `cbt_api`. Aksi baru untuk pengawas harus didaftarkan di sana.
- Aplikasi mengacak soal dan opsi, jadi pembahasan tidak boleh menyebut huruf opsi atau nomor soal.

## Struktur UTBK-SNBT 2027
Total 160 soal, 195 menit. Durasi harus bisa diubah admin.

| Kode | Subtes | Soal | Menit |
|---|---|---|---|
| PU | Penalaran Umum | 30 | 30 |
| PPU | Pengetahuan dan Pemahaman Umum | 20 | 15 |
| PBM | Pemahaman Bacaan dan Menulis | 20 | 25 |
| PK | Pengetahuan Kuantitatif | 20 | 20 |
| LIP | Literasi Ilmu Pengetahuan (dulu Literasi Bahasa Indonesia) | 30 | 42,5 (angka 2026) |
| LBE | Literasi dalam Bahasa Inggris | 20 | 20 (angka 2026) |
| PM | Penalaran Matematika | 20 | 42,5 (angka 2026) |

Angka berasal dari ringkasan hasil pencarian media, belum dicocokkan dengan dokumen resmi SNPMB.

## Tahap
1. **Fondasi: selesai.** Pemasangan database dan identitas. Sudah dipasang di Supabase asli (versi tahap 2). `pasang.sql` jangan diubah lagi; perubahan database berikutnya memakai file bernomor.
   Pemasangan baru: `pasang.sql`, lalu semua file bernomor berurutan. `001-batasi-pengawas.sql` menunggu dijalankan pemilik di Supabase asli.
   `SUPABASE_CONFIG` di `index.html` sudah berisi Project URL dan publishable key proyek asli.
2. **Mesin ujian: selesai.** Lolos uji lokal, database sudah terpasang; alur siswa belum dicoba di Supabase asli. Lihat "Cara kerja subtes".
3. **Hasil: berikutnya.** Skor per subtes tanpa nilai minus dan tanpa KKM, peringkat, grafik kemajuan, subtes terlemah.
   Mulai dari skor berbobot kesulitan dan sebut "perkiraan skor"; IRT menunggu peserta cukup banyak.
4. **Isi.** Skill penyusun soal UTBK dan paket tryout pertama.

## Cara kerja subtes
- `exams.SectionsJSON` menyimpan susunan subtes (`SubjectID`, `SubjectName`, `BankID`, `Count`, `Minutes`). Kosong berarti ujian biasa dengan satu timer.
- Saat siswa mulai, susunan disalin ke `exam_participants`. Perubahan durasi oleh admin hanya berlaku untuk peserta yang mulai sesudahnya.
- `cbt_hitung_subtes` menentukan subtes yang berjalan dari jam server. Nomor subtes hanya bisa naik, dan waktu tetap berjalan walau siswa keluar.
- `cbt_muat_ujian` hanya mengirim soal subtes yang sedang berjalan. Layar siswa memanggil `lanjutSubtes` saat waktunya habis.
- Setelah ada peserta, naskah dan jumlah soal terkunci. Mengganti token memakai `setActiveExamToken`, jangan `saveExam`.
- `ISIAN` memakai `AnswerKeys` (daftar jawaban yang diterima, dipisah titik koma di layar, Excel, dan Word). Aturan pencocokan ada di `cbt_teks_isian` dan `cbt_angka_isian`.

## Menguji
Mesin ujian: jalankan juga `uji/uji-mesin-ujian.sql` dan, setelah `001`, `uji/uji-pengawas.sql` (semua perubahannya dibatalkan di akhir).
Pasang `uji/supabase-tiruan.sql` lalu `database/pasang.sql` di database PostgreSQL lokal yang kosong. Jalankan `index.html` dengan Playwright,
arahkan permintaan `rpc/cbt_api` ke database itu sebagai role `anon`, lalu uji alur admin sampai siswa, termasuk layar 360 px.
