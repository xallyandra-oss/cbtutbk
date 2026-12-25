-- Uji mesin ujian di PostgreSQL lokal. JANGAN dijalankan di Supabase: membuat data contoh dan menggeser waktu peserta.
-- Jalankan setelah supabase-tiruan.sql dan pasang.sql: psql -v ON_ERROR_STOP=1 -f uji/uji-mesin-ujian.sql
-- Semua perubahan dibatalkan di akhir. Berhenti dengan error bila ada yang tidak sesuai.
\set QUIET on
begin;
update public.users set "PasswordHash" = public.cbt_hash_password('ujiadmin') where "Username" = 'admin';

create function pg_temp.api(p_action text, variadic p_args jsonb[]) returns jsonb language plpgsql as $$
declare r jsonb;
begin
  set local role anon;
  r := public.cbt_api(p_action, to_jsonb(p_args));
  reset role;
  return r;
end $$;
create function pg_temp.cek(p_ok boolean, p_ket text) returns void language plpgsql as $$
begin
  if p_ok is not true then raise exception 'GAGAL: %', p_ket; end if;
  raise notice 'ok  %', p_ket;
end $$;
-- Memajukan jam peserta: semua batas waktunya dimundurkan
create function pg_temp.maju(p_pid text, p_lama interval) returns void language sql as $$
  update public.exam_participants set "SectionDeadline" = "SectionDeadline" - p_lama, "ServerDeadline" = "ServerDeadline" - p_lama where "ParticipantID" = p_pid;
$$;
create function pg_temp.sisa(p_pid text) returns int language sql as $$
  select round(extract(epoch from "SectionDeadline" - now()))::int from public.exam_participants where "ParticipantID" = p_pid;
$$;

do $$
declare
  adm jsonb; sis jsonb; sis2 jsonb; r jsonb; p jsonb; pid text; exm text; q jsonb; q1 text; bagian jsonb := '[]'; b text; kode text; i int; n int; t0 int; cadangan jsonb;
