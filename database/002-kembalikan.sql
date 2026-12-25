-- Membatalkan 002-skor-subtes.sql. Jawaban dan nilai lama siswa tidak tersentuh.
-- Jika 002 dijalankan lagi, semua skor dihitung ulang dari jawaban.
begin;

do $batal$
declare
  v_def text := pg_get_functiondef('public.cbt_api(text,jsonb)'::regprocedure);
  v_awal int := position('  -- [002-MULAI]' in v_def);
  v_akhir_teks text := '  -- [002-SELESAI]' || chr(10);
  v_akhir int := position(v_akhir_teks in v_def);
begin
  if v_awal > 0 then
    if v_akhir <= v_awal then raise exception 'Isi cbt_api tidak sesuai perkiraan. Tidak ada yang diubah.'; end if;
    execute left(v_def, v_awal - 1) || substr(v_def, v_akhir + length(v_akhir_teks));
  end if;
end $batal$;
drop trigger if exists results_jaga_skor on public.results;
drop function if exists public.cbt_skor_ujian(text), public.cbt_kemajuan_siswa(text), public.cbt_peringkat(text),
  public.cbt_jaga_skor(), public.cbt_hitung_skor(text);
drop table if exists public.exam_scores;

commit;
select 'Skor per subtes sudah dibatalkan.' as hasil;
