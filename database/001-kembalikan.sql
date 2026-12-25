-- Membatalkan 001-batasi-pengawas.sql. Pakai hanya jika menu Monitoring bermasalah setelah 001 dijalankan.
-- PERINGATAN: sesudah ini akun pengawas ruang kembali dapat mengambil kunci soal dan kata sandi siswa.
begin;

do $batal$
declare
  v_def text := pg_get_functiondef('public.cbt_api(text,jsonb)'::regprocedure);
  v_awal int := position('  -- [001-MULAI]' in v_def);
  v_akhir_teks text := '  -- [001-SELESAI]' || chr(10);
  v_akhir int := position(v_akhir_teks in v_def);
begin
  if v_awal > 0 then
    if v_akhir <= v_awal then raise exception 'Isi cbt_api tidak sesuai perkiraan. Tidak ada yang diubah.'; end if;
    execute left(v_def, v_awal - 1) || substr(v_def, v_akhir + length(v_akhir_teks));
  end if;
end $batal$;
drop function if exists public.cbt_data_pengawas();

commit;
select 'Pembatasan pengawas sudah dibatalkan.' as hasil;
