-- 001: Membatasi akun pengawas ruang.
-- Sebelumnya pengawas dapat mengambil soal beserta kunci, dan menerima kata sandi siswa di data awal layarnya.
-- Sesudah ini pengawas hanya dapat memakai menu Monitoring dan Reset Login.
-- Jalankan sekali di Supabase SQL Editor. Aman diulang. Jika tidak cocok, semuanya batal otomatis.
begin;

-- Data awal layar pengawas: hanya yang dibutuhkan menu Monitoring.
create or replace function public.cbt_data_pengawas()
 returns jsonb
 language sql
 stable security definer
 set search_path to 'public'
as $function$
  select jsonb_build_object(
    'success', true,
    'settings', public.cbt_get_public_settings(),
    'stats', jsonb_build_object('totalTeachers', 0, 'totalStudents', 0, 'totalClasses', 0, 'totalSubjects', 0,
      'totalBanks', 0, 'totalQuestions', 0, 'totalExams', 0, 'activeExams', 0),
    'teachers', '[]'::jsonb, 'supervisors', '[]'::jsonb, 'students', '[]'::jsonb, 'banks', '[]'::jsonb, 'subjects', '[]'::jsonb,
    'rooms', coalesce((select jsonb_agg(to_jsonb(r) order by r."RoomName") from public.rooms r), '[]'::jsonb),
    'classes', coalesce((select jsonb_agg(to_jsonb(c) order by c."ClassName") from public.classes c), '[]'::jsonb),
    'exams', coalesce((select jsonb_agg(to_jsonb(e) order by e."ExamDate" desc, e."CreatedAt" desc) from public.exams e), '[]'::jsonb));
$function$;
revoke all on function public.cbt_data_pengawas() from public, anon, authenticated;

do $pasang$
declare
  v_def text := pg_get_functiondef('public.cbt_api(text,jsonb)'::regprocedure);
  v_jangkar text := '  -- ======================== 1. PUBLIC SETTINGS ========================';
  v_blok text := $blok$  -- [001-MULAI] Pengawas ruang hanya boleh memanggil aksi di daftar ini
  IF EXISTS (SELECT 1 FROM public.user_sessions WHERE token = v_token AND coalesce((session_json->>'IsProctor')::boolean, false)) THEN
    IF p_action NOT IN ('getPublicSettings', 'loginUser', 'validateSessionToken', 'logoutUser', 'getTeacherDashboardBundle',
      'getExamMonitoringData', 'resetStudentLogin', 'resetStudentLoginBulk', 'addParticipantTime', 'forceSubmitParticipants',
      'resetExamForStudents', 'resetExamCheatViolations') THEN
      RETURN jsonb_build_object('success', false, 'message', 'Akses Ditolak: Pengawas ruang hanya dapat memakai menu Monitoring dan Reset Login.');
    END IF;
    IF p_action = 'getTeacherDashboardBundle' THEN
      PERFORM public.cbt_require_auth(v_token, ARRAY['GURU']);
      RETURN public.cbt_data_pengawas();
    END IF;
  END IF;
  -- [001-SELESAI]
$blok$;
begin
  if position('[001-MULAI]' in v_def) = 0 then
    if (length(v_def) - length(replace(v_def, v_jangkar, ''))) / length(v_jangkar) <> 1 then
      raise exception 'Isi cbt_api tidak sesuai perkiraan. Tidak ada yang diubah.';
    end if;
    execute replace(v_def, v_jangkar, v_blok || v_jangkar);
  end if;
  if position('[001-MULAI]' in pg_get_functiondef('public.cbt_api(text,jsonb)'::regprocedure)) = 0 then
    raise exception 'Pembatasan pengawas gagal dipasang. Tidak ada yang diubah.';
  end if;
end $pasang$;

commit;
select 'Berhasil. Pengawas ruang hanya dapat memakai Monitoring dan Reset Login.' as hasil;
