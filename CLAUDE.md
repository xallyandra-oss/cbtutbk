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
- `getPublicSettings` bisa dibaca siapa saja tanpa login, termasuk isi `SCHOOL_CITY`. Jangan menaruh kode token atau rahasia di sana.
  Kode token hanya ada di `exams.Token`. Pengaturan publik cukup menyimpan status (`tok`) dan waktu gantinya (`tokAt`).
- Tema Aurora (`body.theme-aurora`) menumpang `body.dark-mode` dan semua gayanya ada di satu blok CSS. Tema lama jangan ikut berubah.
  Warna latar terang yang ditulis langsung di elemen harus tercakup di blok itu. Saat mencetak, kelas gelap dilepas lewat `beforeprint`.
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

Jumlah soal per subtes, total 195 menit, dan nama LIP sudah dicocokkan dengan dokumen resmi "Informasi SNPMB 2027" (files.snpmb.id, slide 23) pada Desember 2026.
Penalaran Umum terdiri atas induktif, deduktif, dan kuantitatif, masing-masing 10 soal. Siaran pers resmi menyebut subtes lain tidak berubah.
Menit per subtes TIDAK tercantum di dokumen itu. Angkanya masih dari media dan perlu dicek lagi menjelang UTBK (20 sampai 29 April 2027).

## Tahap
1. **Fondasi: selesai.** Pemasangan database dan identitas. Sudah dipasang di Supabase asli (versi tahap 2). `pasang.sql` jangan diubah lagi; perubahan database berikutnya memakai file bernomor.
   Pemasangan baru: `pasang.sql`, lalu semua file bernomor berurutan. `001-batasi-pengawas.sql` sudah dijalankan di Supabase asli.
   `SUPABASE_CONFIG` di `index.html` sudah berisi Project URL dan publishable key proyek asli.
2. **Mesin ujian: selesai.** Lolos uji lokal, dan alur siswa sampai skor sudah dicoba pemilik di situs asli. Lihat "Cara kerja subtes".
3. **Hasil: selesai.** `002-skor-subtes.sql` sudah dijalankan di Supabase asli. Alur siswa sampai skor berhasil di sana. Lihat "Cara kerja skor".
4. **Isi: Tryout 1 selesai.** 160 soal di 7 subtes, dibuat dengan skill penyusun-soal-utbk dan dikirim langsung ke pemilik. Belum ditelaah guru.
   Soal adalah barang dagangan: jangan pernah menaruh soal, kunci, atau kisi-kisi di repo publik ini.

## Cara kerja subtes
- `exams.SectionsJSON` menyimpan susunan subtes (`SubjectID`, `SubjectName`, `BankID`, `Count`, `Minutes`). Kosong berarti ujian biasa dengan satu timer.
- Saat siswa mulai, susunan disalin ke `exam_participants`. Perubahan durasi oleh admin hanya berlaku untuk peserta yang mulai sesudahnya.
- `cbt_hitung_subtes` menentukan subtes yang berjalan dari jam server. Nomor subtes hanya bisa naik, dan waktu tetap berjalan walau siswa keluar.
- `cbt_muat_ujian` hanya mengirim soal subtes yang sedang berjalan. Layar siswa memanggil `lanjutSubtes` saat waktunya habis.
- Setelah ada peserta, naskah dan jumlah soal terkunci. Mengganti token memakai `setActiveExamToken`, jangan `saveExam`.
- `cbt_urutan_soal` (`003-urutan-soal.sql`, sudah dijalankan di Supabase asli) menyusun nomor soal saat siswa mulai: soal dengan `StimulusText` dan
  `StimulusImageURL` yang sama selalu berdampingan, acak ataupun tidak. Soal impor Word menaruh bacaan di teks soal, jadi tidak ikut dikelompokkan.
- `ISIAN` memakai `AnswerKeys` (daftar jawaban yang diterima, dipisah titik koma di layar, Excel, dan Word). Aturan pencocokan ada di `cbt_teks_isian` dan `cbt_angka_isian`.

## Cara kerja skor
- Skor subtes 0 sampai 1000 = 1000 x jumlah(bobot x nilai) / jumlah(bobot). Bobot = bobot soal x tingkat (Mudah 1, Sedang 2, Sukar 3), nilai 0 sampai 1.
  Skor total = rata-rata skor subtes. Sebut selalu "perkiraan skor". IRT menunggu peserta cukup banyak.
- `exam_scores` diisi trigger pada `results`, jadi ikut saat dikumpulkan, dihitung ulang, dipulihkan, atau dihapus. Tabel ini tidak masuk cadangan karena bisa dihitung ulang.
- Mengubah tingkat kesulitan di bank soal baru berlaku setelah ujian disimpan ulang lalu "Hitung Ulang Nilai".
- Peringkat, rata-rata, dan grafik memakai percobaan pertama tiap siswa. Siswa hanya menerima datanya sendiri (`getStudentProgress`), dan hanya bila `ShowScore` aktif.
- KKM dan ketuntasan masih dihitung di database lama, tetapi tidak ditampilkan. Jangan dimunculkan lagi.

## Menguji
Mesin ujian: jalankan juga `uji/uji-mesin-ujian.sql` dan, setelah `001` sampai `003`, `uji/uji-pengawas.sql`, `uji/uji-skor.sql`, serta `uji/uji-urutan-soal.sql` (semua perubahannya dibatalkan di akhir).
Pasang `uji/supabase-tiruan.sql` lalu `database/pasang.sql` di database PostgreSQL lokal yang kosong. Jalankan `index.html` dengan Playwright,
arahkan permintaan `rpc/cbt_api` ke database itu sebagai role `anon`, lalu uji alur admin sampai siswa, termasuk layar 360 px.
