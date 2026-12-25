-- Uji 001-batasi-pengawas.sql di database lokal. Semua perubahan dibatalkan di akhir. Jangan dijalankan di Supabase asli.
\set ON_ERROR_STOP 1
begin;
update users set "PasswordHash" = cbt_hash_password('admin123') where "Username" = 'admin';
do $$
declare
  adm text; pgw text; sis text; naskah text; aksi text; r jsonb; semua text[]; izin text[] := array['getPublicSettings', 'loginUser',
    'validateSessionToken', 'logoutUser', 'getTeacherDashboardBundle', 'getExamMonitoringData', 'resetStudentLogin', 'resetStudentLoginBulk',
    'addParticipantTime', 'forceSubmitParticipants', 'resetExamForStudents', 'resetExamCheatViolations'];
begin
  adm := cbt_api('loginUser', '[{"username":"admin","password":"admin123"}]')->'session'->>'token';
  assert adm is not null, 'admin masuk';
  naskah := cbt_api('saveQuestionBank', jsonb_build_array(adm, '{"BankTitle":"N","SubjectID":"SUB-PU","ClassLevel":"12"}'::jsonb))->>'BankID';
  perform cbt_api('saveQuestionItem', jsonb_build_array(adm, jsonb_build_object('BankID', naskah, 'QuestionType', 'ISIAN', 'QuestionText', 'x', 'AnswerKeys', '["RAHASIAKUNCI"]'::jsonb)));
  perform cbt_api('saveStudent', jsonb_build_array(adm, '{"NIS":"77","FullName":"S","ClassID":"CLS-SNBT","Username":"s77","Password":"RAHASIASISWA"}'::jsonb));
  r := cbt_api('saveSupervisor', jsonb_build_array(adm, '{"FullName":"P","Username":"pgw","Password":"pgw12345"}'::jsonb));
  assert (r->>'success')::boolean, r::text;
  pgw := cbt_api('loginUser', '[{"username":"pgw","password":"pgw12345"}]')->'session'->>'token';
  sis := cbt_api('loginUser', '[{"username":"s77","password":"RAHASIASISWA"}]')->'session'->>'token';

  -- Setiap aksi yang ada di cbt_api, di luar daftar izin, ditolak untuk pengawas
  select array_agg(distinct m[1]) into semua from regexp_matches(pg_get_functiondef('cbt_api(text,jsonb)'::regprocedure), 'p_action = ''(\w+)'' THEN', 'g') m;
  assert cardinality(semua) > 50, 'daftar aksi terbaca';
  foreach aksi in array semua loop
    if aksi <> all(izin) then
      r := cbt_api(aksi, jsonb_build_array(pgw, naskah, ''));
      assert r->>'message' like 'Akses Ditolak: Pengawas ruang%', aksi || ' tidak ditolak: ' || r::text;
    end if;
  end loop;

  r := cbt_api('getTeacherDashboardBundle', jsonb_build_array(pgw));
  assert (r->>'success')::boolean and r::text not like '%RAHASIA%' and r::text not like '%PlainPassword%', 'data awal pengawas bersih';
  assert jsonb_array_length(r->'classes') > 0, 'kelas tetap ada untuk saringan';
  assert (cbt_api('getExamMonitoringData', jsonb_build_array(pgw, ''))->>'success')::boolean, 'monitoring pengawas jalan';
  assert (cbt_api('resetStudentLogin', jsonb_build_array(pgw, (select "StudentID" from students where "NIS" = '77')))->>'success')::boolean, 'reset login jalan';
  assert (cbt_api('validateSessionToken', jsonb_build_array(pgw))->>'success')::boolean, 'sesi pengawas tetap berlaku';

  assert cbt_api('getQuestionsByFilter', jsonb_build_array(adm, jsonb_build_object('BankID', naskah)))::text like '%RAHASIAKUNCI%', 'admin tetap melihat kunci';
  assert cbt_api('getTeacherDashboardBundle', jsonb_build_array(adm))::text like '%RAHASIASISWA%', 'admin tetap menerima data siswa';
  assert not has_function_privilege('anon', 'cbt_data_pengawas()', 'execute'), 'fungsi baru tertutup untuk publik';
  assert has_function_privilege('anon', 'cbt_api(text,jsonb)', 'execute'), 'cbt_api tetap terbuka';
  raise notice 'SEMUA UJI PENGAWAS LULUS (% aksi diperiksa)', cardinality(semua);
end $$;
rollback;
