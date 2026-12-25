-- Uji 002-skor-subtes.sql di database lokal. Semua perubahan dibatalkan di akhir. Jangan dijalankan di Supabase asli.
\set ON_ERROR_STOP 1
begin;
update users set "PasswordHash" = cbt_hash_password('admin123') where "Username" = 'admin';
do $$
declare
  adm text; sis text[]; pgw text; b text; kode text; i int; k int; n int; r jsonb; q record; pid text[]; exm text; bagian jsonb := '[]'; cad jsonb;
  -- Tiap naskah: soal 1 Mudah, 2 Sedang, 3 Sukar. Bilangan = soal yang dijawab benar (PU, PM) per siswa.
  benar int[] := array[[1,3],[0,0],[1,3],[6,6]]; -- bit: 1=Mudah, 2=Sedang, 4=Sukar
begin
  adm := cbt_api('loginUser', '[{"username":"admin","password":"admin123"}]')->'session'->>'token';
  foreach kode in array array['PU', 'PM'] loop
    b := cbt_api('saveQuestionBank', jsonb_build_array(adm, jsonb_build_object('BankTitle', kode, 'SubjectID', 'SUB-' || kode, 'ClassLevel', '12')))->>'BankID';
    for i in 1..3 loop
      r := cbt_api('saveQuestionItem', jsonb_build_array(adm, jsonb_build_object('BankID', b, 'QuestionType', 'ISIAN', 'QuestionText', kode || ' ' || i,
        'Difficulty', (array['Mudah','Sedang','Sukar'])[i], 'AnswerKeys', jsonb_build_array('7'))));
      assert (r->>'success')::boolean, r::text;
    end loop;
    bagian := bagian || jsonb_build_object('SubjectID', 'SUB-' || kode, 'BankID', b, 'Count', 3, 'Minutes', 10);
  end loop;
  r := cbt_api('saveExam', jsonb_build_array(adm, jsonb_build_object('ExamTitle', 'TO 1', 'SubjectID', '', 'BankID', '', 'ClassIDs', '["CLS-SNBT"]'::jsonb,
    'ExamDate', '2020-01-01', 'EndDate', '2099-12-31', 'StartTime', '00:00', 'EndTime', '23:59', 'Status', 'Aktif', 'ShowScore', true, 'MaxAttempts', 3, 'Sections', bagian)));
  assert (r->>'success')::boolean, r::text;
  exm := r->>'ExamID';
  assert (select count(*) from exam_questions where "ExamID" = exm and "QuestionSnapshotJSON"::jsonb->>'Difficulty' = 'Sukar') = 2, 'tingkat kesulitan ikut tersimpan di soal ujian';

  -- Siswa 1, 2, 3 lalu siswa 1 mengulang (percobaan ke-4 di daftar ini)
  for i in 1..4 loop
    k := case when i = 4 then 1 else i end;
    if i < 4 then
      perform cbt_api('saveStudent', jsonb_build_array(adm, jsonb_build_object('NIS', 'S' || i, 'FullName', 'NAMA' || i, 'ClassID', 'CLS-SNBT', 'Username', 's' || i, 'Password', 'rahasia')));
      sis[i] := cbt_api('loginUser', jsonb_build_array(jsonb_build_object('username', 's' || i, 'password', 'rahasia')))->'session'->>'token';
    end if;
    pid[i] := cbt_api('startOrResumeExam', jsonb_build_array(sis[k], exm, ''))->>'participantId';
    for q in select "QuestionID" id, "SectionNumber" sec, "QuestionSnapshotJSON"::jsonb->>'Difficulty' d from exam_questions where "ExamID" = exm loop
      n := case q.d when 'Mudah' then 1 when 'Sedang' then 2 else 4 end;
      insert into answers ("AnswerID", "ParticipantID", "ExamID", "StudentID", "QuestionID", "StudentAnswerJSON")
      values (cbt_gen_id('ANS'), pid[i], exm, '', q.id, case when benar[i][q.sec] & n > 0 then '"7"' else '"8"' end);
    end loop;
    r := cbt_submit_exam_internal(jsonb_build_object('Role', 'GURU'), pid[i], true);
    assert (r->>'success')::boolean, r::text;
    update results set "SubmitTime" = '2026-01-0' || i || ' 10:00:00' where "ParticipantID" = pid[i];
  end loop;

  -- Hitungan: Mudah 1/6 = 167, Mudah+Sedang 3/6 = 500, Sedang+Sukar 5/6 = 833
  assert (select "Sections"->0->>'Score' = '167' and "Sections"->1->>'Score' = '500' and "Score" = 334 from exam_scores where "ParticipantID" = pid[1]), 'skor berbobot';
  assert (select "Score" = 0 from exam_scores where "ParticipantID" = pid[2]), 'semua salah = 0, tidak minus';
  assert (select "Sections"->1->>'Name' = (select "SubjectName" from subjects where "SubjectID" = 'SUB-PM') and "Sections"->1->>'Correct' = '2' and "Sections"->1->>'Count' = '3' from exam_scores where "ParticipantID" = pid[1]), 'nama subtes dan jumlah benar';

  -- Peringkat: siswa 1 dan 3 seri, siswa 2 ketiga, percobaan ulang tanpa peringkat
  r := cbt_api('getExamScores', jsonb_build_array(adm, exm));
  assert jsonb_array_length(r->'scores') = 4, r::text;
  assert (select string_agg(coalesce(x->>'Rank', '-') || '/' || (x->>'RankTotal') || '/' || (x->>'Attempt'), ' ' order by array_position(pid, x->>'ParticipantID'))
    from jsonb_array_elements(r->'scores') x) = '1/3/1 3/3/1 1/3/1 -/3/2', r::text;
  r := cbt_api('getStudentProgress', jsonb_build_array(sis[1]));
  assert jsonb_array_length(r->'scores') = 2 and r#>>'{scores,0,Rank}' = '1' and r#>>'{scores,1,Score}' = '833' and (r#>>'{scores,0,HasSections}')::boolean, r::text;
  assert r::text not like '%NAMA%' and r::text not like '%' || pid[2] || '%', 'data siswa lain tidak ikut';

  -- Hak akses
  assert not (cbt_api('getExamScores', jsonb_build_array(sis[1], exm))->>'success')::boolean, 'siswa ditolak';
  assert not (cbt_api('getStudentProgress', jsonb_build_array(adm))->>'success')::boolean, 'admin bukan siswa';
  assert not (cbt_api('getStudentProgress', '["palsu"]')->>'success')::boolean, 'sesi palsu ditolak';
  perform cbt_api('saveSupervisor', jsonb_build_array(adm, '{"FullName":"P","Username":"pgw","Password":"pgw12345"}'::jsonb));
  pgw := cbt_api('loginUser', '[{"username":"pgw","password":"pgw12345"}]')->'session'->>'token';
  assert not (cbt_api('getExamScores', jsonb_build_array(pgw, exm))->>'success')::boolean, 'pengawas ditolak';
  assert not has_table_privilege('anon', 'exam_scores', 'select') and (select relrowsecurity from pg_class where relname = 'exam_scores'), 'tabel tertutup';
  assert not exists (select 1 from unnest(array['cbt_hitung_skor(text)','cbt_jaga_skor()','cbt_peringkat(text)','cbt_kemajuan_siswa(text)','cbt_skor_ujian(text)']) f
    where has_function_privilege('anon', f, 'execute') or has_function_privilege('authenticated', f, 'execute')), 'fungsi baru tertutup';

  -- Nilai disembunyikan: siswa tidak menerima skor
  update exams set "ShowScore" = 'FALSE' where "ExamID" = exm;
  assert cbt_api('getStudentProgress', jsonb_build_array(sis[1]))->'scores' = '[]', 'skor tersembunyi';
  update exams set "ShowScore" = 'TRUE' where "ExamID" = exm;

  -- Kunci diperbaiki lalu dihitung ulang
  update exam_questions set "QuestionSnapshotJSON" = jsonb_set("QuestionSnapshotJSON"::jsonb, '{AnswerKey}', '["8"]')::text where "ExamID" = exm and "SectionNumber" = 1;
  r := cbt_api('recalcExamScores', jsonb_build_array(adm, exm));
  assert (select "Sections"->0->>'Score' = '833' from exam_scores where "ParticipantID" = pid[1]), 'hitung ulang ikut memperbarui skor';

  -- Cadangan dan pemulihan
  cad := cbt_api('exportDatabaseBackup', jsonb_build_array(adm))->'tables';
  r := cbt_api('importDatabaseRestore', jsonb_build_array(adm, jsonb_build_object('mode', 'REPLACE', 'tables', cad)));
  assert (r->>'success')::boolean, r::text;
  assert (select count(*) = 4 and min("Score") = 500 from exam_scores where "ExamID" = exm), 'skor terbentuk lagi setelah pemulihan: ' || (select string_agg("Score"::text, ',') from exam_scores);

  -- Hapus hasil
  delete from results where "ParticipantID" = pid[1];
  assert (select count(*) = 3 from exam_scores), 'skor ikut terhapus';

  -- Skor yang gagal dihitung tidak menggagalkan pengumpulan
  update exam_questions set "QuestionSnapshotJSON" = jsonb_set("QuestionSnapshotJSON"::jsonb, '{Difficulty}', '1')::text where "ExamID" = exm;
  alter table exam_scores add constraint rusak check ("Score" < 0) not valid;
  update results set "NIS" = "NIS" where "ExamID" = exm;
  raise notice 'SEMUA UJI SKOR LULUS';
end $$;
rollback;