begin
  -- ===== Penilaian isian singkat =====
  for r in select * from jsonb_array_elements('[
    [["0,5"], "0.5", true], [["0.5"], "0,50", true], [["1250"], "1.250", true], [["1250"], "1,250", true], [["1.250.000"], "1250000", true],
    [["-3"], "\u22123", true], [["-3"], "- 3", true], [["-3"], "3", false], [["12"], "012", true], [["12"], "1 2", false], [["12"], "21", false],
    [["5 cm"], "5cm", true], [["1/2", "0,5"], "1 / 2", true], [["1/2"], "0,5", false], [["Fotosintesis"], "  fotosintesis. ", true],
    [["ibu  kota"], "Ibu Kota", true], [["ibu kota"], "ibukota", false], [["7"], 7, true], [["3,14"], "3.141", false], [["1.250,5"], "1250.5", true]
  ]') loop
    perform pg_temp.cek((public.cbt_grade_question(jsonb_build_object('QuestionType', 'ISIAN', 'Weight', 2, 'AnswerKey', r->0), r->1)->>'full')::boolean = (r->>2)::boolean, 'isian ' || r::text);
  end loop;
  perform pg_temp.cek((public.cbt_grade_question('{"QuestionType":"ISIAN","AnswerKey":["5"]}', '"  "')->>'empty')::boolean, 'isian berisi spasi dianggap kosong');
  perform pg_temp.cek((public.cbt_grade_question('{"QuestionType":"ISIAN","AnswerKey":["5"]}', to_jsonb(repeat('9', 100000)))->>'full')::boolean = false, 'jawaban sangat panjang tidak merusak');

  -- ===== Data contoh =====
  adm := pg_temp.api('loginUser', '{"username":"admin","password":"ujiadmin"}')->'session'->'token';
  for i in 1..2 loop
    r := pg_temp.api('saveStudent', adm, jsonb_build_object('NIS', 'UJI' || i, 'FullName', 'Siswa Uji ' || i, 'ClassID', 'CLS-SNBT', 'Username', 'uji' || i, 'Password', 'rahasia'));
    perform pg_temp.cek((r->>'success')::boolean, 'simpan siswa ' || i);
  end loop;
  foreach kode in array array['PU', 'PPU', 'PM'] loop
    b := pg_temp.api('saveQuestionBank', adm, jsonb_build_object('BankTitle', 'Naskah ' || kode, 'SubjectID', 'SUB-' || kode, 'ClassLevel', '12'))->>'BankID';
    for i in 1..4 loop
      r := pg_temp.api('saveQuestionItem', adm, jsonb_build_object('BankID', b, 'QuestionType', 'ISIAN', 'QuestionText', kode || ' ' || i, 'AnswerKeys', jsonb_build_array(i::text, ' ', i::text)));
      perform pg_temp.cek((r->>'success')::boolean, 'simpan soal isian ' || kode || i);
    end loop;
    bagian := bagian || jsonb_build_object('SubjectID', 'SUB-' || kode, 'BankID', b, 'Count', 3, 'Minutes', case kode when 'PPU' then 2.5 else 10 end);
  end loop;
  r := pg_temp.api('getQuestionsByFilter', adm, jsonb_build_object('BankID', b));
  perform pg_temp.cek(r#>'{questions,0,AnswerKey}' = '["1"]', 'kunci isian tersimpan bersih');
  perform pg_temp.cek(not (pg_temp.api('saveQuestionItem', adm, jsonb_build_object('BankID', b, 'QuestionType', 'ISIAN', 'QuestionText', 'x', 'AnswerKeys', '[" "]'::jsonb))->>'success')::boolean, 'isian tanpa kunci ditolak');

  -- ===== Simpan ujian bersubtes =====
  p := jsonb_build_object('ExamTitle', 'Uji', 'SubjectID', '', 'BankID', '', 'ClassIDs', '["CLS-SNBT"]'::jsonb, 'ExamDate', '2020-01-01', 'EndDate', '2099-12-31',
    'StartTime', '00:00', 'EndTime', '23:59', 'Status', 'Aktif', 'RandomizeQuestions', true, 'RandomizeOptions', true, 'ShowScore', true, 'ShowDiscussion', true, 'MaxAttempts', 5, 'Sections', bagian);
  r := pg_temp.api('saveExam', adm, jsonb_set(p, '{Sections,0,Count}', '9'));
  perform pg_temp.cek(r->>'message' like '%baru berisi 4 soal%', 'naskah kurang soal ditolak');
  r := pg_temp.api('saveExam', adm, jsonb_set(p, '{Sections,1,BankID}', bagian#>'{0,BankID}'));
  perform pg_temp.cek(r->>'message' like '%sudah dipakai subtes lain%', 'naskah ganda ditolak');
  r := pg_temp.api('saveExam', adm, jsonb_set(p, '{Sections,1,Minutes}', '0'));
  perform pg_temp.cek(r->>'message' like 'Durasi%', 'durasi nol ditolak');
  r := pg_temp.api('saveExam', adm, p);
  perform pg_temp.cek((r->>'success')::boolean, 'ujian bersubtes tersimpan: ' || r::text);
  exm := r->>'ExamID';
  perform pg_temp.cek((select "QuestionCount" = 9 and "DurationMinutes" = 23 from public.exams where "ExamID" = exm), 'jumlah soal dan durasi total');

  -- ===== Alur siswa =====
  sis := pg_temp.api('loginUser', '{"username":"uji1","password":"rahasia"}')->'session'->'token';
  sis2 := pg_temp.api('loginUser', '{"username":"uji2","password":"rahasia"}')->'session'->'token';
  r := pg_temp.api('startOrResumeExam', sis, to_jsonb(exm), '""');
  pid := r->>'participantId';
  perform pg_temp.cek(r->>'sectionNumber' = '1' and r->>'remainingSeconds' = '600' and jsonb_array_length(r->'questions') = 3 and jsonb_array_length(r->'sections') = 3, 'mulai di subtes 1 dengan 10 menit');
  perform pg_temp.cek((select bool_and(x->>'QuestionText' like 'PU %') from jsonb_array_elements(r->'questions') x), 'hanya soal subtes 1 yang dikirim');
  perform pg_temp.cek(r::text not like '%AnswerKey%' and r::text not like '%BankID%', 'kunci tidak ikut terkirim');
  q1 := r#>>'{questions,0,QuestionID}';
  r := pg_temp.api('saveStudentAnswer', sis, jsonb_build_object('participantId', pid, 'questionId', q1, 'answer', split_part(r#>>'{questions,0,QuestionText}', ' ', 2)));
  perform pg_temp.cek((r->>'success')::boolean and r->>'remainingSeconds' = '600', 'jawaban subtes 1 tersimpan');
  r := pg_temp.api('saveStudentAnswer', sis, jsonb_build_object('participantId', pid, 'answer', '1', 'questionId',
    (select "QuestionID" from public.exam_questions where "ExamID" = exm and "SectionNumber" = 2 limit 1)));
  perform pg_temp.cek(r->>'code' = 'SECTION_CLOSED', 'soal subtes berikutnya belum bisa dijawab');
  r := pg_temp.api('lanjutSubtes', sis, to_jsonb(pid));
  perform pg_temp.cek(r->>'sectionNumber' = '1', 'tidak bisa maju sebelum waktu habis');
  r := pg_temp.api('submitStudentExam', sis, to_jsonb(pid), 'false');
  perform pg_temp.cek(not (r->>'success')::boolean, 'tidak bisa mengumpulkan sebelum subtes terakhir');
  perform pg_temp.cek(not (pg_temp.api('lanjutSubtes', sis2, to_jsonb(pid))->>'success')::boolean, 'siswa lain tidak bisa membuka lembar ini');
  perform pg_temp.cek(not (pg_temp.api('submitStudentExam', sis2, to_jsonb(pid), 'true')->>'success')::boolean, 'siswa lain tidak bisa mengumpulkan lembar ini');

  -- Admin mengubah ujian saat berjalan
  r := pg_temp.api('saveExam', adm, jsonb_set(p, '{Sections,0,Count}', '2') || jsonb_build_object('ExamID', exm));
  perform pg_temp.cek(r->>'message' like '%sudah dikerjakan%', 'susunan soal terkunci setelah ada peserta');
  select md5(string_agg("ExamQuestionID", ',' order by "OrderNumber")) into kode from public.exam_questions where "ExamID" = exm;
  r := pg_temp.api('saveExam', adm, jsonb_set(p, '{Sections,1,Minutes}', '7') || jsonb_build_object('ExamID', exm));
  perform pg_temp.cek((r->>'success')::boolean and kode = (select md5(string_agg("ExamQuestionID", ',' order by "OrderNumber")) from public.exam_questions where "ExamID" = exm), 'durasi bisa diubah, soal tetap');
  r := pg_temp.api('setActiveExamToken', adm, '"abc123"');
  perform pg_temp.cek((select "Token" = 'ABC123' and "SectionsJSON" <> '' from public.exams where "ExamID" = exm), 'ganti token tidak menyentuh soal');
  perform pg_temp.cek(not (pg_temp.api('setActiveExamToken', sis, '"X"')->>'success')::boolean, 'siswa tidak bisa mengganti token');

  -- Waktu subtes 1 habis
  perform pg_temp.maju(pid, interval '605 seconds');
  r := pg_temp.api('saveStudentAnswer', sis, jsonb_build_object('participantId', pid, 'questionId', q1, 'answer', '99', 'isDoubt', true));
  perform pg_temp.cek((r->>'success')::boolean, 'jawaban terakhir masih diterima dalam 10 detik');
  update public.answers set "StudentAnswerJSON" = (select to_jsonb(split_part("QuestionSnapshotJSON"::jsonb->>'QuestionText', ' ', 2))::text from public.exam_questions where "ExamID" = exm and "QuestionID" = q1) where "ParticipantID" = pid;
  r := pg_temp.api('lanjutSubtes', sis, to_jsonb(pid));
  perform pg_temp.cek(r->>'sectionNumber' = '2' and r->>'remainingSeconds' = '145', 'pindah otomatis ke subtes 2, durasi salinan peserta tetap 2,5 menit');
  perform pg_temp.cek((select bool_and(x->>'QuestionText' like 'PPU %') from jsonb_array_elements(r->'questions') x) and r->'savedAnswers' = '{}', 'hanya soal subtes 2 yang dikirim');
  r := pg_temp.api('saveStudentAnswer', sis, jsonb_build_object('participantId', pid, 'questionId', q1, 'answer', '99'));
  perform pg_temp.cek(r->>'code' = 'SECTION_CLOSED', 'jawaban subtes 1 tidak bisa diubah lagi');
  r := pg_temp.api('startOrResumeExam', sis, to_jsonb(exm), '""');
  perform pg_temp.cek(r->>'sectionNumber' = '2' and r->>'participantId' = pid, 'masuk ulang tetap di subtes 2');

  -- Tambah waktu dan monitoring
  r := pg_temp.api('addParticipantTime', adm, jsonb_build_object('participantIds', jsonb_build_array(pid), 'minutes', 5));
  perform pg_temp.cek(pg_temp.sisa(pid) = 445, 'tambah waktu masuk ke subtes berjalan');
  perform pg_temp.maju(pid, interval '500 seconds');
  r := pg_temp.api('getExamMonitoringData', adm, to_jsonb(exm));
  perform pg_temp.cek(r#>>'{monitoring,0,SectionNumber}' = '3', 'monitoring menghitung subtes sebenarnya');
  r := pg_temp.api('saveStudentAnswer', sis, jsonb_build_object('participantId', pid, 'questionId', q1, 'answer', '99'));
  perform pg_temp.cek(r->>'code' = 'SECTION_CLOSED', 'lewat 10 detik jawaban ditolak');
  r := pg_temp.api('lanjutSubtes', sis, to_jsonb(pid));
  perform pg_temp.cek(r->>'sectionNumber' = '3' and pg_temp.sisa(pid) = 545, 'masuk subtes terakhir');
  perform pg_temp.cek((select "SectionDeadline" = "ServerDeadline" from public.exam_participants where "ParticipantID" = pid), 'batas subtes terakhir sama dengan batas ujian');

  -- Cadangkan dan pulihkan di tengah ujian
  cadangan := pg_temp.api('exportDatabaseBackup', adm)->'tables';
  r := pg_temp.api('importDatabaseRestore', adm, jsonb_build_object('mode', 'REPLACE', 'tables', cadangan));
  perform pg_temp.cek((r->>'success')::boolean, 'pulihkan cadangan');
  perform pg_temp.cek((select "SectionNumber" = 3 and "SectionsJSON" <> '' and "SectionDeadline" is not null from public.exam_participants where "ParticipantID" = pid)
    and (select count(*) = 3 from public.exam_questions where "ExamID" = exm and "SectionNumber" = 2)
    and (select "SectionsJSON" <> '' from public.exams where "ExamID" = exm), 'data subtes ikut pulih');

  -- Kumpulkan
  r := pg_temp.api('submitStudentExam', sis, to_jsonb(pid), 'false');
  perform pg_temp.cek((r->>'success')::boolean and r#>>'{result,CorrectCount}' = '1' and r#>>'{result,UnansweredCount}' = '8' and r#>>'{result,IsProvisional}' = 'FALSE', 'isian dikoreksi otomatis saat dikumpulkan');
  perform pg_temp.cek(pg_temp.api('lanjutSubtes', sis, to_jsonb(pid))->>'code' = 'EXAM_CLOSED', 'lembar yang sudah dikumpulkan tidak terbuka lagi');
  r := pg_temp.api('getParticipantResultDetail', sis, to_jsonb(pid));
  perform pg_temp.cek(r#>>'{details,0,SectionName}' = 'Penalaran Umum' and r#>>'{details,8,SectionName}' = 'Penalaran Matematika', 'rincian hasil menyebut subtes');

  -- Peserta pergi sampai semua waktu habis
  r := pg_temp.api('startOrResumeExam', sis, to_jsonb(exm), '"ABC123"');
  pid := r->>'participantId';
  perform pg_temp.cek(r#>>'{sections,1,Minutes}' = '7', 'peserta baru memakai durasi baru');
  perform pg_temp.maju(pid, interval '1 hour');
  r := pg_temp.api('lanjutSubtes', sis, to_jsonb(pid));
  perform pg_temp.cek((r->>'autoSubmitted')::boolean and (select "Status" = 'SUBMITTED' from public.exam_participants where "ParticipantID" = pid), 'semua waktu habis, terkumpul otomatis');

  -- ===== Ujian biasa tetap seperti semula =====
  r := pg_temp.api('saveExam', adm, (p - 'Sections') || jsonb_build_object('ExamTitle', 'Biasa', 'SubjectID', 'SUB-PM', 'BankID', b, 'DurationMinutes', 30, 'QuestionCount', 2, 'Token', ''));
  exm := r->>'ExamID';
  r := pg_temp.api('startOrResumeExam', sis, to_jsonb(exm), '""');
  pid := r->>'participantId';
  perform pg_temp.cek(r->>'sectionNumber' = '0' and r->'sections' = '[]' and r->>'remainingSeconds' = '1800' and jsonb_array_length(r->'questions') = 2, 'ujian biasa: satu timer');
  q := r->'questions';
  perform pg_temp.api('saveExam', adm, (p - 'Sections') || jsonb_build_object('ExamID', exm, 'ExamTitle', 'Biasa', 'SubjectID', 'SUB-PM', 'BankID', b, 'DurationMinutes', 30, 'QuestionCount', 2, 'Token', ''));
  r := pg_temp.api('startOrResumeExam', sis, to_jsonb(exm), '""');
  perform pg_temp.cek(r->'questions' = q, 'menyimpan ulang ujian biasa tidak mengganti soal peserta');
  r := pg_temp.api('submitStudentExam', sis, to_jsonb(pid), 'false');
  perform pg_temp.cek((r->>'success')::boolean, 'ujian biasa terkumpul');

  -- ===== Hak akses =====
  select count(*) into n from pg_proc where pronamespace = 'public'::regnamespace and proname like 'cbt\_%' and proname <> 'cbt_api' and has_function_privilege('anon', oid, 'execute');
  perform pg_temp.cek(n = 0, 'fungsi internal tertutup untuk publik');
end $$;
rollback;
\echo SEMUA UJI LULUS
