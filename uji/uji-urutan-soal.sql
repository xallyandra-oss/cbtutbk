-- Uji 003-urutan-soal.sql di database lokal. Semua perubahan dibatalkan di akhir. Jangan dijalankan di Supabase asli.
\set ON_ERROR_STOP 1
begin;
update users set "PasswordHash" = cbt_hash_password('admin123') where "Username" = 'admin';
do $$
declare
  adm text; sis text; b text; kode text; i int; j int; r jsonb; bagian jsonb := '[]'; ex text[]; urut text[]; beda text[]; acak boolean;
  -- Bacaan sengaja diselang-seling: T1 T2 - T1 T2 - T1 T2 -
  bacaan text[] := array['T1','T2','','T1',' T2 ','','T1','T2',''];
begin
  adm := cbt_api('loginUser', '[{"username":"admin","password":"admin123"}]')->'session'->>'token';
  foreach kode in array array['PU', 'PM'] loop
    b := cbt_api('saveQuestionBank', jsonb_build_array(adm, jsonb_build_object('BankTitle', kode, 'SubjectID', 'SUB-' || kode, 'ClassLevel', '12')))->>'BankID';
    for i in 1..9 loop
      r := cbt_api('saveQuestionItem', jsonb_build_array(adm, jsonb_build_object('BankID', b, 'QuestionType', 'ISIAN', 'QuestionText', kode || i,
        'StimulusText', bacaan[i], 'AnswerKeys', jsonb_build_array('7'))));
      assert (r->>'success')::boolean, r::text;
    end loop;
    bagian := bagian || jsonb_build_object('SubjectID', 'SUB-' || kode, 'BankID', b, 'Count', 9, 'Minutes', 10);
  end loop;
  assert (select count(distinct "CreatedAt") from questions where "QuestionText" ~ '^P[UM]\d$') = 18, 'waktu simpan tiap soal berbeda';

  foreach acak in array array[false, true] loop
    r := cbt_api('saveExam', jsonb_build_array(adm, jsonb_build_object('ExamTitle', 'TO', 'SubjectID', '', 'BankID', '', 'ClassIDs', '["CLS-SNBT"]'::jsonb,
      'ExamDate', '2020-01-01', 'EndDate', '2099-12-31', 'StartTime', '00:00', 'EndTime', '23:59', 'Status', 'Aktif', 'RandomizeQuestions', acak, 'MaxAttempts', 3, 'Sections', bagian)));
    assert (r->>'success')::boolean, r::text;
    ex := ex || (r->>'ExamID');
  end loop;

  -- Tidak acak: bacaan muncul menurut soal pertamanya, isi bacaan tetap berurutan
  select array_agg("QuestionText" order by n) into urut from jsonb_array_elements_text(cbt_urutan_soal(ex[1], false)) with ordinality t(id, n) join questions on "QuestionID" = id;
  assert urut = array['PU1','PU4','PU7','PU2','PU5','PU8','PU3','PU6','PU9','PM1','PM4','PM7','PM2','PM5','PM8','PM3','PM6','PM9'], urut::text;

  -- Acak: lengkap, subtes tidak tercampur, tiap bacaan berdampingan, dan urutannya benar-benar berubah
  for j in 1..200 loop
    select array_agg("QuestionText" order by n) into urut from jsonb_array_elements_text(cbt_urutan_soal(ex[2], true)) with ordinality t(id, n) join questions on "QuestionID" = id;
    assert (select count(distinct u) from unnest(urut) u) = 18, 'soal lengkap';
    assert (select max(n) from unnest(urut) with ordinality t(u, n) where u like 'PU%') = 9, 'subtes tercampur';
    assert not exists (select 1 from (select left(u, 2) s, btrim(bacaan[right(u, 1)::int]) t, max(n) - min(n) jarak from unnest(urut) with ordinality x(u, n)
      where bacaan[right(u, 1)::int] <> '' group by 1, 2) k where jarak <> 2), 'bacaan terpencar: ' || urut::text;
    beda := beda || urut::text;
  end loop;
  assert (select count(distinct x) from unnest(beda) x) > 150, 'urutan harus berubah-ubah';

  -- Lewat alur siswa yang sebenarnya
  perform cbt_api('saveStudent', jsonb_build_array(adm, jsonb_build_object('NIS', 'S1', 'FullName', 'NAMA', 'ClassID', 'CLS-SNBT', 'Username', 's1', 'Password', 'rahasia')));
  sis := cbt_api('loginUser', '[{"username":"s1","password":"rahasia"}]')->'session'->>'token';
  r := cbt_api('startOrResumeExam', jsonb_build_array(sis, ex[1], ''));
  assert (select array_agg(el->>'QuestionText' order by n) from jsonb_array_elements(r->'questions') with ordinality t(el, n))
    = array['PU1','PU4','PU7','PU2','PU5','PU8','PU3','PU6','PU9'], r::text;
  assert cbt_urutan_soal('TIDAK-ADA', true) = '[]', 'ujian kosong';
  assert not has_function_privilege('anon', 'cbt_urutan_soal(text,boolean)', 'execute'), 'anon harus ditolak';
  raise notice 'LULUS urutan soal';
end $$;
rollback;
