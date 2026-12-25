-- PEMASANGAN DATABASE TRYOUT UTBK-SNBT
-- Jalankan sekali di proyek Supabase BARU yang masih kosong: SQL Editor > New query > tempel semua > Run.
-- Hasil terakhir menampilkan username, kata sandi admin, dan kode pemulihan. Simpan, karena hanya tampil sekali.
-- Jika ada bagian yang gagal, semuanya dibatalkan otomatis. Aman dijalankan ulang di proyek yang sama.

begin;

do $$
begin
  if to_regclass('public.users') is not null and to_regclass('public.cbt_rahasia') is null then
    raise exception 'Proyek ini sudah berisi aplikasi lain. Buat proyek Supabase baru. Tidak ada yang diubah.';
  end if;
end $$;

create schema if not exists extensions;
create extension if not exists pgcrypto with schema extensions;
set local check_function_bodies = off;

-- ===== TABEL =====
create table if not exists public.exams (
    "ExamID" text NOT NULL,
    "ExamTitle" text,
    "SubjectID" text,
    "SubjectName" text DEFAULT '',
    "ClassIDs" text DEFAULT '',
    "ExcludedStudentIDs" text DEFAULT '',
    "TeacherID" text,
    "TeacherName" text DEFAULT '',
    "ExamDate" text,
    "StartTime" text,
    "EndTime" text,
    "DurationMinutes" integer DEFAULT 60,
    "QuestionCount" integer DEFAULT 0,
    "BankID" text,
    "SelectionMethod" text DEFAULT 'RANDOM',
    "RandomizeQuestions" text DEFAULT 'TRUE',
    "RandomizeOptions" text DEFAULT 'TRUE',
    "MaxAttempts" integer DEFAULT 1,
    "MaxCheatViolations" integer DEFAULT 0,
    "RequireCamera" text DEFAULT 'FALSE',
    "MinSubmitMinutes" integer DEFAULT 0,
    "ManualExamURL" text DEFAULT '',
    "MaxNonEssayScore" double precision DEFAULT 100,
    "Token" text DEFAULT '',
    "ShowScore" text DEFAULT 'TRUE',
    "ShowDiscussion" text DEFAULT 'FALSE',
    "KKM" double precision DEFAULT 75,
    "Status" text DEFAULT 'Draft',
    "CreatedAt" timestamp with time zone DEFAULT now(),
    "EndDate" text DEFAULT '',
    primary key ("ExamID")
);

create table if not exists public.activity_logs (
    "LogID" text NOT NULL,
    "Timestamp" text DEFAULT '',
    "UserID" text DEFAULT '',
    "Username" text DEFAULT '',
    "Role" text DEFAULT '',
    "Action" text DEFAULT '',
    "Details" text DEFAULT '',
    primary key ("LogID")
);

create table if not exists public.answers (
    "AnswerID" text NOT NULL,
    "ParticipantID" text,
    "ExamID" text,
    "StudentID" text,
    "QuestionID" text,
    "StudentAnswerJSON" text DEFAULT '',
    "IsDoubt" text DEFAULT 'FALSE',
    "ScoreObtained" double precision DEFAULT 0,
    "MaxScore" double precision DEFAULT 0,
    "IsCorrect" text DEFAULT 'FALSE',
    "UpdatedAt" text DEFAULT '',
    primary key ("AnswerID")
);

create table if not exists public.cbt_izin_unggah (
    nama text NOT NULL,
    berlaku_sampai timestamp with time zone NOT NULL,
    primary key (nama)
);

create table if not exists public.cheat_logs (
    "LogID" text NOT NULL,
    "Timestamp" text DEFAULT '',
    "ExamID" text,
    "ParticipantID" text,
    "StudentID" text,
    "NIS" text DEFAULT '',
    "StudentName" text DEFAULT '',
    "ClassName" text DEFAULT '',
    "ViolationType" text DEFAULT 'PINDAH_TAB',
    "ViolationCount" integer DEFAULT 1,
    primary key ("LogID")
);

create table if not exists public.classes (
    "ClassID" text NOT NULL,
    "ClassName" text,
    "GradeLevel" text,
    "Major" text DEFAULT '',
    "CreatedAt" timestamp with time zone DEFAULT now(),
    primary key ("ClassID")
);

create table if not exists public.exam_participants (
    "ParticipantID" text NOT NULL,
    "ExamID" text,
    "StudentID" text,
    "NIS" text DEFAULT '',
    "StudentName" text DEFAULT '',
    "ClassName" text DEFAULT '',
    "AttemptNumber" integer DEFAULT 1,
    "StartTime" text DEFAULT '',
    "ServerDeadline" timestamp with time zone,
    "SubmitTime" text DEFAULT '',
    "Status" text DEFAULT 'IN_PROGRESS',
    "QuestionOrderJSON" text DEFAULT '[]',
    "OptionOrderJSON" text DEFAULT '{}',
    "MonitoringCleared" text DEFAULT 'FALSE',
    "LastSnapshotData" text DEFAULT '',
    "LastSnapshotAt" text DEFAULT '',
    primary key ("ParticipantID")
);

create table if not exists public.exam_questions (
    "ExamQuestionID" text NOT NULL,
    "ExamID" text,
    "QuestionID" text,
    "OrderNumber" integer DEFAULT 1,
    "QuestionSnapshotJSON" text DEFAULT '',
    primary key ("ExamQuestionID")
);

create table if not exists public.item_analysis (
    "AnalysisID" text NOT NULL,
    "ExamID" text,
    "QuestionID" text,
    "QuestionNumber" integer DEFAULT 1,
    "QuestionType" text DEFAULT '',
    "TotalParticipants" integer DEFAULT 0,
    "FullCorrectCount" integer DEFAULT 0,
    "DifficultyIndexP" double precision DEFAULT 0,
    "DifficultyCategory" text DEFAULT '',
    "DiscIndexD" double precision DEFAULT 0,
    "DiscCategory" text DEFAULT '',
    "OptionDistributionJSON" text DEFAULT '{}',
    "InactiveDistractors" text DEFAULT '-',
    "Recommendation" text DEFAULT '',
    "AnalysisNote" text DEFAULT '',
    "CalculatedAt" text DEFAULT '',
    primary key ("AnalysisID")
);

create table if not exists public.question_banks (
    "BankID" text NOT NULL,
    "BankTitle" text,
    "TeacherID" text,
    "TeacherName" text DEFAULT '',
    "SubjectID" text,
    "SubjectName" text DEFAULT '',
    "ClassLevel" text,
    "Topic" text DEFAULT '',
    "LearningObjective" text DEFAULT '',
    "CreatedAt" timestamp with time zone DEFAULT now(),
    primary key ("BankID")
);

create table if not exists public.question_options (
    "OptionID" text NOT NULL,
    "QuestionID" text,
    "OptionLabel" text,
    "OptionText" text DEFAULT '',
    "OptionImageURL" text DEFAULT '',
    "PairText" text DEFAULT '',
    "IsCorrect" text DEFAULT 'FALSE',
    primary key ("OptionID")
);

create table if not exists public.questions (
    "QuestionID" text NOT NULL,
    "BankID" text,
    "QuestionType" text,
    "QuestionText" text DEFAULT '',
    "QuestionImageURL" text DEFAULT '',
    "ImagePosition" text DEFAULT 'bottom',
    "Difficulty" text DEFAULT 'Sedang',
    "Weight" double precision DEFAULT 1,
    "AnswerKeyJSON" text DEFAULT '',
    "ScoringMode" text DEFAULT 'PARTIAL',
    "Discussion" text DEFAULT '',
    "CreatedAt" timestamp with time zone DEFAULT now(),
    "UpdatedAt" timestamp with time zone DEFAULT now(),
    "StimulusText" text DEFAULT '',
    "StimulusImageURL" text DEFAULT '',
    primary key ("QuestionID")
);

create table if not exists public.results (
    "ResultID" text NOT NULL,
    "ParticipantID" text,
    "ExamID" text,
    "StudentID" text,
    "NIS" text DEFAULT '',
    "StudentName" text DEFAULT '',
    "ClassID" text DEFAULT '',
    "ClassName" text DEFAULT '',
    "TotalScoreObtained" double precision DEFAULT 0,
    "TotalMaxScore" double precision DEFAULT 0,
    "FinalGrade" double precision DEFAULT 0,
    "CorrectCount" integer DEFAULT 0,
    "WrongCount" integer DEFAULT 0,
    "UnansweredCount" integer DEFAULT 0,
    "IsPassed" text DEFAULT 'BELUM TUNTAS',
    "SubmitTime" text DEFAULT '',
    "IsProvisional" text DEFAULT 'FALSE',
    primary key ("ResultID")
);

create table if not exists public.rooms (
    "RoomID" text NOT NULL,
    "RoomName" text,
    "ClassIDs" text DEFAULT '',
    "ExcludedStudentIDs" text DEFAULT '',
    "Capacity" integer DEFAULT 40,
    "ParticipantNumbersJSON" text DEFAULT '',
    "SeatLayoutJSON" text DEFAULT '',
    "CreatedAt" timestamp with time zone DEFAULT now(),
    primary key ("RoomID")
);

create table if not exists public.settings (
    "Key" text NOT NULL,
    "Value" text,
    "UpdatedAt" timestamp with time zone DEFAULT now(),
    primary key ("Key")
);

create table if not exists public.students (
    "StudentID" text NOT NULL,
    "NIS" text,
    "NISN" text DEFAULT '',
    "FullName" text,
    "ClassID" text,
    "ClassName" text,
    "Username" text,
    "PlainPassword" text DEFAULT '',
    "CreatedAt" timestamp with time zone DEFAULT now(),
    "AccessDays" integer DEFAULT 0,
    "ExpiresAt" timestamp with time zone,
    "ExamIDs" text DEFAULT '',
    primary key ("StudentID")
);

create table if not exists public.subjects (
    "SubjectID" text NOT NULL,
    "SubjectCode" text,
    "SubjectName" text,
    "CreatedAt" timestamp with time zone DEFAULT now(),
    primary key ("SubjectID")
);

create table if not exists public.supervisors (
    "SupervisorID" text NOT NULL,
    "FullName" text,
    "Username" text,
    "RoomID" text DEFAULT '',
    "RoomName" text DEFAULT 'Semua Ruang',
    "Phone" text DEFAULT '',
    "CreatedAt" timestamp with time zone DEFAULT now(),
    primary key ("SupervisorID")
);

create table if not exists public.teachers (
    "TeacherID" text NOT NULL,
    "NIP" text DEFAULT '',
    "FullName" text,
    "Username" text,
    "SubjectIDs" text DEFAULT '',
    "TeacherMode" text DEFAULT 'GURU_MAPEL',
    "AssignedClassIDs" text DEFAULT '',
    "Phone" text DEFAULT '',
    "CreatedAt" timestamp with time zone DEFAULT now(),
    primary key ("TeacherID")
);

create table if not exists public.user_sessions (
    token text NOT NULL,
    "UserID" text,
    "Role" text,
    session_json jsonb,
    expires_at timestamp with time zone,
    primary key (token)
);

create table if not exists public.users (
    "UserID" text NOT NULL,
    "Username" text,
    "PasswordHash" text,
    "Role" text,
    "RefID" text,
    "FullName" text,
    "IsActive" text DEFAULT 'TRUE',
    "CreatedAt" timestamp with time zone DEFAULT now(),
    primary key ("UserID")
);

-- Ujian bersubtes. "SectionsJSON" kosong berarti ujian biasa dengan satu timer.
-- exams: susunan subtes. exam_participants: salinannya saat peserta mulai, subtes yang sedang berjalan, dan batas waktunya.
alter table public.exams add column if not exists "SectionsJSON" text default '';
alter table public.exam_questions add column if not exists "SectionNumber" integer default 0;
alter table public.exam_participants add column if not exists "SectionsJSON" text default '';
alter table public.exam_participants add column if not exists "SectionNumber" integer default 0;
alter table public.exam_participants add column if not exists "SectionDeadline" timestamp with time zone;

-- Kunci acak untuk mengacak kata sandi. Jangan diubah atau dihapus: semua kata sandi menjadi tidak berlaku.
create table if not exists public.cbt_rahasia (nama text primary key, nilai text not null);
insert into public.cbt_rahasia values ('kunci_sandi', encode(extensions.gen_random_bytes(32), 'hex')) on conflict do nothing;

create table if not exists public.cbt_gagal_masuk (
  id bigint generated always as identity primary key,
  nama text not null, ip text not null default '', waktu timestamptz not null default now()
);
create index if not exists idx_gagal_nama on public.cbt_gagal_masuk (nama);

create index if not exists idx_answers_participant on public.answers ("ParticipantID");
create index if not exists idx_answers_exam on public.answers ("ExamID");
create index if not exists idx_participants_exam on public.exam_participants ("ExamID");
create index if not exists idx_participants_student on public.exam_participants ("StudentID");
create index if not exists idx_exam_questions_exam on public.exam_questions ("ExamID");
create index if not exists idx_options_question on public.question_options ("QuestionID");
create index if not exists idx_questions_bank on public.questions ("BankID");
create index if not exists idx_results_exam on public.results ("ExamID");
create index if not exists idx_results_student on public.results ("StudentID");
create index if not exists idx_cheat_exam on public.cheat_logs ("ExamID");
create index if not exists idx_users_username on public.users (lower("Username"));
create index if not exists idx_users_ref on public.users ("RefID");
create index if not exists idx_students_nis on public.students ("NIS");
create index if not exists idx_students_class on public.students ("ClassID");

-- ===== FUNGSI =====
CREATE OR REPLACE FUNCTION public.cbt_akhir_hari(p_day date)
 RETURNS timestamp with time zone
 LANGUAGE sql
 STABLE
 SET search_path TO 'public'
AS $function$
  select (p_day + time '23:59:59') at time zone public.cbt_get_tz_iana();
$function$;

CREATE OR REPLACE FUNCTION public.cbt_allowed_classes(p_sess jsonb)
 RETURNS text[]
 LANGUAGE sql
 IMMUTABLE
AS $function$
  SELECT array_remove(string_to_array(regexp_replace(coalesce(p_sess->>'AssignedClassIDs', ''), '\s+', '', 'g'), ','), '');
$function$;

CREATE OR REPLACE FUNCTION public.cbt_allowed_subjects(p_sess jsonb)
 RETURNS text[]
 LANGUAGE sql
 IMMUTABLE
AS $function$
  SELECT array_remove(string_to_array(regexp_replace(coalesce(p_sess->>'SubjectIDs', ''), '\s+', '', 'g'), ','), '');
$function$;

CREATE OR REPLACE FUNCTION public.cbt_angka_isian(p_val text)
 RETURNS numeric[]
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO 'public'
AS $function$
-- Semua arti angka yang mungkin: "0,5" dan "0.5" sama; "1.250" bisa berarti 1250 atau 1,25.
DECLARE
  v TEXT := public.cbt_teks_isian(p_val);
  h NUMERIC[] := ARRAY[]::numeric[];
BEGIN
  IF length(v) > 200 THEN RETURN h; END IF;
  IF v ~ '^[+-]?[0-9]+$' OR v ~ '^[+-]?[0-9]*[.,][0-9]+$' THEN h := h || replace(v, ',', '.')::numeric; END IF;
  IF v ~ '^[+-]?[1-9][0-9]{0,2}([.][0-9]{3})+(,[0-9]+)?$' THEN h := h || replace(replace(v, '.', ''), ',', '.')::numeric; END IF;
  IF v ~ '^[+-]?[1-9][0-9]{0,2}(,[0-9]{3})+([.][0-9]+)?$' THEN h := h || replace(v, ',', '')::numeric; END IF;
  RETURN h;
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_api(p_action text, p_args jsonb DEFAULT '[]'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_token TEXT := coalesce(p_args->>0, '');
  v_arg1 JSONB := p_args->1;
  v_arg2 JSONB := p_args->2;
  v_session JSONB;
  v_now TEXT := public.cbt_now_str();
  v_res JSONB;

  -- Variabel kerja umum
  v_id TEXT;
  v_id2 TEXT;
  v_txt TEXT;
  v_txt2 TEXT;
  v_user public.users%ROWTYPE;
  v_stu public.students%ROWTYPE;
  v_exam public.exams%ROWTYPE;
  v_part public.exam_participants%ROWTYPE;
  v_r RECORD;
  v_elem JSONB;
  v_arr JSONB;
  v_obj JSONB;
  v_cnt INT;
  v_cnt2 INT;
  v_idx INT;
  v_sections JSONB := '[]'::jsonb;
  v_tetap BOOLEAN := false;
BEGIN
  -- ======================== 1. PUBLIC SETTINGS ========================
  IF p_action = 'getPublicSettings' THEN
    RETURN public.cbt_get_public_settings();

  -- ======================== 2. LOGIN & SESI ========================
  ELSIF p_action = 'loginUser' THEN
    v_arg1 := p_args->0;
    v_txt  := trim(coalesce(v_arg1->>'username', ''));
    v_txt2 := trim(coalesce(v_arg1->>'password', ''));
    IF v_txt = '' OR v_txt2 = '' THEN
      RETURN jsonb_build_object('success', false, 'message', 'Username/NIS dan Password wajib diisi.');
    END IF;

    IF NOT public.cbt_boleh_coba('masuk', v_txt) THEN
      RETURN jsonb_build_object('success', false, 'message', 'Terlalu banyak percobaan. Coba lagi 15 menit lagi.');
    END IF;

    DELETE FROM public.user_sessions WHERE expires_at <= NOW();

    SELECT * INTO v_user FROM public.users
    WHERE lower("Username") = lower(v_txt) AND upper("IsActive") <> 'FALSE' LIMIT 1;

    IF NOT FOUND THEN
      SELECT * INTO v_stu FROM public.students WHERE "NIS" = v_txt LIMIT 1;
      IF FOUND THEN
        SELECT * INTO v_user FROM public.users
        WHERE "RefID" = v_stu."StudentID" AND "Role" = 'SISWA' AND upper("IsActive") <> 'FALSE' LIMIT 1;
      END IF;
    END IF;

    IF v_user."UserID" IS NULL THEN
      RETURN jsonb_build_object('success', false, 'message', 'Akun tidak ditemukan atau tidak aktif.');
    END IF;

    IF v_user."PasswordHash" IS DISTINCT FROM public.cbt_hash_password(v_txt2) THEN
      PERFORM public.cbt_catat_gagal('masuk', v_txt);
      RETURN jsonb_build_object('success', false, 'message', 'Password yang Anda masukkan salah.');
    END IF;

    v_obj := jsonb_build_object('ClassID', '', 'ClassName', '', 'NIS', '');
    IF v_user."Role" = 'SISWA' THEN
      SELECT count(*) INTO v_cnt FROM public.user_sessions WHERE "UserID" = v_user."UserID" AND expires_at > NOW();
      IF v_cnt > 0 THEN
        RETURN jsonb_build_object('success', false, 'message', 'Akun Anda masih terkunci/aktif di perangkat atau browser lain. Hubungi Pengawas/Admin untuk Reset Login.');
      END IF;
      SELECT * INTO v_stu FROM public.students WHERE "StudentID" = v_user."RefID" LIMIT 1;
      IF FOUND THEN
        v_obj := jsonb_build_object('ClassID', v_stu."ClassID", 'ClassName', v_stu."ClassName", 'NIS', v_stu."NIS");
      END IF;
    END IF;

    IF v_user."Role" = 'GURU' THEN
      SELECT "SupervisorID", coalesce("RoomID", '') AS "RoomID", coalesce(NULLIF(trim("RoomName"), ''), 'Semua Ruang') AS "RoomName"
      INTO v_r
      FROM public.supervisors
      WHERE ("SupervisorID" = v_user."RefID" OR lower("Username") = lower(v_user."Username"))
        AND lower(v_user."Username") <> 'admin'
      LIMIT 1;

      IF FOUND THEN
        v_obj := v_obj || jsonb_build_object(
          'IsProctor', true,
          'RoomID', v_r."RoomID",
          'RoomName', v_r."RoomName",
          'SubjectIDs', 'ALL',
          'TeacherMode', 'GURU_MAPEL',
          'AssignedClassIDs', '',
          'IsAdmin', false
        );
      ELSE
        SELECT coalesce("SubjectIDs", ''), coalesce(NULLIF(trim("TeacherMode"), ''), 'GURU_MAPEL'), coalesce("AssignedClassIDs", '')
        INTO v_txt, v_txt2, v_id2
        FROM public.teachers WHERE "TeacherID" = v_user."RefID" LIMIT 1;
        v_obj := v_obj || jsonb_build_object(
          'IsProctor', false,
          'RoomID', '',
          'RoomName', '',
          'SubjectIDs', coalesce(v_txt, ''),
          'TeacherMode', coalesce(v_txt2, 'GURU_MAPEL'),
          'AssignedClassIDs', coalesce(v_id2, ''),
          'IsAdmin', (lower(v_user."Username") = 'admin' OR v_user."RefID" = 'TCH-ADMIN01' OR upper(trim(coalesce(v_txt, ''))) = 'ALL')
        );
      END IF;
    ELSE
      v_obj := v_obj || jsonb_build_object('IsProctor', false, 'RoomID', '', 'RoomName', '', 'SubjectIDs', '', 'TeacherMode', 'GURU_MAPEL', 'AssignedClassIDs', '', 'IsAdmin', false);
    END IF;

    v_id := encode(gen_random_bytes(24), 'hex');
    v_session := jsonb_build_object(
      'token', v_id,
      'UserID', v_user."UserID",
      'Username', v_user."Username",
      'Role', v_user."Role",
      'RefID', v_user."RefID",
      'FullName', v_user."FullName",
      'IsProctor', coalesce((v_obj->>'IsProctor')::boolean, false),
      'RoomID', coalesce(v_obj->>'RoomID', ''),
      'RoomName', coalesce(v_obj->>'RoomName', ''),
      'IsAdmin', coalesce((v_obj->>'IsAdmin')::boolean, false),
      'SubjectIDs', coalesce(v_obj->>'SubjectIDs', ''),
      'TeacherMode', coalesce(v_obj->>'TeacherMode', 'GURU_MAPEL'),
      'AssignedClassIDs', coalesce(v_obj->>'AssignedClassIDs', ''),
      'ClassID', v_obj->>'ClassID',
      'ClassName', v_obj->>'ClassName',
      'NIS', v_obj->>'NIS',
      'loginAt', (extract(epoch from NOW()) * 1000)::bigint
    );

    INSERT INTO public.user_sessions (token, "UserID", "Role", session_json, expires_at)
    VALUES (v_id, v_user."UserID", v_user."Role", v_session, NOW() + INTERVAL '6 hours');

    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_user."UserID", v_user."Username", v_user."Role", 'LOGIN', 'Login via Supabase');

    RETURN jsonb_build_object('success', true, 'session', v_session, 'settings', public.cbt_get_public_settings());

  ELSIF p_action = 'validateSessionToken' THEN
    BEGIN
      v_session := public.cbt_require_auth(v_token, ARRAY[]::text[]);
      RETURN jsonb_build_object('success', true, 'session', v_session, 'settings', public.cbt_get_public_settings());
    EXCEPTION WHEN OTHERS THEN
      RETURN jsonb_build_object('success', false, 'message', SQLERRM, 'settings', public.cbt_get_public_settings());
    END;

  ELSIF p_action = 'logoutUser' THEN
    DELETE FROM public.user_sessions WHERE token = v_token;
    RETURN jsonb_build_object('success', true);

  ELSIF p_action = 'resetStudentLogin' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id := coalesce(p_args->>1, '');
    SELECT * INTO v_user FROM public.users WHERE "RefID" = v_id AND "Role" = 'SISWA' LIMIT 1;
    IF NOT FOUND THEN
      RETURN jsonb_build_object('success', false, 'message', 'Akun login siswa tidak ditemukan.');
    END IF;
    DELETE FROM public.user_sessions WHERE "UserID" = v_user."UserID";
    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'RESET_LOGIN', 'Reset login: ' || v_user."FullName");
    RETURN jsonb_build_object('success', true, 'message', 'Login siswa "' || v_user."FullName" || '" berhasil di-reset. Siswa kini dapat login kembali.');

  ELSIF p_action = 'clearLoginHistory' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id  := trim(coalesce(p_args->>1, ''));
    v_id2 := trim(coalesce(p_args->>2, ''));
    v_cnt := 0;
    v_cnt2 := 0;
    v_idx := 0;
    IF v_id <> '' THEN
      SELECT * INTO v_user FROM public.users WHERE "RefID" = v_id AND "Role" = 'SISWA' LIMIT 1;
      IF NOT FOUND THEN
        RETURN jsonb_build_object('success', false, 'message', 'Akun siswa tidak ditemukan.');
      END IF;
      DELETE FROM public.user_sessions WHERE "UserID" = v_user."UserID";
      GET DIAGNOSTICS v_cnt = ROW_COUNT;
      IF v_id2 <> '' THEN
        UPDATE public.exam_participants SET "MonitoringCleared" = 'TRUE'
        WHERE "StudentID" = v_id AND "ExamID" = v_id2 AND upper(coalesce("MonitoringCleared", 'FALSE')) <> 'TRUE';
      ELSE
        UPDATE public.exam_participants SET "MonitoringCleared" = 'TRUE'
        WHERE "StudentID" = v_id AND upper(coalesce("MonitoringCleared", 'FALSE')) <> 'TRUE';
      END IF;
      GET DIAGNOSTICS v_idx = ROW_COUNT;
      DELETE FROM public.activity_logs WHERE "Username" = v_user."Username" AND "Action" IN ('LOGIN', 'RESET_LOGIN');
      GET DIAGNOSTICS v_cnt2 = ROW_COUNT;
    ELSIF v_id2 <> '' THEN
      DELETE FROM public.user_sessions us
      USING public.users u
      WHERE us."UserID" = u."UserID" AND u."Role" = 'SISWA'
        AND u."RefID" IN (SELECT DISTINCT "StudentID" FROM public.exam_participants WHERE "ExamID" = v_id2);
      GET DIAGNOSTICS v_cnt = ROW_COUNT;
      UPDATE public.exam_participants SET "MonitoringCleared" = 'TRUE'
      WHERE "ExamID" = v_id2 AND upper(coalesce("MonitoringCleared", 'FALSE')) <> 'TRUE';
      GET DIAGNOSTICS v_idx = ROW_COUNT;
      DELETE FROM public.activity_logs al
      USING public.users u
      WHERE al."Username" = u."Username" AND u."Role" = 'SISWA' AND al."Action" IN ('LOGIN', 'RESET_LOGIN')
        AND u."RefID" IN (SELECT DISTINCT "StudentID" FROM public.exam_participants WHERE "ExamID" = v_id2);
      GET DIAGNOSTICS v_cnt2 = ROW_COUNT;
    ELSE
      DELETE FROM public.user_sessions WHERE "Role" = 'SISWA';
      GET DIAGNOSTICS v_cnt = ROW_COUNT;
      UPDATE public.exam_participants SET "MonitoringCleared" = 'TRUE'
      WHERE upper(coalesce("MonitoringCleared", 'FALSE')) <> 'TRUE';
      GET DIAGNOSTICS v_idx = ROW_COUNT;
      DELETE FROM public.activity_logs WHERE "Role" = 'SISWA' AND "Action" IN ('LOGIN', 'RESET_LOGIN');
      GET DIAGNOSTICS v_cnt2 = ROW_COUNT;
    END IF;
    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'CLEAR_LOGIN_HISTORY', 'Membersihkan ' || v_cnt || ' sesi login & ' || v_idx || ' baris monitoring');
    RETURN jsonb_build_object('success', true, 'deletedSessions', v_cnt, 'clearedMonitoring', v_idx, 'deletedLogs', v_cnt2, 'message', 'Berhasil membersihkan ' || v_cnt || ' sesi login aktif & ' || v_idx || ' baris monitoring. Nilai dan laporan hasil ujian tetap aman.');

  ELSIF p_action = 'clearExamReports' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id := trim(coalesce(p_args->>1, ''));
    IF v_id <> '' THEN
      DELETE FROM public.answers WHERE "ExamID" = v_id;
      DELETE FROM public.results WHERE "ExamID" = v_id;
      DELETE FROM public.cheat_logs WHERE "ExamID" = v_id;
      DELETE FROM public.item_analysis WHERE "ExamID" = v_id;
      DELETE FROM public.exam_participants WHERE "ExamID" = v_id;
    ELSE
      DELETE FROM public.answers WHERE "AnswerID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.results WHERE "ResultID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.cheat_logs WHERE "LogID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.item_analysis WHERE "AnalysisID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.exam_participants WHERE "ParticipantID" IS DISTINCT FROM '__CBT_KEEP__';
    END IF;
    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'CLEAR_EXAM_REPORTS', 'Menghapus laporan ' || coalesce(NULLIF(v_id, ''), 'seluruh ujian'));
    RETURN jsonb_build_object('success', true, 'message', 'Data laporan ujian berhasil dibersihkan. Konfigurasi ujian dan bank soal tetap dipertahankan.');

  ELSIF p_action = 'resetStudentPasswords' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id := trim(coalesce(p_args->>1, ''));
    IF v_id = '' THEN
      RETURN jsonb_build_object('success', false, 'message', 'Pilih kelas terlebih dahulu.');
    END IF;
    v_arr := '[]'::jsonb;
    FOR v_r IN
      SELECT s."StudentID", s."NIS", s."FullName", u."UserID"
      FROM public.students s
      INNER JOIN public.users u ON u."RefID" = s."StudentID" AND u."Role" = 'SISWA'
      WHERE s."ClassID" = v_id
      ORDER BY s."FullName"
    LOOP
      v_txt := lpad((floor(random() * 90000000) + 10000000)::bigint::text, 8, '0');
      UPDATE public.users SET "PasswordHash" = public.cbt_hash_password(v_txt) WHERE "UserID" = v_r."UserID";
      UPDATE public.students SET "PlainPassword" = v_txt WHERE "StudentID" = v_r."StudentID";
      v_arr := v_arr || jsonb_build_object('StudentID', v_r."StudentID", 'FullName', v_r."FullName", 'NIS', v_r."NIS", 'Password', v_txt);
    END LOOP;
    IF jsonb_array_length(v_arr) = 0 THEN
      RETURN jsonb_build_object('success', false, 'message', 'Tidak ditemukan akun siswa pada kelas tersebut.');
    END IF;
    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'RESET_STUDENT_PASSWORDS', 'Reset password kartu ujian kelas ' || v_id);
    RETURN jsonb_build_object('success', true, 'credentials', v_arr, 'message', 'Password baru berhasil dibuat. Simpan atau cetak kartu sekarang; password tidak dapat ditampilkan kembali setelah halaman ditutup.');

  ELSIF p_action = 'resetExamCheatViolations' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    IF NOT public.cbt_is_admin(v_session) THEN RAISE EXCEPTION 'Akses Ditolak: Fitur ini hanya untuk Administrator dan pengawas.'; END IF;
    v_id := trim(coalesce(p_args->>1, ''));
    SELECT * INTO v_part FROM public.exam_participants WHERE "ParticipantID" = v_id LIMIT 1;
    IF NOT FOUND THEN
      RETURN jsonb_build_object('success', false, 'message', 'Data peserta ujian tidak ditemukan.');
    END IF;
    DELETE FROM public.cheat_logs WHERE "ParticipantID" = v_id;
    DELETE FROM public.answers WHERE "ParticipantID" = v_id;
    DELETE FROM public.results WHERE "ParticipantID" = v_id;
    DELETE FROM public.exam_participants WHERE "ParticipantID" = v_id;
    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'RESET_CHEAT_VIOLATIONS', 'Reset pelanggaran dan percobaan siswa ' || v_part."StudentName" || ' pada ujian ' || v_part."ExamID");
    RETURN jsonb_build_object('success', true, 'message', 'Pelanggaran dan percobaan lama dihapus. Siswa dapat memulai ujian kembali sesuai jadwal dan batas percobaan.');

  -- ======================== 3. SETTINGS & DASHBOARD GURU ========================
  ELSIF p_action = 'saveSchoolSettings' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_obj := public.cbt_get_public_settings();
    INSERT INTO public.settings ("Key", "Value", "UpdatedAt") VALUES
      ('SCHOOL_NAME',             CASE WHEN v_arg1 ? 'SCHOOL_NAME' THEN trim(coalesce(v_arg1->>'SCHOOL_NAME', '')) ELSE v_obj->>'SCHOOL_NAME' END, NOW()),
      ('SCHOOL_LOGO',             CASE WHEN v_arg1 ? 'SCHOOL_LOGO' THEN trim(coalesce(v_arg1->>'SCHOOL_LOGO', '')) ELSE v_obj->>'SCHOOL_LOGO' END, NOW()),
      ('SCHOOL_ADDRESS',          CASE WHEN v_arg1 ? 'SCHOOL_ADDRESS' THEN trim(coalesce(v_arg1->>'SCHOOL_ADDRESS', '')) ELSE v_obj->>'SCHOOL_ADDRESS' END, NOW()),
      ('PRINCIPAL_NAME',          CASE WHEN v_arg1 ? 'PRINCIPAL_NAME' THEN trim(coalesce(v_arg1->>'PRINCIPAL_NAME', '')) ELSE v_obj->>'PRINCIPAL_NAME' END, NOW()),
      ('PRINCIPAL_NIP',           CASE WHEN v_arg1 ? 'PRINCIPAL_NIP' THEN trim(coalesce(v_arg1->>'PRINCIPAL_NIP', '')) ELSE v_obj->>'PRINCIPAL_NIP' END, NOW()),
      ('ACADEMIC_YEAR',           CASE WHEN v_arg1 ? 'ACADEMIC_YEAR' THEN trim(coalesce(v_arg1->>'ACADEMIC_YEAR', '')) ELSE v_obj->>'ACADEMIC_YEAR' END, NOW()),
      ('SEMESTER',                CASE WHEN v_arg1 ? 'SEMESTER' THEN trim(coalesce(v_arg1->>'SEMESTER', 'Ganjil')) ELSE v_obj->>'SEMESTER' END, NOW()),
      ('TIMEZONE',                CASE WHEN v_arg1 ? 'TIMEZONE' THEN trim(coalesce(v_arg1->>'TIMEZONE', 'WIB')) ELSE v_obj->>'TIMEZONE' END, NOW()),
      ('SCHOOL_CITY',             CASE WHEN v_arg1 ? 'SCHOOL_CITY' THEN trim(coalesce(v_arg1->>'SCHOOL_CITY', '')) ELSE v_obj->>'SCHOOL_CITY' END, NOW()),
      ('LETTERHEAD_MODE',         CASE WHEN v_arg1 ? 'LETTERHEAD_MODE' THEN trim(coalesce(v_arg1->>'LETTERHEAD_MODE', 'STANDARD')) ELSE v_obj->>'LETTERHEAD_MODE' END, NOW()),
      ('SCHOOL_LETTERHEAD_IMAGE', CASE WHEN v_arg1 ? 'SCHOOL_LETTERHEAD_IMAGE' THEN trim(coalesce(v_arg1->>'SCHOOL_LETTERHEAD_IMAGE', '')) ELSE v_obj->>'SCHOOL_LETTERHEAD_IMAGE' END, NOW()),
      ('EXAM_PORTAL_URL',         CASE WHEN v_arg1 ? 'EXAM_PORTAL_URL' THEN trim(coalesce(v_arg1->>'EXAM_PORTAL_URL', '')) ELSE v_obj->>'EXAM_PORTAL_URL' END, NOW()),
      ('LOGIN_BANNER_IMAGE',      CASE WHEN v_arg1 ? 'LOGIN_BANNER_IMAGE' THEN trim(coalesce(v_arg1->>'LOGIN_BANNER_IMAGE', '')) ELSE v_obj->>'LOGIN_BANNER_IMAGE' END, NOW())
    ON CONFLICT ("Key") DO UPDATE SET "Value" = EXCLUDED."Value", "UpdatedAt" = NOW();
    IF length(trim(coalesce(v_arg1->>'ADMIN_RECOVERY_CODE', ''))) BETWEEN 1 AND 11 THEN
      RAISE EXCEPTION 'Kode Pemulihan Admin minimal 12 karakter.';
    END IF;
    IF v_arg1 ? 'ADMIN_RECOVERY_CODE' AND trim(coalesce(v_arg1->>'ADMIN_RECOVERY_CODE', '')) <> '' THEN
      INSERT INTO public.settings ("Key", "Value", "UpdatedAt") VALUES ('ADMIN_RECOVERY_CODE', trim(v_arg1->>'ADMIN_RECOVERY_CODE'), NOW())
      ON CONFLICT ("Key") DO UPDATE SET "Value" = EXCLUDED."Value", "UpdatedAt" = NOW();
    END IF;
    RETURN jsonb_build_object('success', true, 'message', 'Identitas sekolah berhasil disimpan.', 'settings', public.cbt_get_public_settings());

  ELSIF p_action = 'getTeacherDashboardBundle' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    DELETE FROM public.user_sessions WHERE expires_at <= NOW();

    RETURN jsonb_build_object(
      'success', true,
      'settings', public.cbt_get_public_settings(),
      'stats', jsonb_build_object(
        'totalTeachers',  CASE WHEN public.cbt_is_admin(v_session) THEN (SELECT count(*) FROM public.teachers) ELSE 1 END,
        'totalStudents',  CASE
                            WHEN public.cbt_is_admin(v_session) THEN (SELECT count(*) FROM public.students)
                            WHEN public.cbt_is_guru_kelas(v_session) THEN (SELECT count(*) FROM public.students s WHERE s."ClassID" = ANY(public.cbt_allowed_classes(v_session)))
                            ELSE (SELECT count(*) FROM public.students)
                          END,
        'totalClasses',   CASE
                            WHEN public.cbt_is_guru_kelas(v_session) THEN (SELECT count(*) FROM public.classes c WHERE c."ClassID" = ANY(public.cbt_allowed_classes(v_session)))
                            ELSE (SELECT count(*) FROM public.classes)
                          END,
        'totalSubjects',  (SELECT count(*) FROM public.subjects s WHERE public.cbt_is_admin(v_session) OR public.cbt_is_guru_kelas(v_session) OR s."SubjectID" = ANY(public.cbt_allowed_subjects(v_session))),
        'totalBanks',     (SELECT count(*) FROM public.question_banks b WHERE public.cbt_is_admin(v_session) OR (public.cbt_is_guru_kelas(v_session) AND (b."TeacherID" = v_session->>'RefID' OR b."ClassLevel" IN (SELECT c."GradeLevel" FROM public.classes c WHERE c."ClassID" = ANY(public.cbt_allowed_classes(v_session))))) OR (NOT public.cbt_is_guru_kelas(v_session) AND b."SubjectID" = ANY(public.cbt_allowed_subjects(v_session)))),
        'totalQuestions', (SELECT count(*) FROM public.questions q LEFT JOIN public.question_banks b ON b."BankID" = q."BankID" WHERE public.cbt_is_admin(v_session) OR (public.cbt_is_guru_kelas(v_session) AND (b."TeacherID" = v_session->>'RefID' OR b."ClassLevel" IN (SELECT c."GradeLevel" FROM public.classes c WHERE c."ClassID" = ANY(public.cbt_allowed_classes(v_session))))) OR (NOT public.cbt_is_guru_kelas(v_session) AND b."SubjectID" = ANY(public.cbt_allowed_subjects(v_session)))),
        'totalExams',     (SELECT count(*) FROM public.exams e WHERE public.cbt_is_admin(v_session) OR (public.cbt_is_guru_kelas(v_session) AND string_to_array(coalesce(e."ClassIDs",''), ',') && public.cbt_allowed_classes(v_session)) OR (NOT public.cbt_is_guru_kelas(v_session) AND e."SubjectID" = ANY(public.cbt_allowed_subjects(v_session)))),
        'activeExams',    (SELECT count(*) FROM public.exams e WHERE e."Status" = 'Aktif' AND (public.cbt_is_admin(v_session) OR (public.cbt_is_guru_kelas(v_session) AND string_to_array(coalesce(e."ClassIDs",''), ',') && public.cbt_allowed_classes(v_session)) OR (NOT public.cbt_is_guru_kelas(v_session) AND e."SubjectID" = ANY(public.cbt_allowed_subjects(v_session)))))
      ),
      'teachers', CASE WHEN public.cbt_is_admin(v_session) THEN coalesce((SELECT jsonb_agg(to_jsonb(t) ORDER BY t."CreatedAt" ASC) FROM public.teachers t WHERE coalesce(t."NIP", '') NOT LIKE 'PROCTOR:%'), '[]'::jsonb) ELSE '[]'::jsonb END,
      'rooms', coalesce((SELECT jsonb_agg(to_jsonb(rm) ORDER BY rm."RoomName" ASC) FROM public.rooms rm), '[]'::jsonb),
      'supervisors', CASE WHEN public.cbt_is_admin(v_session) THEN coalesce((SELECT jsonb_agg(to_jsonb(sp) ORDER BY sp."CreatedAt" ASC) FROM public.supervisors sp), '[]'::jsonb) ELSE '[]'::jsonb END,
      'students', CASE
        WHEN public.cbt_is_admin(v_session) OR public.cbt_is_guru_kelas(v_session) THEN coalesce((
          SELECT jsonb_agg(
            to_jsonb(s) || jsonb_build_object(
              'IsLoggedIn', EXISTS(
                SELECT 1 FROM public.user_sessions us
                JOIN public.users u ON u."UserID" = us."UserID"
                WHERE u."RefID" = s."StudentID" AND u."Role" = 'SISWA' AND us.expires_at > NOW()
              )
            ) ORDER BY s."ClassName", s."FullName"
          ) FROM public.students s
          WHERE public.cbt_is_admin(v_session) OR s."ClassID" = ANY(public.cbt_allowed_classes(v_session))
        ), '[]'::jsonb)
        ELSE '[]'::jsonb
      END,
      'classes',  coalesce((SELECT jsonb_agg(to_jsonb(c) ORDER BY CASE WHEN c."GradeLevel" ~ '^\d{1,4}$' THEN c."GradeLevel"::int END NULLS LAST, c."GradeLevel", c."ClassName") FROM public.classes c WHERE NOT public.cbt_is_guru_kelas(v_session) OR c."ClassID" = ANY(public.cbt_allowed_classes(v_session))), '[]'::jsonb),
      'subjects', coalesce((SELECT jsonb_agg(to_jsonb(s) ORDER BY s."SubjectName") FROM public.subjects s WHERE public.cbt_is_admin(v_session) OR public.cbt_is_guru_kelas(v_session) OR s."SubjectID" = ANY(public.cbt_allowed_subjects(v_session))), '[]'::jsonb),
      'banks',    coalesce((
        SELECT jsonb_agg(
          to_jsonb(b) || jsonb_build_object('QuestionCount', (SELECT count(*) FROM public.questions q WHERE q."BankID" = b."BankID"))
          ORDER BY b."CreatedAt" DESC
        ) FROM public.question_banks b
        WHERE public.cbt_is_admin(v_session)
           OR (public.cbt_is_guru_kelas(v_session) AND (b."TeacherID" = v_session->>'RefID' OR b."ClassLevel" IN (SELECT c."GradeLevel" FROM public.classes c WHERE c."ClassID" = ANY(public.cbt_allowed_classes(v_session)))))
           OR (NOT public.cbt_is_guru_kelas(v_session) AND b."SubjectID" = ANY(public.cbt_allowed_subjects(v_session)))
      ), '[]'::jsonb),
      'exams',    coalesce((
        SELECT jsonb_agg(
          to_jsonb(e) || jsonb_build_object('CompletedCount', (SELECT count(*) FROM public.results r WHERE r."ExamID" = e."ExamID"))
          ORDER BY e."ExamDate" DESC, e."CreatedAt" DESC
        ) FROM public.exams e
        WHERE public.cbt_is_admin(v_session)
           OR (public.cbt_is_guru_kelas(v_session) AND string_to_array(coalesce(e."ClassIDs",''), ',') && public.cbt_allowed_classes(v_session))
           OR (NOT public.cbt_is_guru_kelas(v_session) AND e."SubjectID" = ANY(public.cbt_allowed_subjects(v_session)))
      ), '[]'::jsonb)
    );

  -- ======================== 4. CRUD GURU, MAPEL, KELAS, SISWA ========================
  ELSIF p_action = 'saveTeacher' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id := trim(coalesce(v_arg1->>'TeacherID', ''));
    v_txt := trim(coalesce(v_arg1->>'FullName', ''));
    v_txt2 := trim(coalesce(v_arg1->>'Username', ''));
    IF v_txt = '' OR v_txt2 = '' THEN
      RETURN jsonb_build_object('success', false, 'message', 'Nama lengkap dan username wajib diisi.');
    END IF;

    IF v_id <> '' THEN
      IF EXISTS(SELECT 1 FROM public.users WHERE lower("Username") = lower(v_txt2) AND "RefID" <> v_id) THEN
        RETURN jsonb_build_object('success', false, 'message', 'Username sudah digunakan pengguna lain.');
      END IF;
      UPDATE public.teachers SET "NIP" = coalesce(v_arg1->>'NIP',''), "FullName" = v_txt, "Username" = v_txt2,
        "SubjectIDs" = coalesce(v_arg1->>'SubjectIDs',''),
        "TeacherMode" = CASE WHEN upper(trim(coalesce(v_arg1->>'TeacherMode',''))) = 'GURU_KELAS' THEN 'GURU_KELAS' ELSE 'GURU_MAPEL' END,
        "AssignedClassIDs" = coalesce(v_arg1->>'AssignedClassIDs',''),
        "Phone" = coalesce(v_arg1->>'Phone','')
      WHERE "TeacherID" = v_id;

      IF trim(coalesce(v_arg1->>'Password', '')) <> '' THEN
        UPDATE public.users SET "Username" = v_txt2, "FullName" = v_txt, "PasswordHash" = public.cbt_hash_password(v_arg1->>'Password')
        WHERE "RefID" = v_id AND "Role" = 'GURU';
      ELSE
        UPDATE public.users SET "Username" = v_txt2, "FullName" = v_txt WHERE "RefID" = v_id AND "Role" = 'GURU';
      END IF;
      RETURN jsonb_build_object('success', true, 'message', 'Data guru berhasil diperbarui.');
    ELSE
      IF trim(coalesce(v_arg1->>'Password', '')) = '' THEN
        RETURN jsonb_build_object('success', false, 'message', 'Password wajib diisi untuk guru baru.');
      END IF;
      IF EXISTS(SELECT 1 FROM public.users WHERE lower("Username") = lower(v_txt2)) THEN
        RETURN jsonb_build_object('success', false, 'message', 'Username sudah digunakan.');
      END IF;
      v_id := public.cbt_gen_id('TCH');
      INSERT INTO public.teachers ("TeacherID","NIP","FullName","Username","SubjectIDs","TeacherMode","AssignedClassIDs","Phone")
      VALUES (v_id, coalesce(v_arg1->>'NIP',''), v_txt, v_txt2, coalesce(v_arg1->>'SubjectIDs',''),
        CASE WHEN upper(trim(coalesce(v_arg1->>'TeacherMode',''))) = 'GURU_KELAS' THEN 'GURU_KELAS' ELSE 'GURU_MAPEL' END,
        coalesce(v_arg1->>'AssignedClassIDs',''), coalesce(v_arg1->>'Phone',''));
      INSERT INTO public.users ("UserID","Username","PasswordHash","Role","RefID","FullName","IsActive")
      VALUES (public.cbt_gen_id('USR'), v_txt2, public.cbt_hash_password(v_arg1->>'Password'), 'GURU', v_id, v_txt, 'TRUE');
      RETURN jsonb_build_object('success', true, 'message', 'Data guru baru berhasil ditambahkan.');
    END IF;

  ELSIF p_action = 'deleteTeacher' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id := coalesce(p_args->>1, '');
    IF v_session->>'RefID' = v_id THEN
      RETURN jsonb_build_object('success', false, 'message', 'Tidak dapat menghapus akun sendiri.');
    END IF;
    DELETE FROM public.teachers WHERE "TeacherID" = v_id;
    DELETE FROM public.users WHERE "RefID" = v_id AND "Role" = 'GURU';
    RETURN jsonb_build_object('success', true, 'message', 'Data guru berhasil dihapus.');

  ELSIF p_action = 'saveSubject' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id := trim(coalesce(v_arg1->>'SubjectID', ''));
    v_txt := upper(trim(coalesce(v_arg1->>'SubjectCode', '')));
    v_txt2 := trim(coalesce(v_arg1->>'SubjectName', ''));
    IF v_txt = '' OR v_txt2 = '' THEN RETURN jsonb_build_object('success', false, 'message', 'Kode dan Nama Mapel wajib diisi.'); END IF;
    IF v_id <> '' THEN
      UPDATE public.subjects SET "SubjectCode" = v_txt, "SubjectName" = v_txt2 WHERE "SubjectID" = v_id;
      RETURN jsonb_build_object('success', true, 'message', 'Mata pelajaran berhasil diperbarui.');
    ELSE
      INSERT INTO public.subjects ("SubjectID","SubjectCode","SubjectName") VALUES (public.cbt_gen_id('SUB'), v_txt, v_txt2);
      RETURN jsonb_build_object('success', true, 'message', 'Mata pelajaran berhasil ditambahkan.');
    END IF;

  ELSIF p_action = 'deleteSubject' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    DELETE FROM public.subjects WHERE "SubjectID" = coalesce(p_args->>1, '');
    RETURN jsonb_build_object('success', true, 'message', 'Mata pelajaran berhasil dihapus.');

  ELSIF p_action = 'saveClass' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id := trim(coalesce(v_arg1->>'ClassID', ''));
    v_txt := trim(coalesce(v_arg1->>'ClassName', ''));
    v_txt2 := trim(coalesce(v_arg1->>'GradeLevel', ''));
    IF v_txt = '' OR v_txt2 = '' THEN RETURN jsonb_build_object('success', false, 'message', 'Nama kelas dan tingkat wajib diisi.'); END IF;
    IF v_id <> '' THEN
      UPDATE public.classes SET "ClassName" = v_txt, "GradeLevel" = v_txt2, "Major" = trim(coalesce(v_arg1->>'Major', '')) WHERE "ClassID" = v_id;
      RETURN jsonb_build_object('success', true, 'message', 'Data kelas berhasil diperbarui.');
    ELSE
      INSERT INTO public.classes ("ClassID","ClassName","GradeLevel","Major") VALUES (public.cbt_gen_id('CLS'), v_txt, v_txt2, trim(coalesce(v_arg1->>'Major', '')));
      RETURN jsonb_build_object('success', true, 'message', 'Data kelas berhasil ditambahkan.');
    END IF;

  ELSIF p_action = 'deleteClass' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    DELETE FROM public.classes WHERE "ClassID" = coalesce(p_args->>1, '');
    RETURN jsonb_build_object('success', true, 'message', 'Data kelas berhasil dihapus.');

  ELSIF p_action = 'saveStudent' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id := trim(coalesce(v_arg1->>'StudentID', ''));
    v_txt := trim(coalesce(v_arg1->>'NIS', ''));
    v_txt2 := trim(coalesce(v_arg1->>'FullName', ''));
    v_id2 := trim(coalesce(v_arg1->>'ClassID', ''));
    IF v_txt = '' OR v_txt2 = '' OR v_id2 = '' THEN
      RETURN jsonb_build_object('success', false, 'message', 'NIS, Nama Siswa, dan Kelas wajib diisi.');
    END IF;

    IF v_id <> '' THEN
      UPDATE public.students SET "NIS" = v_txt, "NISN" = coalesce(v_arg1->>'NISN',''), "FullName" = v_txt2,
        "ClassID" = v_id2, "ClassName" = coalesce((SELECT "ClassName" FROM public.classes WHERE "ClassID" = v_id2 LIMIT 1), ''),
        "Username" = coalesce(NULLIF(trim(v_arg1->>'Username'), ''), v_txt),
        "PlainPassword" = CASE WHEN trim(coalesce(v_arg1->>'Password', '')) <> '' THEN trim(v_arg1->>'Password') ELSE "PlainPassword" END
      WHERE "StudentID" = v_id;

      IF trim(coalesce(v_arg1->>'Password', '')) <> '' THEN
        UPDATE public.users SET "Username" = coalesce(NULLIF(trim(v_arg1->>'Username'), ''), v_txt),
          "FullName" = v_txt2, "PasswordHash" = public.cbt_hash_password(v_arg1->>'Password')
        WHERE "RefID" = v_id AND "Role" = 'SISWA';
      ELSE
        UPDATE public.users SET "Username" = coalesce(NULLIF(trim(v_arg1->>'Username'), ''), v_txt), "FullName" = v_txt2
        WHERE "RefID" = v_id AND "Role" = 'SISWA';
      END IF;
      PERFORM public.cbt_set_student_access(v_id, v_arg1);
      IF v_arg1 ? 'ExamIDs' THEN PERFORM public.cbt_set_student_packages(v_id, 'SET', v_arg1->'ExamIDs'); END IF;
      RETURN jsonb_build_object('success', true, 'message', 'Data siswa berhasil diperbarui.');
    ELSE
      v_id := public.cbt_gen_id('STD');
      INSERT INTO public.students ("StudentID","NIS","NISN","FullName","ClassID","ClassName","Username","PlainPassword")
      VALUES (v_id, v_txt, coalesce(v_arg1->>'NISN',''), v_txt2, v_id2,
        coalesce((SELECT "ClassName" FROM public.classes WHERE "ClassID" = v_id2 LIMIT 1), ''),
        coalesce(NULLIF(trim(v_arg1->>'Username'), ''), v_txt),
        coalesce(NULLIF(trim(v_arg1->>'Password'), ''), v_txt));
      INSERT INTO public.users ("UserID","Username","PasswordHash","Role","RefID","FullName","IsActive")
      VALUES (public.cbt_gen_id('USR'), coalesce(NULLIF(trim(v_arg1->>'Username'), ''), v_txt),
        public.cbt_hash_password(coalesce(NULLIF(trim(v_arg1->>'Password'), ''), v_txt)), 'SISWA', v_id, v_txt2, 'TRUE');
      PERFORM public.cbt_set_student_access(v_id, v_arg1);
      IF v_arg1 ? 'ExamIDs' THEN PERFORM public.cbt_set_student_packages(v_id, 'SET', v_arg1->'ExamIDs'); END IF;
      RETURN jsonb_build_object('success', true, 'message', 'Siswa baru berhasil ditambahkan.');
    END IF;

  ELSIF p_action = 'setStudentAccess' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_cnt := 0;
    FOR v_id IN SELECT s."StudentID" FROM public.students s
      WHERE s."StudentID" IN (SELECT jsonb_array_elements_text(coalesce(v_arg1->'StudentIDs', '[]'::jsonb))) LOOP
      PERFORM public.cbt_set_student_access(v_id, v_arg1);
      v_cnt := v_cnt + 1;
    END LOOP;
    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'SET_ACCESS',
      'Masa aktif ' || v_cnt || ' siswa: ' || concat_ws(' ', v_arg1->>'AccessMode', v_arg1->>'AccessDays', v_arg1->>'AccessUntil'));
    RETURN jsonb_build_object('success', true, 'message', 'Masa aktif ' || v_cnt || ' siswa berhasil diatur.');

  ELSIF p_action = 'setStudentPackages' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_cnt := 0;
    FOR v_id IN SELECT s."StudentID" FROM public.students s
      WHERE s."StudentID" IN (SELECT jsonb_array_elements_text(coalesce(v_arg1->'StudentIDs', '[]'::jsonb))) LOOP
      PERFORM public.cbt_set_student_packages(v_id, v_arg1->>'Mode', v_arg1->'ExamIDs');
      v_cnt := v_cnt + 1;
    END LOOP;
    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'SET_PACKAGES',
      'Paket soal ' || v_cnt || ' siswa: ' || coalesce(v_arg1->>'Mode', '') || ' ' || coalesce(v_arg1->>'ExamIDs', ''));
    RETURN jsonb_build_object('success', true, 'message', 'Paket soal ' || v_cnt || ' siswa berhasil diatur.');

  ELSIF p_action = 'createUploadTicket' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_txt := lower(coalesce(v_arg1->>'Ext', ''));
    IF v_txt NOT IN ('png', 'jpg', 'gif', 'webp') THEN
      RETURN jsonb_build_object('success', false, 'message', 'Jenis gambar tidak didukung.');
    END IF;
    DELETE FROM public.cbt_izin_unggah WHERE berlaku_sampai < now();
    v_id := left(regexp_replace(coalesce(v_arg1->>'Prefix', ''), '[^A-Za-z0-9_]', '', 'g'), 30)
      || replace(gen_random_uuid()::text, '-', '') || '.' || v_txt;
    INSERT INTO public.cbt_izin_unggah (nama, berlaku_sampai) VALUES (v_id, now() + interval '10 minutes');
    RETURN jsonb_build_object('success', true, 'fileName', v_id);

  ELSIF p_action = 'deleteStudent' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id := coalesce(p_args->>1, '');
    DELETE FROM public.students WHERE "StudentID" = v_id;
    DELETE FROM public.users WHERE "RefID" = v_id AND "Role" = 'SISWA';
    RETURN jsonb_build_object('success', true, 'message', 'Data siswa berhasil dihapus.');

  ELSIF p_action = 'importStudentsBatch' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_cnt := 0; v_cnt2 := 0;
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_arg1, '[]'::jsonb)) LOOP
      v_txt  := trim(coalesce(v_elem->>'NIS', v_elem->>'nis', ''));
      v_txt2 := trim(coalesce(v_elem->>'Nama', v_elem->>'FullName', v_elem->>'nama', ''));
      v_id2  := trim(coalesce(v_elem->>'Kelas', v_elem->>'ClassName', v_elem->>'kelas', ''));
      IF v_txt = '' OR v_txt2 = '' OR v_id2 = '' THEN v_cnt2 := v_cnt2 + 1; CONTINUE; END IF;

      SELECT "ClassID" INTO v_id FROM public.classes WHERE lower("ClassName") = lower(v_id2) LIMIT 1;
      IF v_id IS NULL THEN
        v_id := public.cbt_gen_id('CLS');
        INSERT INTO public.classes ("ClassID","ClassName","GradeLevel")
        VALUES (v_id, v_id2, coalesce(substring(v_id2 from '^(?:[Kk][Ee][Ll][Aa][Ss]\s*)?(\d{1,2})(?!\d)'), v_id2));
      END IF;

      BEGIN
        v_id2 := public.cbt_gen_id('STD');
        INSERT INTO public.students ("StudentID","NIS","NISN","FullName","ClassID","ClassName","Username","PlainPassword")
        VALUES (v_id2, v_txt, trim(coalesce(v_elem->>'NISN', v_elem->>'nisn', '')), v_txt2, v_id,
          (SELECT "ClassName" FROM public.classes WHERE "ClassID" = v_id LIMIT 1),
          coalesce(NULLIF(trim(coalesce(v_elem->>'Username', v_elem->>'username', '')), ''), v_txt),
          coalesce(NULLIF(trim(coalesce(v_elem->>'Password', v_elem->>'password', '')), ''), v_txt));

        INSERT INTO public.users ("UserID","Username","PasswordHash","Role","RefID","FullName","IsActive")
        VALUES (public.cbt_gen_id('USR'),
          coalesce(NULLIF(trim(coalesce(v_elem->>'Username', v_elem->>'username', '')), ''), v_txt),
          public.cbt_hash_password(coalesce(NULLIF(trim(coalesce(v_elem->>'Password', v_elem->>'password', '')), ''), v_txt)),
          'SISWA', v_id2, v_txt2, 'TRUE');
        IF coalesce(trim(v_elem->>'MasaAktifHari'), '') NOT IN ('', '0') THEN
          PERFORM public.cbt_set_student_access(v_id2, jsonb_build_object('AccessMode', 'DAYS', 'AccessDays', trim(v_elem->>'MasaAktifHari')));
        END IF;
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN
        v_cnt2 := v_cnt2 + 1;
      END;
    END LOOP;
    RETURN jsonb_build_object('success', true, 'importedCount', v_cnt, 'skippedCount', v_cnt2,
      'message', 'Berhasil mengimpor ' || v_cnt || ' siswa (' || v_cnt2 || ' duplikat/tidak lengkap dilewati).');

  -- ======================== 5. BANK SOAL & BUTIR SOAL ========================
  ELSIF p_action = 'saveQuestionBank' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id := trim(coalesce(v_arg1->>'BankID', ''));
    v_txt := trim(coalesce(v_arg1->>'BankTitle', ''));
    v_id2 := trim(coalesce(v_arg1->>'SubjectID', ''));
    IF v_txt = '' OR v_id2 = '' THEN RETURN jsonb_build_object('success', false, 'message', 'Judul Bank Soal dan Mapel wajib diisi.'); END IF;
    PERFORM public.cbt_assert_subject_allowed(v_session, v_id2);

    IF v_id <> '' THEN
      UPDATE public.question_banks SET
        "BankTitle" = v_txt,
        "TeacherID" = coalesce(NULLIF(trim(v_arg1->>'TeacherID'), ''), v_session->>'RefID'),
        "TeacherName" = coalesce((SELECT "FullName" FROM public.teachers WHERE "TeacherID" = coalesce(NULLIF(trim(v_arg1->>'TeacherID'), ''), v_session->>'RefID') LIMIT 1), v_session->>'FullName'),
        "SubjectID" = v_id2,
        "SubjectName" = coalesce((SELECT "SubjectName" FROM public.subjects WHERE "SubjectID" = v_id2 LIMIT 1), ''),
        "ClassLevel" = coalesce(v_arg1->>'ClassLevel', '7'),
        "Topic" = coalesce(v_arg1->>'Topic', ''),
        "LearningObjective" = coalesce(v_arg1->>'LearningObjective', '')
      WHERE "BankID" = v_id;
      RETURN jsonb_build_object('success', true, 'message', 'Bank soal berhasil diperbarui.');
    ELSE
      v_id := public.cbt_gen_id('BNK');
      INSERT INTO public.question_banks ("BankID","BankTitle","TeacherID","TeacherName","SubjectID","SubjectName","ClassLevel","Topic","LearningObjective")
      VALUES (v_id, v_txt,
        coalesce(NULLIF(trim(v_arg1->>'TeacherID'), ''), v_session->>'RefID'),
        coalesce((SELECT "FullName" FROM public.teachers WHERE "TeacherID" = coalesce(NULLIF(trim(v_arg1->>'TeacherID'), ''), v_session->>'RefID') LIMIT 1), v_session->>'FullName'),
        v_id2,
        coalesce((SELECT "SubjectName" FROM public.subjects WHERE "SubjectID" = v_id2 LIMIT 1), ''),
        coalesce(v_arg1->>'ClassLevel', '7'), coalesce(v_arg1->>'Topic', ''), coalesce(v_arg1->>'LearningObjective', ''));
      RETURN jsonb_build_object('success', true, 'BankID', v_id, 'message', 'Bank soal baru berhasil dibuat.');
    END IF;

  ELSIF p_action = 'deleteQuestionBank' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id := coalesce(p_args->>1, '');
    DELETE FROM public.question_options WHERE "QuestionID" IN (SELECT "QuestionID" FROM public.questions WHERE "BankID" = v_id);
    DELETE FROM public.questions WHERE "BankID" = v_id;
    DELETE FROM public.question_banks WHERE "BankID" = v_id;
    RETURN jsonb_build_object('success', true, 'message', 'Bank soal beserta seluruh soalnya berhasil dihapus.');

  ELSIF p_action = 'getQuestionsByFilter' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    SELECT coalesce(jsonb_agg(
      to_jsonb(q) || jsonb_build_object(
        'BankTitle', coalesce(b."BankTitle", '-'),
        'SubjectName', coalesce(b."SubjectName", '-'),
        'ClassLevel', coalesce(b."ClassLevel", '-'),
        'Topic', coalesce(b."Topic", '-'),
        'AnswerKey', CASE WHEN q."AnswerKeyJSON" ~ '^[\[\{"].*' THEN q."AnswerKeyJSON"::jsonb ELSE to_jsonb(q."AnswerKeyJSON") END,
        'Options', coalesce((SELECT jsonb_agg(to_jsonb(o) ORDER BY o."OptionLabel") FROM public.question_options o WHERE o."QuestionID" = q."QuestionID"), '[]'::jsonb)
      ) ORDER BY q."CreatedAt" ASC
    ), '[]'::jsonb) INTO v_arr
    FROM public.questions q
    LEFT JOIN public.question_banks b ON b."BankID" = q."BankID"
    WHERE (public.cbt_is_admin(v_session) OR (public.cbt_is_guru_kelas(v_session) AND (b."TeacherID" = v_session->>'RefID' OR b."ClassLevel" IN (SELECT c."GradeLevel" FROM public.classes c WHERE c."ClassID" = ANY(public.cbt_allowed_classes(v_session))))) OR (NOT public.cbt_is_guru_kelas(v_session) AND b."SubjectID" = ANY(public.cbt_allowed_subjects(v_session))))
      AND (coalesce(v_arg1->>'BankID', '') = '' OR q."BankID" = v_arg1->>'BankID')
      AND (coalesce(v_arg1->>'SubjectID', '') = '' OR b."SubjectID" = v_arg1->>'SubjectID')
      AND (coalesce(v_arg1->>'ClassLevel', '') = '' OR b."ClassLevel" = v_arg1->>'ClassLevel')
      AND (coalesce(v_arg1->>'QuestionType', '') = '' OR q."QuestionType" = v_arg1->>'QuestionType')
      AND (coalesce(v_arg1->>'Topic', '') = '' OR lower(coalesce(b."Topic", '')) LIKE '%' || lower(v_arg1->>'Topic') || '%');
    RETURN jsonb_build_object('success', true, 'questions', v_arr);

  ELSIF p_action = 'saveQuestionItem' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id   := trim(coalesce(v_arg1->>'QuestionID', ''));
    v_id2  := trim(coalesce(v_arg1->>'BankID', ''));
    v_txt  := trim(coalesce(v_arg1->>'QuestionType', ''));
    v_txt2 := trim(coalesce(v_arg1->>'QuestionText', ''));
    IF v_id2 = '' OR v_txt = '' OR v_txt2 = '' THEN
      RETURN jsonb_build_object('success', false, 'message', 'Bank Soal, Jenis Soal, dan Teks Soal wajib diisi.');
    END IF;

    IF v_txt NOT IN ('PG', 'PGK', 'MENJODOHKAN', 'BENAR_SALAH', 'ISIAN', 'ESSAY') THEN
      RETURN jsonb_build_object('success', false, 'message', 'Jenis soal tidak dikenal.');
    END IF;

    v_arr := coalesce(v_arg1->'Options', '[]'::jsonb);
    v_obj := 'null'::jsonb;

    -- v6.1: Benar/Salah - baris pernyataan kosong dibuang sebelum dinilai
    IF v_txt = 'BENAR_SALAH' THEN
      SELECT coalesce(jsonb_agg(el), '[]'::jsonb) INTO v_arr
      FROM jsonb_array_elements(v_arr) el
      WHERE NOT (public.cbt_is_blank(el->>'OptionText') AND coalesce(el->>'OptionImageURL', '') = '');
      IF jsonb_array_length(v_arr) < 1 THEN
        RETURN jsonb_build_object('success', false, 'message', 'Isi minimal 1 pernyataan Benar/Salah.');
      END IF;
    END IF;

    IF v_txt NOT IN ('ESSAY', 'ISIAN') AND (jsonb_typeof(v_arr) <> 'array' OR jsonb_array_length(v_arr) = 0) THEN
      RETURN jsonb_build_object('success', false, 'message', 'Daftar opsi jawaban tidak boleh kosong. Penyimpanan dibatalkan agar opsi lama tetap aman.');
    END IF;

    IF v_txt = 'PG' THEN
      IF jsonb_array_length(v_arr) < 4 THEN
        RETURN jsonb_build_object('success', false, 'message', 'Soal PG minimal memiliki 4 opsi jawaban (A-D).');
      END IF;
      SELECT to_jsonb(upper(trim(coalesce(el->>'OptionLabel', '')))) INTO v_obj
      FROM jsonb_array_elements(v_arr) el WHERE public.cbt_is_true(el->>'IsCorrect') LIMIT 1;
      IF v_obj IS NULL THEN RETURN jsonb_build_object('success', false, 'message', 'Pilih 1 kunci jawaban benar untuk soal PG.'); END IF;
    ELSIF v_txt = 'PGK' THEN
      SELECT coalesce(jsonb_agg(upper(trim(el->>'OptionLabel'))), '[]'::jsonb) INTO v_obj
      FROM jsonb_array_elements(v_arr) el WHERE public.cbt_is_true(el->>'IsCorrect');
      IF jsonb_array_length(v_obj) = 0 THEN RETURN jsonb_build_object('success', false, 'message', 'Pilih minimal 1 kunci benar untuk PGK.'); END IF;
    ELSIF v_txt = 'MENJODOHKAN' THEN
      -- v6.1: baris dengan sisi kiri kosong tetapi pasangan terisi = jawaban pengecoh (tidak ikut dinilai)
      SELECT coalesce(jsonb_object_agg(coalesce(el->>'OptionLabel', '1'), coalesce(el->>'PairText', '')), '{}'::jsonb) INTO v_obj
      FROM jsonb_array_elements(v_arr) el
      WHERE NOT (public.cbt_is_blank(el->>'OptionText') AND coalesce(el->>'OptionImageURL', '') = '');
    ELSIF v_txt = 'BENAR_SALAH' THEN
      SELECT coalesce(jsonb_object_agg(
        coalesce(el->>'OptionLabel', '1'),
        CASE WHEN upper(coalesce(el->>'PairText', '')) IN ('SALAH','S','FALSE') THEN 'SALAH' ELSE 'BENAR' END
      ), '{}'::jsonb) INTO v_obj FROM jsonb_array_elements(v_arr) el;
    ELSIF v_txt = 'ISIAN' THEN
      -- Kunci isian: daftar jawaban yang diterima
      SELECT coalesce(jsonb_agg(k ORDER BY n), '[]'::jsonb) INTO v_obj FROM (
        SELECT trim(val) AS k, min(ord) AS n
        FROM jsonb_array_elements_text(CASE WHEN jsonb_typeof(v_arg1->'AnswerKeys') = 'array' THEN v_arg1->'AnswerKeys' ELSE '[]'::jsonb END) WITH ORDINALITY AS t(val, ord)
        WHERE public.cbt_teks_isian(val) <> '' GROUP BY trim(val)
      ) x;
      IF jsonb_array_length(v_obj) = 0 THEN RETURN jsonb_build_object('success', false, 'message', 'Isi minimal 1 kunci jawaban untuk soal isian singkat.'); END IF;
      IF jsonb_array_length(v_obj) > 20 OR EXISTS (SELECT 1 FROM jsonb_array_elements_text(v_obj) val WHERE length(val) > 100) THEN
        RETURN jsonb_build_object('success', false, 'message', 'Kunci isian singkat paling banyak 20 jawaban, masing-masing 100 karakter.');
      END IF;
      v_arr := '[]'::jsonb;
    ELSIF v_txt = 'ESSAY' THEN
      v_obj := to_jsonb('KOREKSI_MANUAL'::text);
      v_arr := '[]'::jsonb;
    END IF;

    IF v_id <> '' THEN
      UPDATE public.questions SET "BankID" = v_id2, "QuestionType" = v_txt, "QuestionText" = v_txt2,
        "QuestionImageURL" = coalesce(v_arg1->>'QuestionImageURL', ''),
        "ImagePosition" = CASE WHEN lower(coalesce(v_arg1->>'ImagePosition', 'bottom')) IN ('bottom','top','left','right') THEN lower(v_arg1->>'ImagePosition') ELSE 'bottom' END,
        "StimulusText" = coalesce(v_arg1->>'StimulusText', ''),
        "StimulusImageURL" = coalesce(v_arg1->>'StimulusImageURL', ''),
        "Difficulty" = coalesce(v_arg1->>'Difficulty', 'Sedang'),
        "Weight" = coalesce((v_arg1->>'Weight')::double precision, 1),
        "AnswerKeyJSON" = v_obj::text,
        "ScoringMode" = coalesce(v_arg1->>'ScoringMode', 'PARTIAL'),
        "Discussion" = coalesce(v_arg1->>'Discussion', ''),
        "UpdatedAt" = NOW()
      WHERE "QuestionID" = v_id;
      DELETE FROM public.question_options WHERE "QuestionID" = v_id;
    ELSE
      v_id := public.cbt_gen_id('QST');
      INSERT INTO public.questions ("QuestionID","BankID","QuestionType","QuestionText","QuestionImageURL","ImagePosition","StimulusText","StimulusImageURL","Difficulty","Weight","AnswerKeyJSON","ScoringMode","Discussion")
      VALUES (v_id, v_id2, v_txt, v_txt2, coalesce(v_arg1->>'QuestionImageURL', ''),
        CASE WHEN lower(coalesce(v_arg1->>'ImagePosition', 'bottom')) IN ('bottom','top','left','right') THEN lower(v_arg1->>'ImagePosition') ELSE 'bottom' END,
        coalesce(v_arg1->>'StimulusText', ''), coalesce(v_arg1->>'StimulusImageURL', ''),
        coalesce(v_arg1->>'Difficulty', 'Sedang'), coalesce((v_arg1->>'Weight')::double precision, 1),
        v_obj::text, coalesce(v_arg1->>'ScoringMode', 'PARTIAL'), coalesce(v_arg1->>'Discussion', ''));
    END IF;

    v_idx := 0;
    FOR v_elem IN SELECT * FROM jsonb_array_elements(v_arr) LOOP
      v_idx := v_idx + 1;
      INSERT INTO public.question_options ("OptionID","QuestionID","OptionLabel","OptionText","OptionImageURL","PairText","IsCorrect")
      VALUES (
        public.cbt_gen_id('OPT'), v_id,
        coalesce(NULLIF(trim(v_elem->>'OptionLabel'), ''), CASE WHEN v_txt IN ('PG','PGK') THEN chr(64 + v_idx) ELSE v_idx::text END),
        coalesce(v_elem->>'OptionText', ''),
        coalesce(v_elem->>'OptionImageURL', ''),
        coalesce(v_elem->>'PairText', ''),
        CASE WHEN public.cbt_is_true(v_elem->>'IsCorrect') THEN 'TRUE' ELSE 'FALSE' END
      );
    END LOOP;
    RETURN jsonb_build_object('success', true, 'QuestionID', v_id, 'message', 'Butir soal berhasil disimpan.');

  ELSIF p_action = 'deleteQuestionItem' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id := coalesce(p_args->>1, '');
    DELETE FROM public.question_options WHERE "QuestionID" = v_id;
    DELETE FROM public.questions WHERE "QuestionID" = v_id;
    RETURN jsonb_build_object('success', true, 'message', 'Butir soal berhasil dihapus.');

  ELSIF p_action = 'moveQuestionToBank' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    UPDATE public.questions SET "BankID" = coalesce(p_args->>2, ''), "UpdatedAt" = NOW() WHERE "QuestionID" = coalesce(p_args->>1, '');
    RETURN jsonb_build_object('success', true, 'message', 'Soal berhasil dipindahkan ke bank soal tujuan.');

  ELSIF p_action = 'commitWordImportQuestions' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id2 := coalesce(p_args->>1, '');
    v_cnt := 0;
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_arg2, '[]'::jsonb)) LOOP
      v_res := public.cbt_api('saveQuestionItem', jsonb_build_array(v_token, v_elem || jsonb_build_object('BankID', v_id2)));
      IF (v_res->>'success')::boolean THEN v_cnt := v_cnt + 1; END IF;
    END LOOP;
    RETURN jsonb_build_object('success', true, 'savedCount', v_cnt, 'message', 'Berhasil mengimpor ' || v_cnt || ' butir soal ke Bank Soal!');

  -- ======================== 6. MANAJEMEN UJIAN ========================
  ELSIF p_action = 'saveExam' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id := trim(coalesce(v_arg1->>'ExamID', ''));
    v_id2 := trim(coalesce(v_arg1->>'BankID', ''));
    IF jsonb_typeof(v_arg1->'Sections') = 'array' THEN v_sections := v_arg1->'Sections'; END IF;
    IF v_id <> '' THEN
      SELECT * INTO v_exam FROM public.exams WHERE "ExamID" = v_id FOR UPDATE;
      IF NOT FOUND THEN RETURN jsonb_build_object('success', false, 'message', 'Ujian tidak ditemukan.'); END IF;
    END IF;
    IF jsonb_array_length(v_sections) > 0 OR coalesce(v_exam."SectionsJSON", '') <> '' THEN
      PERFORM public.cbt_require_admin(v_session);
    END IF;
    IF jsonb_array_length(v_sections) > 0 THEN v_id2 := ''; END IF;
    IF trim(coalesce(v_arg1->>'ExamTitle','')) = '' OR (v_id2 = '' AND jsonb_array_length(v_sections) = 0) THEN
      RETURN jsonb_build_object('success', false, 'message', 'Nama Ujian dan Bank Soal wajib diisi.');
    END IF;
    IF trim(coalesce(v_arg1->>'ManualExamURL', '')) <> '' AND trim(v_arg1->>'ManualExamURL') !~* '^https?://' THEN
      RETURN jsonb_build_object('success', false, 'message', 'Link ujian harus menggunakan alamat http:// atau https://.');
    END IF;

    -- Pastikan opsi soal lengkap sebelum membuat snapshot ujian
    PERFORM public.cbt_auto_heal_missing_options();

    -- Setelah ada peserta, susunan soal dikunci. Menyimpan ulang hanya memperbarui isi soal yang sama (misalnya kunci yang salah).
    v_tetap := v_id <> '' AND EXISTS (SELECT 1 FROM public.exam_participants WHERE "ExamID" = v_id);

    IF jsonb_array_length(v_sections) > 0 THEN
      v_sections := public.cbt_rapikan_subtes(v_sections);
      IF v_tetap AND (SELECT jsonb_agg(jsonb_build_array(el->'BankID', el->'Count') ORDER BY n) FROM jsonb_array_elements(v_sections) WITH ORDINALITY t(el, n))
         IS DISTINCT FROM (SELECT jsonb_agg(jsonb_build_array(el->'BankID', el->'Count') ORDER BY n)
                           FROM jsonb_array_elements(coalesce(nullif(v_exam."SectionsJSON", ''), '[]')::jsonb) WITH ORDINALITY t(el, n)) THEN
        RETURN jsonb_build_object('success', false, 'message', 'Ujian ini sudah dikerjakan peserta, jadi naskah dan jumlah soalnya tidak bisa diubah. Durasi dan jadwal masih bisa. Untuk susunan soal lain, buat ujian baru.');
      END IF;
      v_arr := '[]'::jsonb;
      FOR v_elem, v_idx IN SELECT el, n FROM jsonb_array_elements(v_sections) WITH ORDINALITY t(el, n) ORDER BY n LOOP
        v_res := public.cbt_api('getQuestionsByFilter', jsonb_build_array(v_token, jsonb_build_object('BankID', v_elem->>'BankID')));
        v_obj := coalesce(v_res->'questions', '[]'::jsonb);
        IF NOT v_tetap THEN
          IF jsonb_array_length(v_obj) < (v_elem->>'Count')::int THEN
            RETURN jsonb_build_object('success', false, 'message', 'Naskah untuk ' || (v_elem->>'SubjectName') || ' baru berisi ' || jsonb_array_length(v_obj) || ' soal, sedangkan yang diminta ' || (v_elem->>'Count') || '.');
          END IF;
          SELECT jsonb_agg(el ORDER BY n) INTO v_obj FROM (
            SELECT el, n FROM jsonb_array_elements(v_obj) WITH ORDINALITY t(el, n) ORDER BY random() LIMIT (v_elem->>'Count')::int
          ) pilih;
        END IF;
        SELECT v_arr || coalesce(jsonb_agg(el || jsonb_build_object('SectionNumber', v_idx) ORDER BY n), '[]'::jsonb) INTO v_arr
        FROM jsonb_array_elements(v_obj) WITH ORDINALITY t(el, n);
      END LOOP;
    ELSE
    IF coalesce(v_exam."SectionsJSON", '') <> '' AND v_tetap THEN
      RETURN jsonb_build_object('success', false, 'message', 'Ujian bersubtes yang sudah dikerjakan peserta tidak bisa diubah menjadi ujian biasa. Buat ujian baru.');
    END IF;
    v_tetap := v_tetap AND coalesce(v_arg1->>'SelectionMethod', 'RANDOM') <> 'MANUAL' AND v_exam."SelectionMethod" IS DISTINCT FROM 'MANUAL'
      AND v_exam."BankID" = v_id2 AND v_exam."QuestionCount" = coalesce((v_arg1->>'QuestionCount')::int, 20);
    -- Ambil daftar soal bank
    v_res := public.cbt_api('getQuestionsByFilter', jsonb_build_array(v_token, jsonb_build_object('BankID', v_id2)));
    v_arr := coalesce(v_res->'questions', '[]'::jsonb);
    IF jsonb_array_length(v_arr) = 0 THEN
      RETURN jsonb_build_object('success', false, 'message', 'Bank soal yang dipilih masih kosong.');
    END IF;

    IF coalesce(v_arg1->>'SelectionMethod', 'RANDOM') = 'MANUAL' THEN
      SELECT coalesce(jsonb_agg(el), '[]'::jsonb) INTO v_arr
      FROM jsonb_array_elements(v_arr) el
      WHERE (el->>'QuestionID') IN (SELECT value FROM jsonb_array_elements_text(coalesce(v_arg1->'SelectedQuestionIDs', '[]'::jsonb)));
    ELSIF NOT v_tetap THEN
      SELECT coalesce(jsonb_agg(el), '[]'::jsonb) INTO v_arr FROM (
        SELECT el FROM jsonb_array_elements(v_arr) el ORDER BY random() LIMIT GREATEST(1, coalesce((v_arg1->>'QuestionCount')::int, 20))
      ) sub;
    END IF;
    END IF;

    v_txt := CASE WHEN jsonb_typeof(v_arg1->'ClassIDs') = 'array'
      THEN (SELECT string_agg(val, ',') FROM jsonb_array_elements_text(v_arg1->'ClassIDs') val)
      ELSE coalesce(v_arg1->>'ClassIDs', '') END;
    v_txt2 := CASE WHEN jsonb_typeof(v_arg1->'ExcludedStudentIDs') = 'array'
      THEN coalesce((SELECT string_agg(val, ',') FROM jsonb_array_elements_text(v_arg1->'ExcludedStudentIDs') val), '')
      ELSE trim(coalesce(v_arg1->>'ExcludedStudentIDs', '')) END;

    IF v_id <> '' THEN
      UPDATE public.exams SET
        "ExamTitle" = trim(v_arg1->>'ExamTitle'),
        "SubjectID" = v_arg1->>'SubjectID',
        "SubjectName" = coalesce((SELECT "SubjectName" FROM public.subjects WHERE "SubjectID" = v_arg1->>'SubjectID' LIMIT 1), ''),
        "ClassIDs" = v_txt,
        "ExcludedStudentIDs" = v_txt2,
        "ExamDate" = v_arg1->>'ExamDate',
        "StartTime" = left(v_arg1->>'StartTime', 5),
        "EndTime" = left(v_arg1->>'EndTime', 5),
        "DurationMinutes" = coalesce((v_arg1->>'DurationMinutes')::int, 60),
        "QuestionCount" = jsonb_array_length(v_arr),
        "BankID" = v_id2,
        "SelectionMethod" = coalesce(v_arg1->>'SelectionMethod', 'RANDOM'),
        "RandomizeQuestions" = CASE WHEN public.cbt_is_true(v_arg1->>'RandomizeQuestions') THEN 'TRUE' ELSE 'FALSE' END,
        "RandomizeOptions"   = CASE WHEN public.cbt_is_true(v_arg1->>'RandomizeOptions') THEN 'TRUE' ELSE 'FALSE' END,
        "MaxAttempts" = coalesce((v_arg1->>'MaxAttempts')::int, 1),
        "MaxCheatViolations" = GREATEST(0, coalesce((v_arg1->>'MaxCheatViolations')::int, 0)),
        "RequireCamera" = CASE WHEN public.cbt_is_true(v_arg1->>'RequireCamera') THEN 'TRUE' ELSE 'FALSE' END,
        "MinSubmitMinutes" = GREATEST(0, coalesce((v_arg1->>'MinSubmitMinutes')::int, 0)),
        "ManualExamURL" = trim(coalesce(v_arg1->>'ManualExamURL', '')),
        "MaxNonEssayScore" = CASE WHEN coalesce((v_arg1->>'MaxNonEssayScore')::double precision, 100) > 0 AND coalesce((v_arg1->>'MaxNonEssayScore')::double precision, 100) <= 100 THEN coalesce((v_arg1->>'MaxNonEssayScore')::double precision, 100) ELSE 100 END,
        "Token" = upper(trim(coalesce(v_arg1->>'Token', ''))),
        "ShowScore"      = CASE WHEN public.cbt_is_true(v_arg1->>'ShowScore') THEN 'TRUE' ELSE 'FALSE' END,
        "ShowDiscussion" = CASE WHEN public.cbt_is_true(v_arg1->>'ShowDiscussion') THEN 'TRUE' ELSE 'FALSE' END,
        "KKM" = coalesce((v_arg1->>'KKM')::double precision, 75),
        "Status" = coalesce(v_arg1->>'Status', 'Draft')
      WHERE "ExamID" = v_id;
      IF NOT v_tetap THEN DELETE FROM public.exam_questions WHERE "ExamID" = v_id; END IF;
    ELSE
      v_id := public.cbt_gen_id('EXM');
      PERFORM public.cbt_assert_subject_allowed(v_session, v_arg1->>'SubjectID');
      INSERT INTO public.exams ("ExamID","ExamTitle","SubjectID","SubjectName","ClassIDs","ExcludedStudentIDs","TeacherID","TeacherName","ExamDate","StartTime","EndTime","DurationMinutes","QuestionCount","BankID","SelectionMethod","RandomizeQuestions","RandomizeOptions","MaxAttempts","MaxCheatViolations","RequireCamera","MinSubmitMinutes","ManualExamURL","MaxNonEssayScore","Token","ShowScore","ShowDiscussion","KKM","Status")
      VALUES (v_id, trim(v_arg1->>'ExamTitle'), v_arg1->>'SubjectID',
        coalesce((SELECT "SubjectName" FROM public.subjects WHERE "SubjectID" = v_arg1->>'SubjectID' LIMIT 1), ''),
        v_txt, v_txt2, v_session->>'RefID', v_session->>'FullName',
        v_arg1->>'ExamDate', left(v_arg1->>'StartTime', 5), left(v_arg1->>'EndTime', 5),
        coalesce((v_arg1->>'DurationMinutes')::int, 60), jsonb_array_length(v_arr), v_id2,
        coalesce(v_arg1->>'SelectionMethod', 'RANDOM'),
        CASE WHEN public.cbt_is_true(v_arg1->>'RandomizeQuestions') THEN 'TRUE' ELSE 'FALSE' END,
        CASE WHEN public.cbt_is_true(v_arg1->>'RandomizeOptions') THEN 'TRUE' ELSE 'FALSE' END,
        coalesce((v_arg1->>'MaxAttempts')::int, 1), GREATEST(0, coalesce((v_arg1->>'MaxCheatViolations')::int, 0)), CASE WHEN public.cbt_is_true(v_arg1->>'RequireCamera') THEN 'TRUE' ELSE 'FALSE' END, GREATEST(0, coalesce((v_arg1->>'MinSubmitMinutes')::int, 0)),
        trim(coalesce(v_arg1->>'ManualExamURL', '')),
        CASE WHEN coalesce((v_arg1->>'MaxNonEssayScore')::double precision, 100) > 0 AND coalesce((v_arg1->>'MaxNonEssayScore')::double precision, 100) <= 100 THEN coalesce((v_arg1->>'MaxNonEssayScore')::double precision, 100) ELSE 100 END,
        upper(trim(coalesce(v_arg1->>'Token', ''))),
        CASE WHEN public.cbt_is_true(v_arg1->>'ShowScore') THEN 'TRUE' ELSE 'FALSE' END,
        CASE WHEN public.cbt_is_true(v_arg1->>'ShowDiscussion') THEN 'TRUE' ELSE 'FALSE' END,
        coalesce((v_arg1->>'KKM')::double precision, 75), coalesce(v_arg1->>'Status', 'Draft'));
    END IF;

    v_idx := 0;
    IF v_tetap THEN
      UPDATE public.exam_questions eq SET "QuestionSnapshotJSON" = el::text
      FROM jsonb_array_elements(v_arr) el WHERE eq."ExamID" = v_id AND eq."QuestionID" = el->>'QuestionID';
    ELSE
      FOR v_elem IN SELECT * FROM jsonb_array_elements(v_arr) LOOP
        v_idx := v_idx + 1;
        INSERT INTO public.exam_questions ("ExamQuestionID","ExamID","QuestionID","OrderNumber","QuestionSnapshotJSON","SectionNumber")
        VALUES (public.cbt_gen_id('EXQ'), v_id, v_elem->>'QuestionID', v_idx, v_elem::text, coalesce((v_elem->>'SectionNumber')::int, 0));
      END LOOP;
    END IF;
    SELECT count(*) INTO v_idx FROM public.exam_questions WHERE "ExamID" = v_id;
    UPDATE public.exams SET "QuestionCount" = v_idx, "SectionsJSON" = '' WHERE "ExamID" = v_id;
    IF jsonb_array_length(v_sections) > 0 THEN
      UPDATE public.exams SET "SectionsJSON" = v_sections::text, "SubjectID" = '', "BankID" = '',
        "SubjectName" = jsonb_array_length(v_sections) || ' subtes', "SelectionMethod" = 'RANDOM', "MinSubmitMinutes" = 0,
        "DurationMinutes" = (SELECT ceil(sum((el->>'Minutes')::numeric)) FROM jsonb_array_elements(v_sections) el)
      WHERE "ExamID" = v_id;
    END IF;
    IF v_arg1 ? 'EndDate' THEN
      UPDATE public.exams SET "EndDate" = CASE
        WHEN v_arg1->>'EndDate' ~ '^\d{4}-\d{2}-\d{2}$' AND v_arg1->>'EndDate' > "ExamDate" THEN v_arg1->>'EndDate' ELSE '' END
      WHERE "ExamID" = v_id;
    END IF;
    RETURN jsonb_build_object('success', true, 'ExamID', v_id, 'message', 'Jadwal ujian berhasil disimpan (' || v_idx || ' soal).');

  ELSIF p_action = 'setActiveExamToken' THEN
    -- Mengganti token tanpa menyentuh soal, jadi aman saat ujian berjalan
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    UPDATE public.exams SET "Token" = upper(trim(coalesce(p_args->>1, ''))) WHERE "Status" = 'Aktif';
    GET DIAGNOSTICS v_cnt = ROW_COUNT;
    RETURN jsonb_build_object('success', true, 'updated', v_cnt);

  ELSIF p_action = 'getExamSelectedQuestionIds' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    RETURN jsonb_build_object('success', true, 'questionIds', coalesce((SELECT jsonb_agg("QuestionID") FROM public.exam_questions WHERE "ExamID" = coalesce(p_args->>1, '')), '[]'::jsonb));

  ELSIF p_action = 'deleteExam' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id := coalesce(p_args->>1, '');
    DELETE FROM public.exam_questions WHERE "ExamID" = v_id;
    DELETE FROM public.exams WHERE "ExamID" = v_id;
    RETURN jsonb_build_object('success', true, 'message', 'Data ujian berhasil dihapus.');

  -- ======================== 7. DASHBOARD & UJIAN SISWA ========================
  ELSIF p_action = 'getStudentDashboardBundle' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['SISWA']);
    v_arr := '[]'::jsonb;
    v_res := public.cbt_student_access(v_session->>'RefID');
    FOR v_exam IN SELECT * FROM public.exams WHERE "Status" <> 'Draft' ORDER BY "ExamDate" DESC LOOP
      IF NOT public.cbt_student_can_take(v_exam, v_session) THEN
        CONTINUE;
      END IF;
      v_obj := public.cbt_check_exam_open(v_exam);
      SELECT count(*) INTO v_cnt FROM public.exam_participants WHERE "ExamID" = v_exam."ExamID" AND "StudentID" = v_session->>'RefID' AND "Status" = 'SUBMITTED';
      SELECT count(*) INTO v_cnt2 FROM public.exam_participants WHERE "ExamID" = v_exam."ExamID" AND "StudentID" = v_session->>'RefID' AND "Status" = 'IN_PROGRESS';

      v_arr := v_arr || jsonb_build_object(
        'ExamID', v_exam."ExamID", 'ExamTitle', v_exam."ExamTitle", 'SubjectName', v_exam."SubjectName",
        'ExamDate', v_exam."ExamDate", 'StartTime', v_exam."StartTime", 'EndTime', v_exam."EndTime",
        'DurationMinutes', v_exam."DurationMinutes", 'QuestionCount', v_exam."QuestionCount",
        'MaxAttempts', v_exam."MaxAttempts", 'AttemptsUsed', v_cnt,
        'HasToken', trim(coalesce(v_exam."Token", '')) <> '', 'RequireCamera', public.cbt_is_true(v_exam."RequireCamera"), 'Status', v_exam."Status",
        'EndDate', coalesce(v_exam."EndDate", ''),
        'Sections', public.cbt_ringkas_subtes(v_exam."SectionsJSON"),
        'IsScheduleOpen', (v_obj->>'open')::boolean AND (v_res->>'active')::boolean,
        'ScheduleMessage', CASE WHEN (v_res->>'active')::boolean THEN v_obj->>'reason' ELSE 'Masa aktif akun telah berakhir.' END,
        'HasActiveAttempt', (v_cnt2 > 0)
      );
    END LOOP;

    RETURN jsonb_build_object(
      'success', true,
      'settings', public.cbt_get_public_settings(),
      'student', jsonb_build_object('StudentID', v_session->>'RefID', 'FullName', v_session->>'FullName', 'NIS', v_session->>'NIS', 'ClassName', v_session->>'ClassName'),
      'access', v_res,
      'availableExams', v_arr,
      'history', coalesce((
        SELECT jsonb_agg(jsonb_build_object(
          'ResultID', r."ResultID", 'ParticipantID', r."ParticipantID", 'ExamID', r."ExamID",
          'ExamTitle', coalesce(e."ExamTitle", 'Ujian'), 'SubjectName', coalesce(e."SubjectName", '-'),
          'SubmitTime', r."SubmitTime",
          'ShowScore', public.cbt_is_true(e."ShowScore"),
          'ShowDiscussion', public.cbt_is_true(e."ShowDiscussion"),
          'FinalGrade', CASE WHEN public.cbt_is_true(e."ShowScore") THEN to_jsonb(r."FinalGrade") ELSE to_jsonb('Disembunyikan'::text) END,
          'CorrectCount', CASE WHEN public.cbt_is_true(e."ShowScore") THEN to_jsonb(r."CorrectCount") ELSE to_jsonb('-'::text) END,
          'WrongCount', CASE WHEN public.cbt_is_true(e."ShowScore") THEN to_jsonb(r."WrongCount") ELSE to_jsonb('-'::text) END,
          'IsPassed', CASE WHEN public.cbt_is_true(e."ShowScore") THEN r."IsPassed" ELSE '-' END
        ) ORDER BY r."SubmitTime" DESC)
        FROM public.results r LEFT JOIN public.exams e ON e."ExamID" = r."ExamID"
        WHERE r."StudentID" = v_session->>'RefID'
      ), '[]'::jsonb)
    );

  ELSIF p_action = 'startOrResumeExam' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['SISWA']);
    v_id := coalesce(p_args->>1, '');
    v_txt := upper(trim(coalesce(p_args->>2, '')));

    SELECT * INTO v_exam FROM public.exams WHERE "ExamID" = v_id LIMIT 1;
    IF NOT FOUND THEN RETURN jsonb_build_object('success', false, 'message', 'Data ujian tidak ditemukan.'); END IF;
    IF NOT public.cbt_student_can_take(v_exam, v_session) THEN
      RETURN jsonb_build_object('success', false, 'message', 'Paket soal ini tidak tersedia untuk akun Anda.');
    END IF;

    SELECT * INTO v_part FROM public.exam_participants
    WHERE "ExamID" = v_id AND "StudentID" = v_session->>'RefID' AND "Status" = 'IN_PROGRESS' LIMIT 1;
    IF FOUND AND upper(coalesce(v_part."MonitoringCleared", 'FALSE')) = 'TRUE' THEN
      UPDATE public.exam_participants SET "MonitoringCleared" = 'FALSE' WHERE "ParticipantID" = v_part."ParticipantID";
    END IF;

    IF NOT FOUND THEN
      IF NOT (public.cbt_student_access(v_session->>'RefID')->>'active')::boolean THEN
        RETURN jsonb_build_object('success', false, 'code', 'ACCESS_EXPIRED', 'message', 'Masa aktif akun telah berakhir. Perpanjang akun untuk melanjutkan latihan.');
      END IF;
      v_obj := public.cbt_check_exam_open(v_exam);
      IF NOT (v_obj->>'open')::boolean THEN
        RETURN jsonb_build_object('success', false, 'message', v_obj->>'reason');
      END IF;
      SELECT count(*) INTO v_cnt FROM public.exam_participants WHERE "ExamID" = v_id AND "StudentID" = v_session->>'RefID' AND "Status" = 'SUBMITTED';
      IF v_cnt >= coalesce(v_exam."MaxAttempts", 1) THEN
        RETURN jsonb_build_object('success', false, 'message', 'Batas maksimal percobaan ujian telah habis.');
      END IF;
      IF trim(coalesce(v_exam."Token", '')) <> '' AND upper(trim(v_exam."Token")) <> v_txt THEN
        RETURN jsonb_build_object('success', false, 'message', 'Token ujian tidak sesuai.');
      END IF;

      -- Acak soal jika RandomizeQuestions = TRUE
      IF public.cbt_is_true(v_exam."RandomizeQuestions") THEN
        SELECT coalesce(jsonb_agg("QuestionID"), '[]'::jsonb) INTO v_arr FROM (
          SELECT "QuestionID" FROM public.exam_questions WHERE "ExamID" = v_id ORDER BY "SectionNumber", random()
        ) sq;
      ELSE
        SELECT coalesce(jsonb_agg("QuestionID" ORDER BY "OrderNumber"), '[]'::jsonb) INTO v_arr
        FROM public.exam_questions WHERE "ExamID" = v_id;
      END IF;

      -- Acak opsi per soal jika RandomizeOptions = TRUE
      v_obj := '{}'::jsonb;
      FOR v_r IN SELECT "QuestionID", "QuestionSnapshotJSON"::jsonb AS snap FROM public.exam_questions WHERE "ExamID" = v_id LOOP
        IF (v_r.snap->>'QuestionType') IN ('PG', 'PGK') THEN
          IF public.cbt_is_true(v_exam."RandomizeOptions") THEN
            v_obj := jsonb_set(v_obj, ARRAY[v_r."QuestionID"], coalesce((
              SELECT jsonb_agg(lbl) FROM (SELECT el->>'OptionLabel' AS lbl FROM jsonb_array_elements(coalesce(v_r.snap->'Options', '[]'::jsonb)) el ORDER BY random()) s
            ), '[]'::jsonb));
          ELSE
            v_obj := jsonb_set(v_obj, ARRAY[v_r."QuestionID"], coalesce((
              SELECT jsonb_agg(el->>'OptionLabel') FROM jsonb_array_elements(coalesce(v_r.snap->'Options', '[]'::jsonb)) el
            ), '[]'::jsonb));
          END IF;
        ELSIF (v_r.snap->>'QuestionType') = 'MENJODOHKAN' THEN
          v_obj := jsonb_set(v_obj, ARRAY[v_r."QuestionID"], coalesce((
            SELECT jsonb_agg(pt) FROM (SELECT el->>'PairText' AS pt FROM jsonb_array_elements(coalesce(v_r.snap->'Options', '[]'::jsonb)) el ORDER BY random()) s
          ), '[]'::jsonb));
        END IF;
      END LOOP;

      v_id2 := public.cbt_gen_id('PRT');
      v_sections := coalesce(nullif(v_exam."SectionsJSON", ''), '[]')::jsonb;
      INSERT INTO public.exam_participants ("ParticipantID","ExamID","StudentID","NIS","StudentName","ClassName","AttemptNumber","StartTime","ServerDeadline","Status","QuestionOrderJSON","OptionOrderJSON")
      VALUES (v_id2, v_id, v_session->>'RefID', v_session->>'NIS', v_session->>'FullName', v_session->>'ClassName',
        v_cnt + 1, v_now, NOW() + make_interval(mins => coalesce(v_exam."DurationMinutes", 60)), 'IN_PROGRESS', v_arr::text, v_obj::text)
      RETURNING * INTO v_part;
      IF jsonb_array_length(v_sections) > 0 THEN
        -- Susunan subtes disalin, jadi perubahan durasi oleh admin tidak mengganggu yang sedang mengerjakan
        UPDATE public.exam_participants SET "SectionsJSON" = v_exam."SectionsJSON", "SectionNumber" = 1,
          "SectionDeadline" = NOW() + public.cbt_durasi_subtes(v_exam."SectionsJSON", 1),
          "ServerDeadline" = NOW() + (SELECT sum(public.cbt_durasi_subtes(v_exam."SectionsJSON", n::int)) FROM generate_series(1, jsonb_array_length(v_sections)) n)
        WHERE "ParticipantID" = v_id2;
      END IF;
    END IF;

    RETURN public.cbt_muat_ujian(v_session, v_part."ParticipantID");

  ELSIF p_action = 'lanjutSubtes' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['SISWA']);
    RETURN public.cbt_muat_ujian(v_session, coalesce(p_args->>1, ''));

  ELSIF p_action = 'saveStudentAnswer' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['SISWA']);
    v_id := trim(coalesce(v_arg1->>'participantId', ''));
    v_id2 := trim(coalesce(v_arg1->>'questionId', ''));
    SELECT * INTO v_part FROM public.exam_participants WHERE "ParticipantID" = v_id AND "StudentID" = v_session->>'RefID' FOR UPDATE;
    IF NOT FOUND THEN RETURN jsonb_build_object('success', false, 'message', 'Sesi peserta tidak ditemukan.'); END IF;
    IF v_part."Status" <> 'IN_PROGRESS' THEN RETURN jsonb_build_object('success', false, 'code', 'EXAM_CLOSED', 'message', 'Ujian sudah dikumpulkan.'); END IF;
    IF v_part."SectionNumber" > 0 THEN
      -- Hanya soal dari subtes yang sedang berjalan. Kelonggaran 10 detik untuk jawaban terakhir yang masih dikirim.
      IF NOW() > v_part."SectionDeadline" + INTERVAL '10 seconds' OR NOT EXISTS (
           SELECT 1 FROM public.exam_questions WHERE "ExamID" = v_part."ExamID" AND "QuestionID" = v_id2 AND "SectionNumber" = v_part."SectionNumber") THEN
        RETURN jsonb_build_object('success', false, 'code', 'SECTION_CLOSED', 'message', 'Waktu subtes ini sudah habis.');
      END IF;
    ELSIF NOW() > v_part."ServerDeadline" + INTERVAL '30 seconds' THEN RETURN jsonb_build_object('success', false, 'code', 'TIME_EXPIRED', 'message', 'Waktu habis.'); END IF;

    UPDATE public.answers SET "StudentAnswerJSON" = coalesce((v_arg1->'answer')::text, 'null'),
      "IsDoubt" = CASE WHEN public.cbt_is_true(v_arg1->>'isDoubt') THEN 'TRUE' ELSE 'FALSE' END,
      "UpdatedAt" = v_now
    WHERE "ParticipantID" = v_id AND "QuestionID" = v_id2;

    IF NOT FOUND THEN
      INSERT INTO public.answers ("AnswerID","ParticipantID","ExamID","StudentID","QuestionID","StudentAnswerJSON","IsDoubt","UpdatedAt")
      VALUES (public.cbt_gen_id('ANS'), v_id, v_part."ExamID", v_session->>'RefID', v_id2,
        coalesce((v_arg1->'answer')::text, 'null'),
        CASE WHEN public.cbt_is_true(v_arg1->>'isDoubt') THEN 'TRUE' ELSE 'FALSE' END, v_now);
    END IF;
    RETURN jsonb_build_object('success', true, 'sectionNumber', v_part."SectionNumber",
      'remainingSeconds', GREATEST(0, ceil(extract(epoch from (coalesce(v_part."SectionDeadline", v_part."ServerDeadline") - NOW())))::int));

  ELSIF p_action = 'submitStudentExam' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['SISWA', 'GURU']);
    IF v_session->>'Role' = 'SISWA' AND NOT EXISTS (SELECT 1 FROM public.exam_participants WHERE "ParticipantID" = coalesce(p_args->>1, '') AND "StudentID" = v_session->>'RefID') THEN
      RETURN jsonb_build_object('success', false, 'message', 'Sesi peserta tidak ditemukan.');
    END IF;
    RETURN public.cbt_submit_exam_internal(v_session, coalesce(p_args->>1, ''), public.cbt_is_true(p_args->>2));

  -- ======================== 8. LAPORAN, ANALISIS, MONITORING, ESSAY ========================
  ELSIF p_action = 'getParticipantResultDetail' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU', 'SISWA']);
    v_id := coalesce(p_args->>1, '');
    SELECT to_jsonb(r) INTO v_obj FROM public.results r WHERE r."ParticipantID" = v_id LIMIT 1;
    IF v_obj IS NULL THEN RETURN jsonb_build_object('success', false, 'message', 'Hasil ujian tidak ditemukan.'); END IF;
    SELECT * INTO v_exam FROM public.exams WHERE "ExamID" = v_obj->>'ExamID' LIMIT 1;
    IF v_session->>'Role' = 'SISWA' AND (v_obj->>'StudentID' <> v_session->>'RefID' OR NOT public.cbt_is_true(v_exam."ShowScore")) THEN
      RETURN jsonb_build_object('success', false, 'message', 'Akses ditolak atau nilai belum dipublikasikan.');
    END IF;

    v_arr := coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'Number', eq."OrderNumber",
        'SectionNumber', eq."SectionNumber",
        'SectionName', coalesce(coalesce(nullif(v_exam."SectionsJSON", ''), '[]')::jsonb->(eq."SectionNumber" - 1)->>'SubjectName', ''),
        'QuestionID', (eq."QuestionSnapshotJSON"::jsonb)->>'QuestionID',
        'QuestionType', (eq."QuestionSnapshotJSON"::jsonb)->>'QuestionType',
        'QuestionText', (eq."QuestionSnapshotJSON"::jsonb)->>'QuestionText',
        'QuestionImageURL', coalesce((eq."QuestionSnapshotJSON"::jsonb)->>'QuestionImageURL', ''),
        'StudentAnswer', CASE WHEN trim(coalesce(a."StudentAnswerJSON", '')) <> '' THEN a."StudentAnswerJSON"::jsonb ELSE to_jsonb('-'::text) END,
        'AnswerKey', CASE WHEN (v_session->>'Role' = 'GURU' OR public.cbt_is_true(v_exam."ShowDiscussion")) THEN (eq."QuestionSnapshotJSON"::jsonb)->'AnswerKey' ELSE to_jsonb('Disembunyikan'::text) END,
        'ScoreObtained', coalesce(a."ScoreObtained", 0),
        'MaxScore', coalesce(a."MaxScore", ((eq."QuestionSnapshotJSON"::jsonb)->>'Weight')::double precision, 1),
        'IsCorrect', public.cbt_is_true(a."IsCorrect"),
        'Discussion', CASE WHEN (v_session->>'Role' = 'GURU' OR public.cbt_is_true(v_exam."ShowDiscussion")) THEN coalesce(NULLIF((eq."QuestionSnapshotJSON"::jsonb)->>'Discussion', ''), '-') ELSE 'Pembahasan disembunyikan.' END
      ) ORDER BY eq."OrderNumber")
      FROM public.exam_questions eq
      LEFT JOIN public.answers a ON a."ParticipantID" = v_id AND a."QuestionID" = eq."QuestionID"
      WHERE eq."ExamID" = v_exam."ExamID"
    ), '[]'::jsonb);

    RETURN jsonb_build_object('success', true, 'exam', to_jsonb(v_exam), 'summary', v_obj, 'details', v_arr);

  ELSIF p_action = 'calculateExamItemAnalysis' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id := coalesce(p_args->>1, '');
    SELECT * INTO v_exam FROM public.exams WHERE "ExamID" = v_id LIMIT 1;
    IF NOT FOUND THEN RETURN jsonb_build_object('success', false, 'message', 'Data ujian tidak ditemukan.'); END IF;

    SELECT count(*) INTO v_cnt FROM public.results WHERE "ExamID" = v_id;
    IF v_cnt = 0 THEN RETURN jsonb_build_object('success', false, 'message', 'Belum ada peserta yang menyelesaikan ujian ini.'); END IF;

    v_cnt2 := GREATEST(1, round(v_cnt * 0.27)::int);

    WITH ranked AS (
      SELECT *, row_number() OVER (ORDER BY "FinalGrade" DESC) AS rn FROM public.results WHERE "ExamID" = v_id
    ),
    upper_g AS (SELECT "ParticipantID" FROM ranked WHERE rn <= v_cnt2),
    lower_g AS (SELECT "ParticipantID" FROM ranked WHERE rn > v_cnt - v_cnt2),
    eq_data AS (
      SELECT eq."OrderNumber", eq."QuestionID", eq."QuestionSnapshotJSON"::jsonb AS snap
      FROM public.exam_questions eq WHERE eq."ExamID" = v_id ORDER BY eq."OrderNumber"
    ),
    item_calc AS (
      SELECT
        ed."OrderNumber" AS qno,
        ed."QuestionID" AS qid,
        ed.snap->>'QuestionType' AS qtype,
        ed.snap->>'QuestionText' AS qtext,
        ed.snap->'AnswerKey' AS akey,
        coalesce((ed.snap->>'Weight')::double precision, 1) AS mw,
        count(*) FILTER (WHERE public.cbt_is_true(a."IsCorrect")) AS b_cnt,
        coalesce(avg(CASE WHEN coalesce((ed.snap->>'Weight')::double precision, 1) > 0 THEN coalesce(a."ScoreObtained", 0) / coalesce((ed.snap->>'Weight')::double precision, 1) ELSE 0 END), 0) AS avg_prop,
        coalesce(sum(CASE WHEN a."ParticipantID" IN (SELECT "ParticipantID" FROM upper_g) THEN (CASE WHEN (ed.snap->>'QuestionType') = 'PG' THEN (CASE WHEN public.cbt_is_true(a."IsCorrect") THEN 1.0 ELSE 0.0 END) ELSE coalesce(a."ScoreObtained",0)/GREATEST(1.0, coalesce((ed.snap->>'Weight')::double precision,1)) END) ELSE 0 END) / v_cnt2, 0) AS pa,
        coalesce(sum(CASE WHEN a."ParticipantID" IN (SELECT "ParticipantID" FROM lower_g) THEN (CASE WHEN (ed.snap->>'QuestionType') = 'PG' THEN (CASE WHEN public.cbt_is_true(a."IsCorrect") THEN 1.0 ELSE 0.0 END) ELSE coalesce(a."ScoreObtained",0)/GREATEST(1.0, coalesce((ed.snap->>'Weight')::double precision,1)) END) ELSE 0 END) / v_cnt2, 0) AS pb
      FROM eq_data ed
      LEFT JOIN public.answers a ON a."ExamID" = v_id AND a."QuestionID" = ed."QuestionID"
      GROUP BY ed."OrderNumber", ed."QuestionID", ed.snap
    )
    SELECT coalesce(jsonb_agg(jsonb_build_object(
      'QuestionNumber', ic.qno,
      'QuestionType', ic.qtype,
      'QuestionText', ic.qtext,
      'AnswerKey', ic.akey,
      'TotalParticipants', v_cnt,
      'FullCorrectCount', ic.b_cnt,
      'DifficultyIndexP', round((CASE WHEN ic.qtype = 'PG' THEN ic.b_cnt::double precision / v_cnt ELSE ic.avg_prop END)::numeric, 3)::double precision,
      'DifficultyCategory', CASE WHEN ic.qtype = 'ESSAY' THEN 'Manual' WHEN (CASE WHEN ic.qtype = 'PG' THEN ic.b_cnt::double precision / v_cnt ELSE ic.avg_prop END) > 0.70 THEN 'Mudah' WHEN (CASE WHEN ic.qtype = 'PG' THEN ic.b_cnt::double precision / v_cnt ELSE ic.avg_prop END) < 0.30 THEN 'Sukar' ELSE 'Sedang' END,
      'DiscIndexD', round((ic.pa - ic.pb)::numeric, 3)::double precision,
      'DiscCategory', CASE WHEN ic.qtype = 'ESSAY' THEN 'Manual' WHEN (ic.pa - ic.pb) >= 0.40 THEN 'Sangat Baik' WHEN (ic.pa - ic.pb) >= 0.30 THEN 'Baik' WHEN (ic.pa - ic.pb) >= 0.20 THEN 'Cukup' ELSE 'Kurang' END,
      'OptionDistribution', '{}'::jsonb,
      'InactiveDistractors', '-',
      'Recommendation', CASE WHEN ic.qtype = 'ESSAY' THEN 'Koreksi Manual' WHEN (ic.pa - ic.pb) < 0 THEN 'Dibuang' WHEN (ic.pa - ic.pb) < 0.20 THEN 'Direvisi' ELSE 'Dipertahankan' END,
      'AnalysisNote', CASE WHEN ic.qtype = 'ESSAY' THEN 'Soal Essay tidak diperiksa otomatis. Gunakan menu Lihat Jawaban Essay.' ELSE 'Analisis butir kelompok atas-bawah 27%.' END
    ) ORDER BY ic.qno), '[]'::jsonb) INTO v_arr FROM item_calc ic;

    RETURN jsonb_build_object(
      'success', true,
      'exam', to_jsonb(v_exam),
      'items', v_arr,
      'participantResults', coalesce((SELECT jsonb_agg(to_jsonb(r) ORDER BY r."FinalGrade" DESC) FROM public.results r WHERE r."ExamID" = v_id), '[]'::jsonb),
      'summaryStats', jsonb_build_object(
        'totalParticipants', v_cnt,
        'upperLowerGroupSize', v_cnt2,
        'averageGrade', (SELECT round(avg("FinalGrade")::numeric, 2) FROM public.results WHERE "ExamID" = v_id),
        'highestGrade', (SELECT max("FinalGrade") FROM public.results WHERE "ExamID" = v_id),
        'lowestGrade',  (SELECT min("FinalGrade") FROM public.results WHERE "ExamID" = v_id),
        'passedCount',  (SELECT count(*) FROM public.results WHERE "ExamID" = v_id AND "IsPassed" = 'TUNTAS'),
        'failedCount',  (SELECT count(*) FROM public.results WHERE "ExamID" = v_id AND "IsPassed" <> 'TUNTAS'),
        'passPercentage', (SELECT round((count(*) FILTER (WHERE "IsPassed" = 'TUNTAS')::numeric / GREATEST(1, count(*))) * 100, 1) FROM public.results WHERE "ExamID" = v_id),
        'gradeDistribution', jsonb_build_object(
          '0 - 40',   (SELECT count(*) FROM public.results WHERE "ExamID" = v_id AND "FinalGrade" <= 40),
          '41 - 60',  (SELECT count(*) FROM public.results WHERE "ExamID" = v_id AND "FinalGrade" > 40 AND "FinalGrade" <= 60),
          '61 - 74',  (SELECT count(*) FROM public.results WHERE "ExamID" = v_id AND "FinalGrade" > 60 AND "FinalGrade" < 75),
          '75 - 85',  (SELECT count(*) FROM public.results WHERE "ExamID" = v_id AND "FinalGrade" >= 75 AND "FinalGrade" <= 85),
          '86 - 100', (SELECT count(*) FROM public.results WHERE "ExamID" = v_id AND "FinalGrade" > 85)
        ),
        'retainedCount',  (SELECT count(*) FROM jsonb_array_elements(v_arr) el WHERE el->>'Recommendation' = 'Dipertahankan'),
        'revisedCount',   (SELECT count(*) FROM jsonb_array_elements(v_arr) el WHERE el->>'Recommendation' = 'Direvisi'),
        'discardedCount', (SELECT count(*) FROM jsonb_array_elements(v_arr) el WHERE el->>'Recommendation' = 'Dibuang')
      )
    );

  ELSIF p_action = 'getAnalysisBySubject' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id := coalesce(p_args->>1, '');
    RETURN jsonb_build_object('success', true, 'examsSummary', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'ExamID', e."ExamID", 'ExamTitle', e."ExamTitle", 'SubjectName', e."SubjectName", 'ExamDate', e."ExamDate",
        'ParticipantCount', (SELECT count(*) FROM public.results r WHERE r."ExamID" = e."ExamID"),
        'AverageGrade', coalesce((SELECT round(avg("FinalGrade")::numeric, 2) FROM public.results r WHERE r."ExamID" = e."ExamID"), 0),
        'PassPercentage', coalesce((SELECT round((count(*) FILTER (WHERE "IsPassed" = 'TUNTAS')::numeric / GREATEST(1, count(*))) * 100, 1) FROM public.results r WHERE r."ExamID" = e."ExamID"), 0)
      )) FROM public.exams e WHERE v_id = '' OR e."SubjectID" = v_id
    ), '[]'::jsonb));

  ELSIF p_action = 'recordCheatViolation' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['SISWA']);
    INSERT INTO public.cheat_logs ("LogID","Timestamp","ExamID","ParticipantID","StudentID","NIS","StudentName","ClassName","ViolationType","ViolationCount")
    VALUES (public.cbt_gen_id('CHT'), v_now, coalesce(v_arg1->>'examId',''), coalesce(v_arg1->>'participantId',''),
      v_session->>'RefID', v_session->>'NIS', v_session->>'FullName', v_session->>'ClassName',
      coalesce(v_arg1->>'violationType','PINDAH_TAB'), coalesce((v_arg1->>'count')::int, 1));
    RETURN jsonb_build_object('success', true);

  ELSIF p_action = 'getExamMonitoringData' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id := coalesce(p_args->>1, '');
    RETURN jsonb_build_object('success', true, 'monitoring', coalesce((
      SELECT jsonb_agg(
        to_jsonb(p) || jsonb_build_object(
          'ExamTitle', coalesce(e."ExamTitle", '-'),
          'SectionNumber', (public.cbt_hitung_subtes(p))."SectionNumber",
          'Sections', public.cbt_ringkas_subtes(p."SectionsJSON"),
          'IsLoggedIn', EXISTS(
            SELECT 1 FROM public.user_sessions us JOIN public.users u ON u."UserID" = us."UserID"
            WHERE u."RefID" = p."StudentID" AND u."Role" = 'SISWA' AND us.expires_at > NOW()
          ),
          'CheatCount', (SELECT count(*) FROM public.cheat_logs c WHERE c."ParticipantID" = p."ParticipantID"),
          'LastCheatTime', coalesce((SELECT max("Timestamp") FROM public.cheat_logs c WHERE c."ParticipantID" = p."ParticipantID"), '-'),
          'CheatDetails', coalesce((SELECT jsonb_agg(c."Timestamp" || ' — ' || c."ViolationType" ORDER BY c."Timestamp") FROM public.cheat_logs c WHERE c."ParticipantID" = p."ParticipantID"), '[]'::jsonb)
        ) ORDER BY p."StartTime" DESC
      )
      FROM public.exam_participants p
      LEFT JOIN public.exams e ON e."ExamID" = p."ExamID"
      WHERE upper(coalesce(p."MonitoringCleared", 'FALSE')) <> 'TRUE' AND (v_id = '' OR p."ExamID" = v_id) AND (public.cbt_is_admin(v_session) OR (public.cbt_is_guru_kelas(v_session) AND EXISTS(SELECT 1 FROM public.students st WHERE st."StudentID" = p."StudentID" AND st."ClassID" = ANY(public.cbt_allowed_classes(v_session)))) OR (NOT public.cbt_is_guru_kelas(v_session) AND e."SubjectID" = ANY(public.cbt_allowed_subjects(v_session))))
    ), '[]'::jsonb));

  ELSIF p_action = 'getExamEssayAnswers' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id := coalesce(p_args->>1, '');
    SELECT * INTO v_exam FROM public.exams WHERE "ExamID" = v_id LIMIT 1;
    IF NOT FOUND THEN RETURN jsonb_build_object('success', false, 'message', 'Ujian tidak ditemukan.'); END IF;

    SELECT coalesce(jsonb_agg(jsonb_build_object(
      'OrderNumber', eq."OrderNumber",
      'QuestionID', eq."QuestionID",
      'QuestionText', (eq."QuestionSnapshotJSON"::jsonb)->>'QuestionText',
      'Weight', greatest(1, coalesce(((eq."QuestionSnapshotJSON"::jsonb)->>'Weight')::double precision, 1))
    ) ORDER BY eq."OrderNumber"), '[]'::jsonb) INTO v_arr
    FROM public.exam_questions eq
    WHERE eq."ExamID" = v_id AND ((eq."QuestionSnapshotJSON"::jsonb)->>'QuestionType') = 'ESSAY';

    IF jsonb_array_length(v_arr) = 0 THEN
      RETURN jsonb_build_object('success', false, 'message', 'Ujian ini tidak memiliki soal bertipe Essay.');
    END IF;

    SELECT count(*) INTO v_cnt FROM public.exam_questions eq
    WHERE eq."ExamID" = v_id AND ((eq."QuestionSnapshotJSON"::jsonb)->>'QuestionType') <> 'ESSAY';

    v_obj := jsonb_build_object(
      'maxNon', CASE WHEN coalesce(v_exam."MaxNonEssayScore", 100) > 0 THEN coalesce(v_exam."MaxNonEssayScore", 100) ELSE 100 END,
      'maxBud', CASE
        WHEN v_cnt > 0 AND (100 - (CASE WHEN coalesce(v_exam."MaxNonEssayScore", 100) > 0 THEN coalesce(v_exam."MaxNonEssayScore", 100) ELSE 100 END)) > 0
          THEN round((100 - (CASE WHEN coalesce(v_exam."MaxNonEssayScore", 100) > 0 THEN coalesce(v_exam."MaxNonEssayScore", 100) ELSE 100 END))::numeric, 2)::double precision
        ELSE 100.0
      END
    );

    RETURN jsonb_build_object(
      'success', true,
      'exam', jsonb_build_object(
        'ExamID', v_exam."ExamID", 'ExamTitle', v_exam."ExamTitle", 'SubjectName', v_exam."SubjectName",
        'MaxNonEssayScore', (v_obj->>'maxNon')::double precision,
        'MaxEssayBudget', (v_obj->>'maxBud')::double precision
      ),
      'essayQuestions', v_arr,
      'rows', coalesce((
        SELECT jsonb_agg(jsonb_build_object(
          'ParticipantID', p."ParticipantID", 'NIS', p."NIS", 'StudentName', p."StudentName",
          'ClassName', p."ClassName", 'SubmitTime', p."SubmitTime",
          'QuestionNumber', (q->>'OrderNumber')::int, 'QuestionID', q->>'QuestionID',
          'QuestionText', q->>'QuestionText', 'Weight', (q->>'Weight')::double precision,
          'AllocatedMaxScore', greatest(0, coalesce((q->>'Weight')::double precision, 1)),
          'NonEssayGrade', coalesce((
            SELECT CASE WHEN sum(coalesce(((eq2."QuestionSnapshotJSON"::jsonb)->>'Weight')::double precision, 1)) > 0
              THEN round(sum(coalesce(a2."ScoreObtained", 0))::numeric, 2)::double precision
              ELSE 0 END
            FROM public.exam_questions eq2
            LEFT JOIN public.answers a2 ON a2."ParticipantID" = p."ParticipantID" AND a2."QuestionID" = eq2."QuestionID"
            WHERE eq2."ExamID" = v_id AND ((eq2."QuestionSnapshotJSON"::jsonb)->>'QuestionType') <> 'ESSAY'
          ), 0),
          'ScoreObtained', coalesce(a."ScoreObtained", 0),
          'IsGraded', (coalesce(a."IsCorrect", '') = 'GRADED'),
          'StudentAnswer', coalesce(NULLIF(trim(CASE WHEN trim(coalesce(a."StudentAnswerJSON",'')) <> '' THEN (a."StudentAnswerJSON"::jsonb #>> '{}') ELSE '' END), ''), '(Tidak Dijawab)')
        ) ORDER BY p."ClassName", p."StudentName", (q->>'OrderNumber')::int)
        FROM public.exam_participants p
        CROSS JOIN jsonb_array_elements(v_arr) q
        LEFT JOIN public.answers a ON a."ParticipantID" = p."ParticipantID" AND a."QuestionID" = (q->>'QuestionID')
        WHERE p."ExamID" = v_id AND p."Status" = 'SUBMITTED'
      ), '[]'::jsonb)
    );

  ELSIF p_action = 'saveEssayScores' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id := trim(coalesce(v_arg1->>'examId', ''));
    SELECT * INTO v_exam FROM public.exams WHERE "ExamID" = v_id LIMIT 1;
    IF NOT FOUND THEN RETURN jsonb_build_object('success', false, 'message', 'Ujian tidak ditemukan.'); END IF;
    PERFORM public.cbt_assert_subject_allowed(v_session, v_exam."SubjectID");

    SELECT count(*) INTO v_cnt2 FROM public.exam_questions eq
    WHERE eq."ExamID" = v_id AND ((eq."QuestionSnapshotJSON"::jsonb)->>'QuestionType') <> 'ESSAY';

    v_obj := jsonb_build_object(
      'maxNon', CASE WHEN coalesce(v_exam."MaxNonEssayScore", 100) > 0 THEN coalesce(v_exam."MaxNonEssayScore", 100) ELSE 100 END,
      'maxBud', CASE
        WHEN v_cnt2 > 0 AND (100 - (CASE WHEN coalesce(v_exam."MaxNonEssayScore", 100) > 0 THEN coalesce(v_exam."MaxNonEssayScore", 100) ELSE 100 END)) > 0
          THEN round((100 - (CASE WHEN coalesce(v_exam."MaxNonEssayScore", 100) > 0 THEN coalesce(v_exam."MaxNonEssayScore", 100) ELSE 100 END))::numeric, 2)::double precision
        ELSE 100.0
      END
    );

    -- v7: skor essay 0 .. bobot soal essay; nilai akhir dihitung ulang dari seluruh bobot
    v_arr := '[]'::jsonb;
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_arg1->'scores', '[]'::jsonb)) LOOP
      v_id2 := trim(coalesce(v_elem->>'participantId', ''));
      v_txt := trim(coalesce(v_elem->>'questionId', ''));
      IF v_id2 = '' OR v_txt = '' THEN CONTINUE; END IF;
      IF coalesce((v_elem->>'score')::double precision, 0) < 0 OR coalesce((v_elem->>'score')::double precision, 0) > coalesce((
           SELECT ((eq."QuestionSnapshotJSON")::jsonb->>'Weight')::double precision FROM public.exam_questions eq
           WHERE eq."ExamID" = v_id AND eq."QuestionID" = v_txt LIMIT 1), 1) THEN
        RETURN jsonb_build_object('success', false, 'message', 'Peringatan: skor essay harus antara 0 dan bobot soal essay. Silakan sesuaikan nilai terlebih dahulu.');
      END IF;
      IF NOT (v_arr @> to_jsonb(v_id2)) THEN
        v_arr := v_arr || to_jsonb(v_id2);
      END IF;
    END LOOP;

    IF jsonb_array_length(v_arr) = 0 THEN
      RETURN jsonb_build_object('success', false, 'message', 'Tidak ada skor essay valid yang dikirim.');
    END IF;

    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_arg1->'scores', '[]'::jsonb)) LOOP
      v_id2 := trim(coalesce(v_elem->>'participantId', ''));
      v_txt := trim(coalesce(v_elem->>'questionId', ''));
      IF v_id2 = '' OR v_txt = '' THEN CONTINUE; END IF;
      UPDATE public.answers
      SET "ScoreObtained" = coalesce((v_elem->>'score')::double precision, 0),
          "MaxScore" = coalesce((SELECT ((eq."QuestionSnapshotJSON")::jsonb->>'Weight')::double precision FROM public.exam_questions eq WHERE eq."ExamID" = v_id AND eq."QuestionID" = v_txt LIMIT 1), 1),
          "IsCorrect" = 'GRADED',
          "UpdatedAt" = v_now
      WHERE "ParticipantID" = v_id2 AND "QuestionID" = v_txt;
      IF NOT FOUND THEN
        SELECT * INTO v_part FROM public.exam_participants WHERE "ParticipantID" = v_id2 LIMIT 1;
        INSERT INTO public.answers ("AnswerID","ParticipantID","ExamID","StudentID","QuestionID","StudentAnswerJSON","IsDoubt","ScoreObtained","MaxScore","IsCorrect","UpdatedAt")
        VALUES (public.cbt_gen_id('ANS'), v_id2, v_id, coalesce(v_part."StudentID", ''), v_txt, '""', 'FALSE',
          coalesce((v_elem->>'score')::double precision, 0),
          coalesce((SELECT ((eq."QuestionSnapshotJSON")::jsonb->>'Weight')::double precision FROM public.exam_questions eq WHERE eq."ExamID" = v_id AND eq."QuestionID" = v_txt LIMIT 1), 1),
          'GRADED', v_now);
      END IF;
    END LOOP;

    v_cnt := 0;
    FOR v_txt IN SELECT val FROM jsonb_array_elements_text(v_arr) val LOOP
      PERFORM public.cbt_recalc_participant(v_txt);
      v_cnt := v_cnt + 1;
    END LOOP;

    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'GRADE_ESSAY', 'Menilai essay ujian ' || v_id || ' (' || v_cnt || ' peserta diperbarui)');
    RETURN jsonb_build_object('success', true, 'updatedParticipants', v_cnt, 'message', 'Nilai essay berhasil disimpan & nilai akhir ' || v_cnt || ' peserta diperbarui!');

  ELSIF p_action = 'deleteStudentsByClass' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id := trim(coalesce(p_args->>1, ''));
    IF v_id <> '' THEN
      SELECT count(*) INTO v_cnt FROM public.students WHERE "ClassID" = v_id;
      IF v_cnt = 0 THEN RETURN jsonb_build_object('success', false, 'message', 'Tidak ada siswa pada kelas tersebut.'); END IF;
      DELETE FROM public.user_sessions us USING public.users u
      WHERE us."UserID" = u."UserID" AND u."Role" = 'SISWA' AND u."RefID" IN (SELECT "StudentID" FROM public.students WHERE "ClassID" = v_id);
      DELETE FROM public.users WHERE "Role" = 'SISWA' AND "RefID" IN (SELECT "StudentID" FROM public.students WHERE "ClassID" = v_id);
      DELETE FROM public.students WHERE "ClassID" = v_id;
      INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
      VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'DELETE_STUDENTS_CLASS', 'Menghapus ' || v_cnt || ' siswa kelas ' || v_id);
      RETURN jsonb_build_object('success', true, 'deletedCount', v_cnt, 'message', 'Berhasil menghapus ' || v_cnt || ' siswa pada kelas terpilih beserta akun loginnya.');
    ELSE
      SELECT count(*) INTO v_cnt FROM public.students;
      DELETE FROM public.user_sessions WHERE "Role" = 'SISWA';
      DELETE FROM public.users WHERE "Role" = 'SISWA';
      DELETE FROM public.students WHERE "StudentID" IS DISTINCT FROM '__CBT_KEEP__';
      INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
      VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'DELETE_ALL_STUDENTS', 'Menghapus seluruh siswa (' || v_cnt || ' siswa)');
      RETURN jsonb_build_object('success', true, 'deletedCount', v_cnt, 'message', 'Berhasil menghapus seluruh data siswa (' || v_cnt || ' siswa) beserta akun loginnya.');
    END IF;


  -- ======================== 9. CBT PRO v5.2 ACTIONS ========================
  ELSIF p_action = 'deleteExamHistory' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id := trim(coalesce(v_arg1->>'participantId', ''));
    v_id2 := trim(coalesce(v_arg1->>'examId', ''));
    v_txt := upper(trim(coalesce(v_arg1->>'scope', '')));

    IF v_id <> '' THEN
      SELECT e."SubjectID" INTO v_txt2 FROM public.exam_participants p LEFT JOIN public.exams e ON e."ExamID" = p."ExamID" WHERE p."ParticipantID" = v_id LIMIT 1;
      IF coalesce(v_txt2, '') <> '' THEN PERFORM public.cbt_assert_subject_allowed(v_session, v_txt2); END IF;
      DELETE FROM public.answers WHERE "ParticipantID" = v_id;
      DELETE FROM public.results WHERE "ParticipantID" = v_id;
      DELETE FROM public.cheat_logs WHERE "ParticipantID" = v_id;
      DELETE FROM public.exam_participants WHERE "ParticipantID" = v_id;
      INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
      VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'DELETE_HISTORY_PARTICIPANT', 'Menghapus histori peserta ' || v_id);
      RETURN jsonb_build_object('success', true, 'message', 'Histori ujian peserta berhasil dihapus bersih (otomatis terhapus di tampilan siswa).');
    END IF;

    IF v_id2 <> '' THEN
      SELECT "SubjectID" INTO v_txt2 FROM public.exams WHERE "ExamID" = v_id2 LIMIT 1;
      IF coalesce(v_txt2, '') <> '' THEN PERFORM public.cbt_assert_subject_allowed(v_session, v_txt2); END IF;
      DELETE FROM public.answers WHERE "ExamID" = v_id2;
      DELETE FROM public.results WHERE "ExamID" = v_id2;
      DELETE FROM public.cheat_logs WHERE "ExamID" = v_id2;
      DELETE FROM public.exam_participants WHERE "ExamID" = v_id2;
      GET DIAGNOSTICS v_cnt = ROW_COUNT;
      INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
      VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'DELETE_HISTORY_EXAM', 'Menghapus histori ujian ' || v_id2 || ' (' || v_cnt || ' peserta)');
      RETURN jsonb_build_object('success', true, 'deletedCount', v_cnt, 'message', 'Seluruh histori ujian terpilih (' || v_cnt || ' riwayat peserta) berhasil dihapus di tampilan Guru & Siswa.');
    END IF;

    IF v_txt = 'ALL' THEN
      PERFORM public.cbt_require_admin(v_session);
      DELETE FROM public.answers WHERE "AnswerID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.results WHERE "ResultID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.cheat_logs WHERE "LogID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.exam_participants WHERE "ParticipantID" IS DISTINCT FROM '__CBT_KEEP__';
      GET DIAGNOSTICS v_cnt = ROW_COUNT;
      INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
      VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'DELETE_HISTORY_ALL', 'Menghapus seluruh histori ujian (' || v_cnt || ' peserta)');
      RETURN jsonb_build_object('success', true, 'deletedCount', v_cnt, 'message', 'Seluruh histori ujian (' || v_cnt || ' riwayat peserta) berhasil dikosongkan di tampilan Guru & Siswa.');
    END IF;

    RETURN jsonb_build_object('success', false, 'message', 'Parameter penghapusan histori tidak valid.');

  ELSIF p_action = 'forceSubmitParticipants' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_arr := '[]'::jsonb;
    IF trim(coalesce(v_arg1->>'participantId', '')) <> '' THEN
      v_arr := jsonb_build_array(trim(v_arg1->>'participantId'));
    ELSIF jsonb_typeof(v_arg1->'participantIds') = 'array' THEN
      v_arr := v_arg1->'participantIds';
    ELSIF trim(coalesce(v_arg1->>'examId', '')) <> '' THEN
      SELECT coalesce(jsonb_agg("ParticipantID"), '[]'::jsonb) INTO v_arr FROM public.exam_participants WHERE "ExamID" = trim(v_arg1->>'examId') AND "Status" = 'IN_PROGRESS';
    ELSE
      SELECT coalesce(jsonb_agg("ParticipantID"), '[]'::jsonb) INTO v_arr FROM public.exam_participants WHERE "Status" = 'IN_PROGRESS';
    END IF;

    IF jsonb_array_length(v_arr) = 0 THEN
      RETURN jsonb_build_object('success', false, 'message', 'Tidak ada peserta berstatus IN_PROGRESS yang perlu dihentikan paksa.');
    END IF;

    v_cnt := 0;
    FOR v_txt IN SELECT val FROM jsonb_array_elements_text(v_arr) val LOOP
      v_res := public.cbt_submit_exam_internal(v_session, v_txt, true);
      IF coalesce((v_res->>'success')::boolean, false) THEN v_cnt := v_cnt + 1; END IF;
    END LOOP;
    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'FORCE_SUBMIT', 'Menghentikan paksa ' || v_cnt || ' peserta ujian');
    RETURN jsonb_build_object('success', true, 'stoppedCount', v_cnt, 'message', 'Berhasil menghentikan paksa & mengkalkulasi nilai ' || v_cnt || ' peserta ujian.');

  ELSIF p_action = 'exportDatabaseBackup' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_obj := jsonb_build_object(
      'settings', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.settings t), '[]'::jsonb),
      'users', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.users t), '[]'::jsonb),
      'teachers', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.teachers t), '[]'::jsonb),
      'subjects', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.subjects t), '[]'::jsonb),
      'classes', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.classes t), '[]'::jsonb),
      'students', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.students t), '[]'::jsonb),
      'rooms', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.rooms t), '[]'::jsonb),
      'supervisors', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.supervisors t), '[]'::jsonb),
      'question_banks', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.question_banks t), '[]'::jsonb),
      'questions', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.questions t), '[]'::jsonb),
      'question_options', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.question_options t), '[]'::jsonb),
      'exams', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.exams t), '[]'::jsonb),
      'exam_questions', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.exam_questions t), '[]'::jsonb),
      'exam_participants', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.exam_participants t), '[]'::jsonb),
      'answers', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.answers t), '[]'::jsonb),
      'results', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.results t), '[]'::jsonb),
      'cheat_logs', coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.cheat_logs t), '[]'::jsonb)
    );
    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'EXPORT_BACKUP', 'Mengekspor backup database universal v5.2');
    RETURN jsonb_build_object(
      'success', true,
      'format', 'CBT_PRO_UNIVERSAL_BACKUP',
      'version', '6.0',
      'sourceMode', 'SUPABASE',
      'exportedAt', v_now,
      'tables', v_obj
    );

  ELSIF p_action = 'importDatabaseRestore' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    PERFORM set_config('statement_timeout', '60000', true);
    v_txt := upper(trim(coalesce(v_arg1->>'mode', 'REPLACE')));
    v_obj := coalesce(v_arg1->'tables', '{}'::jsonb);
    IF jsonb_typeof(v_obj) <> 'object' THEN
      RETURN jsonb_build_object('success', false, 'message', 'Format file backup tidak valid (objek tables tidak ditemukan).');
    END IF;

    IF v_txt = 'REPLACE' THEN
      DELETE FROM public.cheat_logs WHERE "LogID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.results WHERE "ResultID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.answers WHERE "AnswerID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.exam_participants WHERE "ParticipantID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.exam_questions WHERE "ExamQuestionID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.exams WHERE "ExamID" IS DISTINCT FROM '__CBT_KEEP__';
      IF NOT coalesce((v_arg1->>'keepQuestionOptions')::boolean, false)
         AND NOT (jsonb_typeof(v_obj->'questions') = 'array' AND jsonb_array_length(v_obj->'questions') > 0
                  AND (NOT (v_obj ? 'question_options') OR jsonb_typeof(v_obj->'question_options') <> 'array' OR jsonb_array_length(v_obj->'question_options') = 0)) THEN
        DELETE FROM public.question_options WHERE "OptionID" IS DISTINCT FROM '__CBT_KEEP__';
      END IF;
      DELETE FROM public.questions WHERE "QuestionID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.question_banks WHERE "BankID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.supervisors WHERE "SupervisorID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.rooms WHERE "RoomID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.students WHERE "StudentID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.classes WHERE "ClassID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.subjects WHERE "SubjectID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.teachers WHERE "TeacherID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.users WHERE "UserID" IS DISTINCT FROM '__CBT_KEEP__';
      DELETE FROM public.settings WHERE "Key" IS DISTINCT FROM '__CBT_KEEP__';
      IF coalesce((v_arg1->>'clearOnly')::boolean, false) THEN
        RETURN jsonb_build_object('success', true, 'cleared', true, 'message', 'Data lama berhasil dikosongkan.');
      END IF;
    END IF;

    v_cnt := 0;

    -- 1. settings (mendukung Key/Value dari GAS/Supabase maupun setting_key/setting_value dari MySQL)
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'settings', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'Key', v_elem->>'setting_key', ''));
      v_txt2 := coalesce(v_elem->>'Value', v_elem->>'setting_value', '');
      IF v_id <> '' THEN
        INSERT INTO public.settings ("Key","Value","UpdatedAt") VALUES (v_id, v_txt2, NOW())
        ON CONFLICT ("Key") DO UPDATE SET "Value" = EXCLUDED."Value", "UpdatedAt" = NOW();
        v_cnt := v_cnt + 1;
      END IF;
    END LOOP;

    -- 2. users
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'users', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'UserID', ''));
      IF v_id = '' OR trim(coalesce(v_elem->>'Username', '')) = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.users ("UserID","Username","PasswordHash","Role","RefID","FullName","IsActive")
        VALUES (
          v_id,
          trim(v_elem->>'Username'),
          coalesce(v_elem->>'PasswordHash', ''),
          CASE WHEN upper(coalesce(v_elem->>'Role', '')) = 'SISWA' THEN 'SISWA' ELSE 'GURU' END,
          coalesce(v_elem->>'RefID', ''),
          coalesce(v_elem->>'FullName', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'IsActive', '')), ''), 'TRUE')
        )
        ON CONFLICT ("UserID") DO UPDATE SET
          "Username" = EXCLUDED."Username", "PasswordHash" = EXCLUDED."PasswordHash",
          "Role" = EXCLUDED."Role", "RefID" = EXCLUDED."RefID", "FullName" = EXCLUDED."FullName", "IsActive" = EXCLUDED."IsActive";
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    -- 3. teachers
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'teachers', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'TeacherID', ''));
      IF v_id = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.teachers ("TeacherID","NIP","FullName","Username","SubjectIDs","TeacherMode","AssignedClassIDs","Phone")
        VALUES (
          v_id, coalesce(v_elem->>'NIP', ''), coalesce(v_elem->>'FullName', ''),
          coalesce(v_elem->>'Username', ''), coalesce(v_elem->>'SubjectIDs', ''),
          CASE WHEN upper(trim(coalesce(v_elem->>'TeacherMode', ''))) = 'GURU_KELAS' THEN 'GURU_KELAS' ELSE 'GURU_MAPEL' END,
          coalesce(v_elem->>'AssignedClassIDs', ''), coalesce(v_elem->>'Phone', '')
        )
        ON CONFLICT ("TeacherID") DO UPDATE SET
          "NIP" = EXCLUDED."NIP", "FullName" = EXCLUDED."FullName", "Username" = EXCLUDED."Username",
          "SubjectIDs" = EXCLUDED."SubjectIDs", "TeacherMode" = EXCLUDED."TeacherMode",
          "AssignedClassIDs" = EXCLUDED."AssignedClassIDs", "Phone" = EXCLUDED."Phone";
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    -- 4. subjects
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'subjects', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'SubjectID', ''));
      IF v_id = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.subjects ("SubjectID","SubjectCode","SubjectName")
        VALUES (v_id, coalesce(v_elem->>'SubjectCode', ''), coalesce(v_elem->>'SubjectName', ''))
        ON CONFLICT ("SubjectID") DO UPDATE SET "SubjectCode" = EXCLUDED."SubjectCode", "SubjectName" = EXCLUDED."SubjectName";
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    -- 5. classes
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'classes', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'ClassID', ''));
      IF v_id = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.classes ("ClassID","ClassName","GradeLevel","Major")
        VALUES (v_id, coalesce(v_elem->>'ClassName', ''), coalesce(NULLIF(trim(coalesce(v_elem->>'GradeLevel', '')), ''), '7'), coalesce(v_elem->>'Major', ''))
        ON CONFLICT ("ClassID") DO UPDATE SET "ClassName" = EXCLUDED."ClassName", "GradeLevel" = EXCLUDED."GradeLevel", "Major" = EXCLUDED."Major";
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    -- 6. students
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'students', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'StudentID', ''));
      IF v_id = '' OR trim(coalesce(v_elem->>'NIS', '')) = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.students ("StudentID","NIS","NISN","FullName","ClassID","ClassName","Username","PlainPassword")
        VALUES (
          v_id, trim(v_elem->>'NIS'), coalesce(v_elem->>'NISN', ''), coalesce(v_elem->>'FullName', ''),
          coalesce(v_elem->>'ClassID', ''), coalesce(v_elem->>'ClassName', ''),
          coalesce(v_elem->>'Username', trim(v_elem->>'NIS')), coalesce(v_elem->>'PlainPassword', '')
        )
        ON CONFLICT ("StudentID") DO UPDATE SET
          "NIS" = EXCLUDED."NIS", "NISN" = EXCLUDED."NISN", "FullName" = EXCLUDED."FullName",
          "ClassID" = EXCLUDED."ClassID", "ClassName" = EXCLUDED."ClassName",
          "Username" = EXCLUDED."Username", "PlainPassword" = EXCLUDED."PlainPassword";
        IF v_elem ? 'AccessDays' THEN
          UPDATE public.students SET "AccessDays" = coalesce((v_elem->>'AccessDays')::int, 0), "ExpiresAt" = (v_elem->>'ExpiresAt')::timestamptz,
            "ExamIDs" = coalesce(v_elem->>'ExamIDs', '')
          WHERE "StudentID" = v_id;
        END IF;
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;


    -- 6B. rooms
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'rooms', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'RoomID', ''));
      IF v_id = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.rooms ("RoomID","RoomName","ClassIDs","ExcludedStudentIDs","Capacity","ParticipantNumbersJSON","SeatLayoutJSON")
        VALUES (
          v_id,
          coalesce(v_elem->>'RoomName', ''),
          coalesce(v_elem->>'ClassIDs', ''),
          coalesce(v_elem->>'ExcludedStudentIDs', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'Capacity', '')), '')::int, 0),
          coalesce(v_elem->>'ParticipantNumbersJSON', ''),
          coalesce(v_elem->>'SeatLayoutJSON', '')
        )
        ON CONFLICT ("RoomID") DO UPDATE SET
          "RoomName" = EXCLUDED."RoomName", "ClassIDs" = EXCLUDED."ClassIDs",
          "ExcludedStudentIDs" = EXCLUDED."ExcludedStudentIDs", "Capacity" = EXCLUDED."Capacity",
          "ParticipantNumbersJSON" = EXCLUDED."ParticipantNumbersJSON", "SeatLayoutJSON" = EXCLUDED."SeatLayoutJSON";
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    -- 6C. supervisors
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'supervisors', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'SupervisorID', ''));
      IF v_id = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.supervisors ("SupervisorID","FullName","Username","RoomID","RoomName","Phone")
        VALUES (
          v_id,
          coalesce(v_elem->>'FullName', ''),
          coalesce(v_elem->>'Username', ''),
          coalesce(v_elem->>'RoomID', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'RoomName', '')), ''), 'Semua Ruang'),
          coalesce(v_elem->>'Phone', '')
        )
        ON CONFLICT ("SupervisorID") DO UPDATE SET
          "FullName" = EXCLUDED."FullName", "Username" = EXCLUDED."Username",
          "RoomID" = EXCLUDED."RoomID", "RoomName" = EXCLUDED."RoomName", "Phone" = EXCLUDED."Phone";
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    -- 7. question_banks
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'question_banks', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'BankID', ''));
      IF v_id = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.question_banks ("BankID","BankTitle","TeacherID","TeacherName","SubjectID","SubjectName","ClassLevel","Topic","LearningObjective")
        VALUES (
          v_id, coalesce(v_elem->>'BankTitle', ''), coalesce(v_elem->>'TeacherID', ''), coalesce(v_elem->>'TeacherName', ''),
          coalesce(v_elem->>'SubjectID', ''), coalesce(v_elem->>'SubjectName', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'ClassLevel', '')), ''), '7'),
          coalesce(v_elem->>'Topic', ''), coalesce(v_elem->>'LearningObjective', '')
        )
        ON CONFLICT ("BankID") DO UPDATE SET
          "BankTitle" = EXCLUDED."BankTitle", "TeacherID" = EXCLUDED."TeacherID", "TeacherName" = EXCLUDED."TeacherName",
          "SubjectID" = EXCLUDED."SubjectID", "SubjectName" = EXCLUDED."SubjectName",
          "ClassLevel" = EXCLUDED."ClassLevel", "Topic" = EXCLUDED."Topic", "LearningObjective" = EXCLUDED."LearningObjective";
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    -- 8. questions
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'questions', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'QuestionID', ''));
      IF v_id = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.questions ("QuestionID","BankID","QuestionType","QuestionText","QuestionImageURL","ImagePosition","StimulusText","StimulusImageURL","Difficulty","Weight","AnswerKeyJSON","ScoringMode","Discussion")
        VALUES (
          v_id, coalesce(v_elem->>'BankID', ''), coalesce(NULLIF(trim(coalesce(v_elem->>'QuestionType', '')), ''), 'PG'),
          coalesce(v_elem->>'QuestionText', ''), coalesce(v_elem->>'QuestionImageURL', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'ImagePosition', '')), ''), 'bottom'),
          coalesce(v_elem->>'StimulusText', ''), coalesce(v_elem->>'StimulusImageURL', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'Difficulty', '')), ''), 'Sedang'),
          coalesce(NULLIF(trim(coalesce(v_elem->>'Weight', '')), '')::double precision, 1),
          coalesce(v_elem->>'AnswerKeyJSON', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'ScoringMode', '')), ''), 'PARTIAL'),
          coalesce(v_elem->>'Discussion', '')
        )
        ON CONFLICT ("QuestionID") DO UPDATE SET
          "BankID" = EXCLUDED."BankID", "QuestionType" = EXCLUDED."QuestionType", "QuestionText" = EXCLUDED."QuestionText",
          "QuestionImageURL" = EXCLUDED."QuestionImageURL", "ImagePosition" = EXCLUDED."ImagePosition",
          "StimulusText" = EXCLUDED."StimulusText", "StimulusImageURL" = EXCLUDED."StimulusImageURL",
          "Difficulty" = EXCLUDED."Difficulty", "Weight" = EXCLUDED."Weight", "AnswerKeyJSON" = EXCLUDED."AnswerKeyJSON",
          "ScoringMode" = EXCLUDED."ScoringMode", "Discussion" = EXCLUDED."Discussion";
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    -- 9. question_options
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'question_options', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'OptionID', ''));
      IF v_id = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.question_options ("OptionID","QuestionID","OptionLabel","OptionText","OptionImageURL","PairText","IsCorrect")
        VALUES (
          v_id, coalesce(v_elem->>'QuestionID', ''), coalesce(v_elem->>'OptionLabel', ''),
          coalesce(v_elem->>'OptionText', ''), coalesce(v_elem->>'OptionImageURL', ''),
          coalesce(v_elem->>'PairText', ''), coalesce(NULLIF(trim(coalesce(v_elem->>'IsCorrect', '')), ''), 'FALSE')
        )
        ON CONFLICT ("OptionID") DO UPDATE SET
          "QuestionID" = EXCLUDED."QuestionID", "OptionLabel" = EXCLUDED."OptionLabel",
          "OptionText" = EXCLUDED."OptionText", "OptionImageURL" = EXCLUDED."OptionImageURL",
          "PairText" = EXCLUDED."PairText", "IsCorrect" = EXCLUDED."IsCorrect";
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    -- 10. exams
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'exams', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'ExamID', ''));
      IF v_id = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.exams ("ExamID","ExamTitle","SubjectID","SubjectName","ClassIDs","ExcludedStudentIDs","TeacherID","TeacherName","ExamDate","StartTime","EndTime","DurationMinutes","QuestionCount","BankID","SelectionMethod","RandomizeQuestions","RandomizeOptions","MaxAttempts","MaxCheatViolations","RequireCamera","MinSubmitMinutes","ManualExamURL","MaxNonEssayScore","Token","ShowScore","ShowDiscussion","KKM","Status")
        VALUES (
          v_id, coalesce(v_elem->>'ExamTitle', ''), coalesce(v_elem->>'SubjectID', ''), coalesce(v_elem->>'SubjectName', ''),
          coalesce(v_elem->>'ClassIDs', ''), coalesce(v_elem->>'ExcludedStudentIDs', ''),
          coalesce(v_elem->>'TeacherID', ''), coalesce(v_elem->>'TeacherName', ''),
          coalesce(v_elem->>'ExamDate', ''), coalesce(v_elem->>'StartTime', '07:00'), coalesce(v_elem->>'EndTime', '09:00'),
          coalesce(NULLIF(trim(coalesce(v_elem->>'DurationMinutes', '')), '')::int, 60),
          coalesce(NULLIF(trim(coalesce(v_elem->>'QuestionCount', '')), '')::int, 0),
          coalesce(v_elem->>'BankID', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'SelectionMethod', '')), ''), 'RANDOM'),
          coalesce(NULLIF(trim(coalesce(v_elem->>'RandomizeQuestions', '')), ''), 'TRUE'),
          coalesce(NULLIF(trim(coalesce(v_elem->>'RandomizeOptions', '')), ''), 'TRUE'),
          coalesce(NULLIF(trim(coalesce(v_elem->>'MaxAttempts', '')), '')::int, 1),
          coalesce(NULLIF(trim(coalesce(v_elem->>'MaxCheatViolations', '')), '')::int, 0),
          coalesce(NULLIF(trim(coalesce(v_elem->>'RequireCamera', '')), ''), 'FALSE'),
          coalesce(NULLIF(trim(coalesce(v_elem->>'MinSubmitMinutes', '')), '')::int, 0),
          coalesce(v_elem->>'ManualExamURL', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'MaxNonEssayScore', '')), '')::double precision, 100),
          coalesce(v_elem->>'Token', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'ShowScore', '')), ''), 'TRUE'),
          coalesce(NULLIF(trim(coalesce(v_elem->>'ShowDiscussion', '')), ''), 'FALSE'),
          coalesce(NULLIF(trim(coalesce(v_elem->>'KKM', '')), '')::double precision, 75),
          coalesce(NULLIF(trim(coalesce(v_elem->>'Status', '')), ''), 'Draft')
        )
        ON CONFLICT ("ExamID") DO UPDATE SET
          "ExamTitle" = EXCLUDED."ExamTitle", "SubjectID" = EXCLUDED."SubjectID", "SubjectName" = EXCLUDED."SubjectName",
          "ClassIDs" = EXCLUDED."ClassIDs", "ExcludedStudentIDs" = EXCLUDED."ExcludedStudentIDs",
          "ExamDate" = EXCLUDED."ExamDate", "StartTime" = EXCLUDED."StartTime", "EndTime" = EXCLUDED."EndTime",
          "DurationMinutes" = EXCLUDED."DurationMinutes", "QuestionCount" = EXCLUDED."QuestionCount", "BankID" = EXCLUDED."BankID",
          "Token" = EXCLUDED."Token", "KKM" = EXCLUDED."KKM", "Status" = EXCLUDED."Status";
        IF v_elem ? 'EndDate' THEN
          UPDATE public.exams SET "EndDate" = coalesce(v_elem->>'EndDate', '') WHERE "ExamID" = v_id;
        END IF;
        UPDATE public.exams SET "SectionsJSON" = coalesce(v_elem->>'SectionsJSON', '') WHERE "ExamID" = v_id;
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    -- 11. exam_questions
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'exam_questions', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'ExamQuestionID', ''));
      IF v_id = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.exam_questions ("ExamQuestionID","ExamID","QuestionID","OrderNumber","QuestionSnapshotJSON")
        VALUES (
          v_id, coalesce(v_elem->>'ExamID', ''), coalesce(v_elem->>'QuestionID', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'OrderNumber', '')), '')::int, 1),
          coalesce(v_elem->>'QuestionSnapshotJSON', '')
        )
        ON CONFLICT ("ExamQuestionID") DO UPDATE SET
          "ExamID" = EXCLUDED."ExamID", "QuestionID" = EXCLUDED."QuestionID",
          "OrderNumber" = EXCLUDED."OrderNumber", "QuestionSnapshotJSON" = EXCLUDED."QuestionSnapshotJSON";
        UPDATE public.exam_questions SET "SectionNumber" = coalesce((v_elem->>'SectionNumber')::int, 0) WHERE "ExamQuestionID" = v_id;
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    -- 12. exam_participants
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'exam_participants', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'ParticipantID', ''));
      IF v_id = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.exam_participants ("ParticipantID","ExamID","StudentID","NIS","StudentName","ClassName","AttemptNumber","StartTime","ServerDeadline","SubmitTime","Status","QuestionOrderJSON","OptionOrderJSON","MonitoringCleared")
        VALUES (
          v_id, coalesce(v_elem->>'ExamID', ''), coalesce(v_elem->>'StudentID', ''),
          coalesce(v_elem->>'NIS', ''), coalesce(v_elem->>'StudentName', ''), coalesce(v_elem->>'ClassName', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'AttemptNumber', '')), '')::int, 1),
          coalesce(v_elem->>'StartTime', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'ServerDeadline', '')), '')::timestamptz, NOW()),
          coalesce(v_elem->>'SubmitTime', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'Status', '')), ''), 'SUBMITTED'),
          coalesce(NULLIF(trim(coalesce(v_elem->>'QuestionOrderJSON', '')), ''), '[]'),
          coalesce(NULLIF(trim(coalesce(v_elem->>'OptionOrderJSON', '')), ''), '{}'),
          coalesce(NULLIF(trim(coalesce(v_elem->>'MonitoringCleared', '')), ''), 'FALSE')
        )
        ON CONFLICT ("ParticipantID") DO UPDATE SET
          "Status" = EXCLUDED."Status", "SubmitTime" = EXCLUDED."SubmitTime", "MonitoringCleared" = EXCLUDED."MonitoringCleared";
        UPDATE public.exam_participants SET "SectionsJSON" = coalesce(v_elem->>'SectionsJSON', ''),
          "SectionNumber" = coalesce((v_elem->>'SectionNumber')::int, 0), "SectionDeadline" = (v_elem->>'SectionDeadline')::timestamptz
        WHERE "ParticipantID" = v_id;
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    -- 13. answers
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'answers', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'AnswerID', ''));
      IF v_id = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.answers ("AnswerID","ParticipantID","ExamID","StudentID","QuestionID","StudentAnswerJSON","IsDoubt","ScoreObtained","MaxScore","IsCorrect","UpdatedAt")
        VALUES (
          v_id, coalesce(v_elem->>'ParticipantID', ''), coalesce(v_elem->>'ExamID', ''),
          coalesce(v_elem->>'StudentID', ''), coalesce(v_elem->>'QuestionID', ''),
          coalesce(v_elem->>'StudentAnswerJSON', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'IsDoubt', '')), ''), 'FALSE'),
          coalesce(NULLIF(trim(coalesce(v_elem->>'ScoreObtained', '')), '')::double precision, 0),
          coalesce(NULLIF(trim(coalesce(v_elem->>'MaxScore', '')), '')::double precision, 0),
          coalesce(NULLIF(trim(coalesce(v_elem->>'IsCorrect', '')), ''), 'FALSE'),
          coalesce(v_elem->>'UpdatedAt', '')
        )
        ON CONFLICT ("AnswerID") DO UPDATE SET
          "StudentAnswerJSON" = EXCLUDED."StudentAnswerJSON", "ScoreObtained" = EXCLUDED."ScoreObtained",
          "MaxScore" = EXCLUDED."MaxScore", "IsCorrect" = EXCLUDED."IsCorrect";
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    -- 14. results
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'results', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'ResultID', ''));
      IF v_id = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.results ("ResultID","ParticipantID","ExamID","StudentID","NIS","StudentName","ClassID","ClassName","TotalScoreObtained","TotalMaxScore","FinalGrade","CorrectCount","WrongCount","UnansweredCount","IsPassed","SubmitTime")
        VALUES (
          v_id, coalesce(v_elem->>'ParticipantID', ''), coalesce(v_elem->>'ExamID', ''),
          coalesce(v_elem->>'StudentID', ''), coalesce(v_elem->>'NIS', ''), coalesce(v_elem->>'StudentName', ''),
          coalesce(v_elem->>'ClassID', ''), coalesce(v_elem->>'ClassName', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'TotalScoreObtained', '')), '')::double precision, 0),
          coalesce(NULLIF(trim(coalesce(v_elem->>'TotalMaxScore', '')), '')::double precision, 0),
          coalesce(NULLIF(trim(coalesce(v_elem->>'FinalGrade', '')), '')::double precision, 0),
          coalesce(NULLIF(trim(coalesce(v_elem->>'CorrectCount', '')), '')::int, 0),
          coalesce(NULLIF(trim(coalesce(v_elem->>'WrongCount', '')), '')::int, 0),
          coalesce(NULLIF(trim(coalesce(v_elem->>'UnansweredCount', '')), '')::int, 0),
          coalesce(NULLIF(trim(coalesce(v_elem->>'IsPassed', '')), ''), 'BELUM TUNTAS'),
          coalesce(v_elem->>'SubmitTime', '')
        )
        ON CONFLICT ("ResultID") DO UPDATE SET
          "TotalScoreObtained" = EXCLUDED."TotalScoreObtained", "TotalMaxScore" = EXCLUDED."TotalMaxScore",
          "FinalGrade" = EXCLUDED."FinalGrade", "IsPassed" = EXCLUDED."IsPassed";
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    -- 15. cheat_logs (Primary Key: "LogID")
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_obj->'cheat_logs', '[]'::jsonb)) LOOP
      v_id := trim(coalesce(v_elem->>'LogID', v_elem->>'CheatID', ''));
      IF v_id = '' THEN CONTINUE; END IF;
      BEGIN
        INSERT INTO public.cheat_logs ("LogID","Timestamp","ExamID","ParticipantID","StudentID","NIS","StudentName","ClassName","ViolationType","ViolationCount")
        VALUES (
          v_id, coalesce(v_elem->>'Timestamp', ''), coalesce(v_elem->>'ExamID', ''),
          coalesce(v_elem->>'ParticipantID', ''), coalesce(v_elem->>'StudentID', ''),
          coalesce(v_elem->>'NIS', ''), coalesce(v_elem->>'StudentName', ''), coalesce(v_elem->>'ClassName', ''),
          coalesce(NULLIF(trim(coalesce(v_elem->>'ViolationType', '')), ''), 'PINDAH_TAB'),
          coalesce(NULLIF(trim(coalesce(v_elem->>'ViolationCount', '')), '')::int, 1)
        )
        ON CONFLICT ("LogID") DO NOTHING;
        v_cnt := v_cnt + 1;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
    END LOOP;

    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'RESTORE_BACKUP', 'Restore database mode ' || v_txt || ' selesai (' || v_cnt || ' baris)');
    RETURN jsonb_build_object('success', true, 'restoredRows', v_cnt, 'message', 'Restore database (' || v_txt || ') berhasil! Total ' || v_cnt || ' baris data dipulihkan. Silakan muat ulang halaman.');

  ELSIF p_action = 'importClassesBatch' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_cnt := 0; v_cnt2 := 0;
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_arg1, '[]'::jsonb)) LOOP
      v_txt := trim(coalesce(v_elem->>'ClassName', v_elem->>'Nama_Kelas', v_elem->>'nama_kelas', ''));
      v_txt2 := coalesce(NULLIF(trim(coalesce(v_elem->>'GradeLevel', v_elem->>'Tingkat', v_elem->>'tingkat', '')), ''), v_txt);
      IF v_txt = '' OR EXISTS(SELECT 1 FROM public.classes WHERE lower("ClassName") = lower(v_txt)) THEN
        v_cnt2 := v_cnt2 + 1; CONTINUE;
      END IF;
      INSERT INTO public.classes ("ClassID","ClassName","GradeLevel","Major")
      VALUES (public.cbt_gen_id('CLS'), v_txt, v_txt2, trim(coalesce(v_elem->>'Major', v_elem->>'Jurusan', v_elem->>'jurusan', '')));
      v_cnt := v_cnt + 1;
    END LOOP;
    RETURN jsonb_build_object('success', true, 'imported', v_cnt, 'skipped', v_cnt2, 'message', 'Impor Kelas selesai: ' || v_cnt || ' berhasil ditambahkan, ' || v_cnt2 || ' dilewati.');

  ELSIF p_action = 'importSubjectsBatch' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_cnt := 0; v_cnt2 := 0;
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_arg1, '[]'::jsonb)) LOOP
      v_txt := upper(trim(coalesce(v_elem->>'SubjectCode', v_elem->>'Kode_Mapel', v_elem->>'kode_mapel', '')));
      v_txt2 := trim(coalesce(v_elem->>'SubjectName', v_elem->>'Nama_Mapel', v_elem->>'nama_mapel', ''));
      IF v_txt = '' OR v_txt2 = '' OR EXISTS(SELECT 1 FROM public.subjects WHERE upper("SubjectCode") = v_txt) THEN
        v_cnt2 := v_cnt2 + 1; CONTINUE;
      END IF;
      INSERT INTO public.subjects ("SubjectID","SubjectCode","SubjectName") VALUES (public.cbt_gen_id('SUB'), v_txt, v_txt2);
      v_cnt := v_cnt + 1;
    END LOOP;
    RETURN jsonb_build_object('success', true, 'imported', v_cnt, 'skipped', v_cnt2, 'message', 'Impor Mata Pelajaran selesai: ' || v_cnt || ' berhasil ditambahkan, ' || v_cnt2 || ' dilewati.');

  ELSIF p_action = 'importTeachersBatch' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_cnt := 0; v_cnt2 := 0;
    FOR v_elem IN SELECT * FROM jsonb_array_elements(coalesce(v_arg1, '[]'::jsonb)) LOOP
      v_txt := trim(coalesce(v_elem->>'FullName', v_elem->>'Nama_Lengkap', v_elem->>'nama_lengkap', ''));
      v_txt2 := trim(coalesce(v_elem->>'Username', v_elem->>'username', ''));
      IF v_txt = '' OR v_txt2 = '' OR EXISTS(SELECT 1 FROM public.users WHERE lower("Username") = lower(v_txt2)) THEN
        v_cnt2 := v_cnt2 + 1; CONTINUE;
      END IF;
      v_id := public.cbt_gen_id('TCH');
      v_id2 := coalesce(NULLIF(trim(coalesce(v_elem->>'Password', v_elem->>'password', '')), ''), NULLIF(trim(coalesce(v_elem->>'NIP', v_elem->>'nip', '')), ''), v_txt2);
      INSERT INTO public.teachers ("TeacherID","NIP","FullName","Username","SubjectIDs","Phone")
      VALUES (v_id, trim(coalesce(v_elem->>'NIP', v_elem->>'nip', '')), v_txt, v_txt2,
        coalesce((
          SELECT CASE WHEN upper(trim(coalesce(v_elem->>'SubjectCodes', v_elem->>'Kode_Mapel', v_elem->>'SubjectIDs', ''))) = 'ALL' THEN 'ALL'
          ELSE coalesce((
            SELECT string_agg(DISTINCT coalesce((SELECT s."SubjectID" FROM public.subjects s WHERE upper(s."SubjectCode") = upper(trim(tok)) OR lower(s."SubjectName") = lower(trim(tok)) LIMIT 1), trim(tok)), ',')
            FROM unnest(string_to_array(trim(coalesce(v_elem->>'SubjectCodes', v_elem->>'Kode_Mapel', v_elem->>'SubjectIDs', '')), ',')) tok WHERE trim(tok) <> ''
          ), '') END
        ), ''),
        trim(coalesce(v_elem->>'Phone', v_elem->>'No_HP', v_elem->>'no_hp', '')));
      INSERT INTO public.users ("UserID","Username","PasswordHash","Role","RefID","FullName","IsActive")
      VALUES (public.cbt_gen_id('USR'), v_txt2, public.cbt_hash_password(v_id2), 'GURU', v_id, v_txt, 'TRUE');
      v_cnt := v_cnt + 1;
    END LOOP;
    RETURN jsonb_build_object('success', true, 'imported', v_cnt, 'skipped', v_cnt2, 'message', 'Impor Data Guru selesai: ' || v_cnt || ' berhasil ditambahkan, ' || v_cnt2 || ' dilewati.');

  ELSIF p_action = 'resetStudentLoginBulk' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    IF jsonb_typeof(v_arg1->'studentIds') = 'array' AND jsonb_array_length(v_arg1->'studentIds') > 0 THEN
      DELETE FROM public.user_sessions us USING public.users u
      WHERE us."UserID" = u."UserID" AND u."Role" = 'SISWA' AND u."RefID" IN (SELECT val FROM jsonb_array_elements_text(v_arg1->'studentIds') val);
      GET DIAGNOSTICS v_cnt = ROW_COUNT;
      RETURN jsonb_build_object('success', true, 'resetCount', v_cnt, 'message', 'Reset login massal berhasil (' || v_cnt || ' sesi aktif siswa dilepas).');
    ELSIF trim(coalesce(v_arg1->>'classId', '')) <> '' THEN
      DELETE FROM public.user_sessions us USING public.users u, public.students s
      WHERE us."UserID" = u."UserID" AND u."Role" = 'SISWA' AND u."RefID" = s."StudentID" AND s."ClassID" = trim(v_arg1->>'classId');
      GET DIAGNOSTICS v_cnt = ROW_COUNT;
      RETURN jsonb_build_object('success', true, 'resetCount', v_cnt, 'message', 'Reset login massal kelas terpilih berhasil (' || v_cnt || ' sesi aktif dilepas).');
    ELSIF upper(trim(coalesce(v_arg1->>'scope', ''))) = 'ALL' THEN
      DELETE FROM public.user_sessions us USING public.users u WHERE us."UserID" = u."UserID" AND u."Role" = 'SISWA';
      GET DIAGNOSTICS v_cnt = ROW_COUNT;
      RETURN jsonb_build_object('success', true, 'resetCount', v_cnt, 'message', 'Reset login massal seluruh siswa berhasil (' || v_cnt || ' sesi aktif dilepas).');
    END IF;
    RETURN jsonb_build_object('success', false, 'message', 'Tidak ada target siswa untuk reset login massal.');

  ELSIF p_action = 'resetAdminPassword' THEN
    v_arg1 := p_args->0;
    v_txt := trim(coalesce(v_arg1->>'username', 'admin'));
    v_txt2 := trim(coalesce(v_arg1->>'recoveryCode', ''));
    v_id := trim(coalesce(v_arg1->>'newPassword', ''));
    IF v_txt = '' OR v_txt2 = '' OR v_id = '' THEN
      RETURN jsonb_build_object('success', false, 'message', 'Username Admin, Kode Pemulihan, dan Password Baru wajib diisi.');
    END IF;
    IF length(v_id) < 6 THEN
      RETURN jsonb_build_object('success', false, 'message', 'Password baru minimal 6 karakter.');
    END IF;
    SELECT coalesce((SELECT trim("Value") FROM public.settings WHERE "Key" = 'ADMIN_RECOVERY_CODE' LIMIT 1), '') INTO v_id2;
    IF NOT public.cbt_boleh_coba('pulih', v_txt) THEN
      RETURN jsonb_build_object('success', false, 'message', 'Terlalu banyak percobaan. Coba lagi 15 menit lagi.');
    END IF;
    -- Tidak ada kode bawaan: tanpa kode buatan admin, pemulihan lewat aplikasi ditolak.
    IF length(v_id2) < 12 OR v_id2 <> v_txt2 THEN
      PERFORM public.cbt_catat_gagal('pulih', v_txt);
      RETURN jsonb_build_object('success', false, 'message', 'Kode Pemulihan Admin tidak cocok.');
    END IF;
    SELECT * INTO v_user FROM public.users WHERE lower("Username") = lower(v_txt) AND "Role" = 'GURU' LIMIT 1;
    IF NOT FOUND THEN RETURN jsonb_build_object('success', false, 'message', 'Akun Admin dengan username tersebut tidak ditemukan.'); END IF;
    UPDATE public.users SET "PasswordHash" = public.cbt_hash_password(v_id) WHERE "UserID" = v_user."UserID";
    DELETE FROM public.user_sessions WHERE "UserID" = v_user."UserID";
    RETURN jsonb_build_object('success', true, 'message', 'Password Admin berhasil direset! Silakan login menggunakan password baru Anda.');


  ELSIF p_action = 'uploadExamSnapshot' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['SISWA']);
    v_id := trim(coalesce(v_arg1->>'participantId', ''));
    v_txt := trim(coalesce(v_arg1->>'imageData', ''));
    IF v_id = '' OR v_txt = '' OR left(v_txt, 11) <> 'data:image/' THEN
      RETURN jsonb_build_object('success', false, 'message', 'Data snapshot tidak valid.');
    END IF;
    IF length(v_txt) > 250000 THEN
      RETURN jsonb_build_object('success', false, 'message', 'Ukuran snapshot terlalu besar.');
    END IF;
    UPDATE public.exam_participants
    SET "LastSnapshotData" = v_txt, "LastSnapshotAt" = v_now
    WHERE "ParticipantID" = v_id AND "StudentID" = v_session->>'RefID';
    RETURN jsonb_build_object('success', true, 'capturedAt', v_now);



  ELSIF p_action = 'saveRoom' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id := trim(coalesce(v_arg1->>'RoomID', ''));
    v_txt := trim(coalesce(v_arg1->>'RoomName', ''));
    IF v_txt = '' THEN
      RETURN jsonb_build_object('success', false, 'message', 'Nama ruang ujian wajib diisi.');
    END IF;
    v_txt2 := CASE WHEN jsonb_typeof(v_arg1->'ClassIDs') = 'array'
      THEN coalesce((SELECT string_agg(val, ',') FROM jsonb_array_elements_text(v_arg1->'ClassIDs') val), '')
      ELSE trim(coalesce(v_arg1->>'ClassIDs', '')) END;
    v_id2 := CASE WHEN jsonb_typeof(v_arg1->'ExcludedStudentIDs') = 'array'
      THEN coalesce((SELECT string_agg(val, ',') FROM jsonb_array_elements_text(v_arg1->'ExcludedStudentIDs') val), '')
      ELSE trim(coalesce(v_arg1->>'ExcludedStudentIDs', '')) END;
    v_cnt := GREATEST(0, coalesce(NULLIF(trim(coalesce(v_arg1->>'Capacity', '')), '')::int, 0));

    IF v_id <> '' THEN
      UPDATE public.rooms SET
        "RoomName" = v_txt,
        "ClassIDs" = v_txt2,
        "ExcludedStudentIDs" = v_id2,
        "Capacity" = v_cnt,
        "ParticipantNumbersJSON" = coalesce(v_arg1->>'ParticipantNumbersJSON', '')
      WHERE "RoomID" = v_id;
      UPDATE public.supervisors SET "RoomName" = v_txt WHERE "RoomID" = v_id;
      RETURN jsonb_build_object('success', true, 'RoomID', v_id, 'message', 'Data ruang ujian berhasil diperbarui.');
    ELSE
      v_id := public.cbt_gen_id('RM');
      INSERT INTO public.rooms ("RoomID","RoomName","ClassIDs","ExcludedStudentIDs","Capacity","ParticipantNumbersJSON","SeatLayoutJSON")
      VALUES (v_id, v_txt, v_txt2, v_id2, v_cnt, coalesce(v_arg1->>'ParticipantNumbersJSON', ''), '');
      RETURN jsonb_build_object('success', true, 'RoomID', v_id, 'message', 'Ruang ujian baru berhasil ditambahkan.');
    END IF;

  ELSIF p_action = 'deleteRoom' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id := trim(coalesce(p_args->>1, ''));
    UPDATE public.supervisors SET "RoomID" = '', "RoomName" = 'Semua Ruang' WHERE "RoomID" = v_id;
    DELETE FROM public.rooms WHERE "RoomID" = v_id;
    RETURN jsonb_build_object('success', true, 'message', 'Ruang ujian berhasil dihapus.');

  ELSIF p_action = 'saveRoomSeatLayout' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id := trim(coalesce(v_arg1->>'RoomID', ''));
    IF v_id = '' THEN RETURN jsonb_build_object('success', false, 'message', 'RoomID wajib diisi.'); END IF;
    UPDATE public.rooms SET "SeatLayoutJSON" = coalesce(v_arg1->>'SeatLayoutJSON', '') WHERE "RoomID" = v_id;
    RETURN jsonb_build_object('success', true, 'message', 'Denah tempat duduk ruang berhasil disimpan!');

  ELSIF p_action = 'saveSupervisor' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id := trim(coalesce(v_arg1->>'SupervisorID', ''));
    v_txt := trim(coalesce(v_arg1->>'FullName', ''));
    v_txt2 := trim(coalesce(v_arg1->>'Username', ''));
    v_id2 := trim(coalesce(v_arg1->>'RoomID', ''));
    IF v_txt = '' OR v_txt2 = '' THEN
      RETURN jsonb_build_object('success', false, 'message', 'Nama pengawas dan username wajib diisi.');
    END IF;
    v_obj := jsonb_build_object(
      'rmName',
      CASE WHEN v_id2 <> ''
        THEN coalesce((SELECT NULLIF(trim("RoomName"), '') FROM public.rooms WHERE "RoomID" = v_id2 LIMIT 1), 'Semua Ruang')
        ELSE 'Semua Ruang' END
    );

    IF v_id <> '' THEN
      IF EXISTS(SELECT 1 FROM public.users WHERE lower("Username") = lower(v_txt2) AND "RefID" <> v_id) THEN
        RETURN jsonb_build_object('success', false, 'message', 'Username sudah digunakan akun lain.');
      END IF;
      UPDATE public.supervisors SET
        "FullName" = v_txt,
        "Username" = v_txt2,
        "RoomID" = v_id2,
        "RoomName" = v_obj->>'rmName',
        "Phone" = trim(coalesce(v_arg1->>'Phone', ''))
      WHERE "SupervisorID" = v_id;

      IF trim(coalesce(v_arg1->>'Password', '')) <> '' THEN
        UPDATE public.users SET "Username" = v_txt2, "FullName" = v_txt, "PasswordHash" = public.cbt_hash_password(v_arg1->>'Password')
        WHERE "RefID" = v_id AND "Role" = 'GURU';
      ELSE
        UPDATE public.users SET "Username" = v_txt2, "FullName" = v_txt
        WHERE "RefID" = v_id AND "Role" = 'GURU';
      END IF;
      RETURN jsonb_build_object('success', true, 'SupervisorID', v_id, 'message', 'Data pengawas ruang berhasil diperbarui.');
    ELSE
      IF trim(coalesce(v_arg1->>'Password', '')) = '' THEN
        RETURN jsonb_build_object('success', false, 'message', 'Password wajib diisi untuk pengawas baru.');
      END IF;
      IF EXISTS(SELECT 1 FROM public.users WHERE lower("Username") = lower(v_txt2)) THEN
        RETURN jsonb_build_object('success', false, 'message', 'Username sudah digunakan akun lain. Gunakan username berbeda.');
      END IF;
      v_id := public.cbt_gen_id('SUP');
      INSERT INTO public.supervisors ("SupervisorID","FullName","Username","RoomID","RoomName","Phone")
      VALUES (v_id, v_txt, v_txt2, v_id2, v_obj->>'rmName', trim(coalesce(v_arg1->>'Phone', '')));
      INSERT INTO public.users ("UserID","Username","PasswordHash","Role","RefID","FullName","IsActive")
      VALUES (public.cbt_gen_id('USR'), v_txt2, public.cbt_hash_password(v_arg1->>'Password'), 'GURU', v_id, v_txt, 'TRUE');
      RETURN jsonb_build_object('success', true, 'SupervisorID', v_id, 'message', 'Pengawas ruang baru berhasil ditambahkan.');
    END IF;

  ELSIF p_action = 'deleteSupervisor' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    PERFORM public.cbt_require_admin(v_session);
    v_id := trim(coalesce(p_args->>1, ''));
    DELETE FROM public.supervisors WHERE "SupervisorID" = v_id;
    IF NOT EXISTS(SELECT 1 FROM public.teachers WHERE "TeacherID" = v_id AND coalesce("NIP", '') NOT LIKE 'PROCTOR:%') THEN
      DELETE FROM public.user_sessions us USING public.users u
      WHERE us."UserID" = u."UserID" AND u."RefID" = v_id AND u."Role" = 'GURU';
      DELETE FROM public.users WHERE "RefID" = v_id AND "Role" = 'GURU';
      DELETE FROM public.teachers WHERE "TeacherID" = v_id AND coalesce("NIP", '') LIKE 'PROCTOR:%';
    END IF;
    RETURN jsonb_build_object('success', true, 'message', 'Pengawas ruang berhasil dihapus.');

  -- ======================== 10. v6.1 GABUNGAN CBT GAS ========================
  ELSIF p_action = 'addParticipantTime' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_cnt := GREATEST(1, LEAST(120, coalesce(NULLIF(trim(coalesce(v_arg1->>'minutes', '')), '')::int, 10)));
    v_arr := '[]'::jsonb;
    IF jsonb_typeof(v_arg1->'participantIds') = 'array' THEN
      v_arr := v_arg1->'participantIds';
    ELSIF trim(coalesce(v_arg1->>'examId', '')) <> '' THEN
      SELECT coalesce(jsonb_agg("ParticipantID"), '[]'::jsonb) INTO v_arr FROM public.exam_participants
      WHERE "ExamID" = trim(v_arg1->>'examId') AND "Status" = 'IN_PROGRESS';
    END IF;
    -- Pada ujian bersubtes, waktu ditambahkan ke subtes yang sedang berjalan
    FOR v_txt IN SELECT val FROM jsonb_array_elements_text(v_arr) val ORDER BY val LOOP
      PERFORM public.cbt_majukan_subtes(v_txt);
    END LOOP;
    UPDATE public.exam_participants SET "ServerDeadline" = "ServerDeadline" + make_interval(mins => v_cnt),
      "SectionDeadline" = "SectionDeadline" + make_interval(mins => v_cnt)
    WHERE "Status" = 'IN_PROGRESS' AND "ParticipantID" IN (SELECT val FROM jsonb_array_elements_text(v_arr) val)
      AND ("ExamID" IN (SELECT "ExamID" FROM public.exams e WHERE public.cbt_is_admin(v_session) OR public.cbt_is_guru_kelas(v_session) OR e."SubjectID" = ANY(public.cbt_allowed_subjects(v_session))));
    GET DIAGNOSTICS v_cnt2 = ROW_COUNT;
    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'ADD_TIME', 'Tambah waktu ' || v_cnt || ' menit untuk ' || v_cnt2 || ' peserta');
    RETURN jsonb_build_object('success', true, 'updated', v_cnt2, 'message', 'Waktu ' || v_cnt2 || ' peserta ditambah ' || v_cnt || ' menit.');

  ELSIF p_action = 'resetExamForStudents' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id := trim(coalesce(v_arg1->>'examId', ''));
    IF v_id = '' OR jsonb_typeof(v_arg1->'studentIds') <> 'array' OR jsonb_array_length(v_arg1->'studentIds') = 0 THEN
      RETURN jsonb_build_object('success', false, 'message', 'Pilih ujian dan minimal satu siswa.');
    END IF;
    IF jsonb_array_length(v_arg1->'studentIds') > 500 THEN
      RETURN jsonb_build_object('success', false, 'message', 'Maksimal 500 siswa sekali reset.');
    END IF;
    SELECT * INTO v_exam FROM public.exams WHERE "ExamID" = v_id LIMIT 1;
    IF NOT FOUND THEN RETURN jsonb_build_object('success', false, 'message', 'Ujian tidak ditemukan.'); END IF;
    PERFORM public.cbt_assert_subject_allowed(v_session, v_exam."SubjectID");
    SELECT coalesce(jsonb_agg("ParticipantID"), '[]'::jsonb) INTO v_arr FROM public.exam_participants
    WHERE "ExamID" = v_id AND "StudentID" IN (SELECT val FROM jsonb_array_elements_text(v_arg1->'studentIds') val);
    DELETE FROM public.cheat_logs WHERE "ParticipantID" IN (SELECT val FROM jsonb_array_elements_text(v_arr) val);
    DELETE FROM public.answers WHERE "ParticipantID" IN (SELECT val FROM jsonb_array_elements_text(v_arr) val);
    DELETE FROM public.results WHERE "ParticipantID" IN (SELECT val FROM jsonb_array_elements_text(v_arr) val);
    DELETE FROM public.exam_participants WHERE "ParticipantID" IN (SELECT val FROM jsonb_array_elements_text(v_arr) val);
    DELETE FROM public.user_sessions us USING public.users u
    WHERE us."UserID" = u."UserID" AND u."Role" = 'SISWA' AND u."RefID" IN (SELECT val FROM jsonb_array_elements_text(v_arg1->'studentIds') val);
    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'RESET_EXAM_STUDENTS', 'Reset ujian ' || v_exam."ExamTitle" || ' untuk ' || jsonb_array_length(v_arr) || ' peserta');
    RETURN jsonb_build_object('success', true, 'reset', jsonb_array_length(v_arr), 'message', 'Ujian ' || jsonb_array_length(v_arr) || ' siswa direset. Mereka dapat mengerjakan lagi sesuai jadwal dan batas percobaan.');

  ELSIF p_action = 'recalcExamScores' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_id := trim(coalesce(p_args->>1, ''));
    IF v_id = '' THEN RETURN jsonb_build_object('success', false, 'message', 'Pilih ujian terlebih dahulu.'); END IF;
    SELECT * INTO v_exam FROM public.exams WHERE "ExamID" = v_id LIMIT 1;
    IF NOT FOUND THEN RETURN jsonb_build_object('success', false, 'message', 'Ujian tidak ditemukan.'); END IF;
    PERFORM public.cbt_assert_subject_allowed(v_session, v_exam."SubjectID");
    v_cnt := 0; v_cnt2 := 0;
    FOR v_txt IN SELECT "ParticipantID" FROM public.results WHERE "ExamID" = v_id LOOP
      v_cnt := v_cnt + 1;
      IF public.cbt_recalc_participant(v_txt) THEN v_cnt2 := v_cnt2 + 1; END IF;
    END LOOP;
    INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
    VALUES (public.cbt_gen_id('LOG'), v_now, v_session->>'UserID', v_session->>'Username', v_session->>'Role', 'RECALC_SCORES', 'Hitung ulang nilai ' || v_exam."ExamTitle" || ' (' || v_cnt2 || ' peserta)');
    RETURN jsonb_build_object('success', true, 'checked', v_cnt, 'recalculated', v_cnt2, 'message', 'Nilai ' || v_cnt2 || ' peserta dihitung ulang dari jawaban tersimpan dan kunci pada snapshot ujian.');

  ELSIF p_action = 'autoHealMissingOptions' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    v_cnt := public.cbt_auto_heal_missing_options();
    RETURN jsonb_build_object('success', true, 'restoredRows', v_cnt, 'message', 'Auto-heal selesai (' || v_cnt || ' baris opsi dipulihkan).');

  ELSE
    RETURN jsonb_build_object('success', false, 'message', 'Action tidak dikenali: ' || coalesce(p_action, 'NULL'));
  END IF;
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('success', false, 'message', SQLERRM);
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_assert_subject_allowed(p_sess jsonb, p_sid text)
 RETURNS void
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
BEGIN
  IF public.cbt_is_admin(p_sess) OR public.cbt_is_guru_kelas(p_sess) THEN RETURN; END IF;
  IF coalesce(trim(p_sid), '') = '' OR NOT (trim(p_sid) = ANY(public.cbt_allowed_subjects(p_sess))) THEN
    RAISE EXCEPTION 'Akses Ditolak: Anda hanya dapat mengelola mata pelajaran yang Anda ampu.';
  END IF;
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_auto_heal_missing_options()
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ins INT := 0;
BEGIN
  INSERT INTO public.question_options (
    "OptionID", "QuestionID", "OptionLabel", "OptionText", "OptionImageURL", "PairText", "IsCorrect"
  )
  SELECT
    coalesce(NULLIF(trim(opt->>'OptionID'), ''), public.cbt_gen_id('OPT')) AS "OptionID",
    src."QuestionID",
    coalesce(NULLIF(trim(opt->>'OptionLabel'), ''), chr(64 + ord::int)) AS "OptionLabel",
    coalesce(opt->>'OptionText', '') AS "OptionText",
    coalesce(opt->>'OptionImageURL', '') AS "OptionImageURL",
    coalesce(opt->>'PairText', '') AS "PairText",
    CASE WHEN public.cbt_is_true(opt->>'IsCorrect') THEN 'TRUE' ELSE 'FALSE' END AS "IsCorrect"
  FROM (
    SELECT DISTINCT ON (eq."QuestionID")
      eq."QuestionID",
      eq."QuestionSnapshotJSON"::jsonb AS snap
    FROM public.exam_questions eq
    INNER JOIN public.questions q ON q."QuestionID" = eq."QuestionID"
    WHERE q."QuestionType" IN ('PG', 'PGK', 'MENJODOHKAN', 'BENAR_SALAH')
      AND NOT EXISTS (
        SELECT 1 FROM public.question_options o WHERE o."QuestionID" = q."QuestionID"
      )
      AND eq."QuestionSnapshotJSON" IS NOT NULL
      AND left(trim(eq."QuestionSnapshotJSON"), 1) = '{'
      AND jsonb_typeof((eq."QuestionSnapshotJSON"::jsonb)->'Options') = 'array'
      AND jsonb_array_length((eq."QuestionSnapshotJSON"::jsonb)->'Options') > 0
    ORDER BY eq."QuestionID"
  ) src
  CROSS JOIN LATERAL jsonb_array_elements(src.snap->'Options') WITH ORDINALITY AS t(opt, ord)
  ON CONFLICT ("OptionID") DO NOTHING;

  GET DIAGNOSTICS v_ins = ROW_COUNT;
  RETURN v_ins;
EXCEPTION WHEN OTHERS THEN
  RETURN 0;
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_batas_esai()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
DECLARE
  jatah NUMERIC; maks NUMERIC;
BEGIN
  SELECT CASE WHEN EXISTS (SELECT 1 FROM exam_questions q WHERE q."ExamID" = e."ExamID" AND q."QuestionSnapshotJSON"::jsonb->>'QuestionType' <> 'ESSAY')
                AND coalesce(e."MaxNonEssayScore", 100) > 0 AND coalesce(e."MaxNonEssayScore", 100) < 100
              THEN 100 - e."MaxNonEssayScore" ELSE 100 END::numeric
    INTO jatah FROM exams e WHERE e."ExamID" = NEW."ExamID";

  SELECT trunc(jatah * sum(w) FILTER (WHERE qid = NEW."QuestionID") / nullif(sum(w), 0), 2) INTO maks
  FROM (SELECT "QuestionID" AS qid, greatest(1, coalesce(("QuestionSnapshotJSON"::jsonb->>'Weight')::numeric, 1)) AS w
        FROM exam_questions WHERE "ExamID" = NEW."ExamID" AND "QuestionSnapshotJSON"::jsonb->>'QuestionType' = 'ESSAY') x;

  IF NEW."ScoreObtained" < 0 OR NEW."ScoreObtained" > maks THEN
    RAISE EXCEPTION 'Skor esai harus 0 - %', maks;
  END IF;
  NEW."MaxScore" := coalesce(maks, NEW."MaxScore");
  RETURN NEW;
END $function$;

CREATE OR REPLACE FUNCTION public.cbt_boleh_coba(p_jenis text, p_nama text)
 RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public'
AS $function$
-- Paling banyak 10 kegagalan per akun dari satu alamat internet, dan 200 per akun dari semua alamat, tiap 15 menit.
DECLARE
  h jsonb := coalesce(nullif(current_setting('request.headers', true), ''), '{}')::jsonb;
  v_ip text := coalesce(h->>'cf-connecting-ip', split_part(h->>'x-forwarded-for', ',', 1), '');
  v_nama text := p_jenis || ':' || lower(left(trim(p_nama), 100));
BEGIN
  DELETE FROM public.cbt_gagal_masuk WHERE waktu < now() - interval '15 minutes';
  RETURN (SELECT count(*) < 200 AND count(*) FILTER (WHERE ip = v_ip) < 10 FROM public.cbt_gagal_masuk WHERE nama = v_nama);
END $function$;

CREATE OR REPLACE FUNCTION public.cbt_catat_gagal(p_jenis text, p_nama text)
 RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public'
AS $function$
DECLARE
  h jsonb := coalesce(nullif(current_setting('request.headers', true), ''), '{}')::jsonb;
BEGIN
  INSERT INTO public.cbt_gagal_masuk (nama, ip) VALUES (
    p_jenis || ':' || lower(left(trim(p_nama), 100)),
    coalesce(h->>'cf-connecting-ip', split_part(h->>'x-forwarded-for', ',', 1), ''));
END $function$;

CREATE OR REPLACE FUNCTION public.cbt_check_exam_open(p_exam exams)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_tz_code TEXT := public.cbt_get_tz_code();
  v_offset TEXT := public.cbt_get_tz_offset();
  v_start TIMESTAMPTZ;
  v_end TIMESTAMPTZ;
BEGIN
  IF p_exam."Status" = 'Draft' THEN
    RETURN jsonb_build_object('open', false, 'reason', 'Ujian masih berstatus Draft.');
  END IF;
  IF p_exam."Status" = 'Selesai' THEN
    RETURN jsonb_build_object('open', false, 'reason', 'Ujian telah ditutup oleh Guru.');
  END IF;

  v_start := (p_exam."ExamDate" || ' ' || left(p_exam."StartTime", 5) || ':00' || v_offset)::timestamptz;
  v_end   := (coalesce(nullif(p_exam."EndDate", ''), p_exam."ExamDate") || ' ' || left(p_exam."EndTime", 5) || ':59' || v_offset)::timestamptz;

  IF NOW() < v_start THEN
    RETURN jsonb_build_object('open', false, 'reason', 'Belum dimulai (Mulai: ' || p_exam."ExamDate" || ' ' || left(p_exam."StartTime",5) || ' ' || v_tz_code || ').');
  END IF;
  IF NOW() > v_end THEN
    RETURN jsonb_build_object('open', false, 'reason', 'Batas waktu jadwal ujian telah berakhir.');
  END IF;
  RETURN jsonb_build_object('open', true, 'reason', 'Ujian sedang berlangsung.');
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_durasi_subtes(p_sections text, p_no integer)
 RETURNS interval
 LANGUAGE sql
 IMMUTABLE
AS $function$
  SELECT make_interval(secs => (p_sections::jsonb->(p_no - 1)->>'Minutes')::double precision * 60);
$function$;

CREATE OR REPLACE FUNCTION public.cbt_gen_id(p_prefix text)
 RETURNS text
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT p_prefix || '-' || upper(encode(gen_random_bytes(5), 'hex'));
$function$;

CREATE OR REPLACE FUNCTION public.cbt_get_public_settings()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_map JSONB := '{}'::jsonb;
  r RECORD;
BEGIN
  FOR r IN SELECT "Key", "Value" FROM public.settings LOOP
    v_map := jsonb_set(v_map, ARRAY[r."Key"], to_jsonb(coalesce(r."Value", '')));
  END LOOP;
  RETURN jsonb_build_object(
    'SCHOOL_NAME',    coalesce(v_map->>'SCHOOL_NAME', 'Tryout UTBK-SNBT'),
    'SCHOOL_LOGO',    coalesce(v_map->>'SCHOOL_LOGO', 'icon-192.png'),
    'SCHOOL_ADDRESS', coalesce(v_map->>'SCHOOL_ADDRESS', ''),
    'PRINCIPAL_NAME', coalesce(v_map->>'PRINCIPAL_NAME', '-'),
    'PRINCIPAL_NIP',  coalesce(v_map->>'PRINCIPAL_NIP', '-'),
    'ACADEMIC_YEAR',           coalesce(v_map->>'ACADEMIC_YEAR', '2026/2027'),
    'SEMESTER',                coalesce(v_map->>'SEMESTER', 'Ganjil'),
    'TIMEZONE',                coalesce(v_map->>'TIMEZONE', 'WIB'),
    'SCHOOL_CITY',             coalesce(v_map->>'SCHOOL_CITY', ''),
    'LETTERHEAD_MODE',         coalesce(v_map->>'LETTERHEAD_MODE', 'STANDARD'),
    'SCHOOL_LETTERHEAD_IMAGE', coalesce(v_map->>'SCHOOL_LETTERHEAD_IMAGE', ''),
    'EXAM_PORTAL_URL',         coalesce(v_map->>'EXAM_PORTAL_URL', ''),
    'LOGIN_BANNER_IMAGE',      coalesce(v_map->>'LOGIN_BANNER_IMAGE', '')
  );
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_get_tz_code()
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_code TEXT;
BEGIN
  SELECT "Value" INTO v_code FROM public.settings WHERE "Key" = 'TIMEZONE' LIMIT 1;
  IF upper(coalesce(v_code, 'WIB')) IN ('WIB', 'WITA', 'WIT') THEN RETURN upper(v_code); END IF;
  RETURN 'WIB';
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_get_tz_iana()
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_code TEXT;
BEGIN
  SELECT "Value" INTO v_code FROM public.settings WHERE "Key" = 'TIMEZONE' LIMIT 1;
  IF upper(coalesce(v_code, 'WIB')) = 'WITA' THEN RETURN 'Asia/Makassar'; END IF;
  IF upper(coalesce(v_code, 'WIB')) = 'WIT' THEN RETURN 'Asia/Jayapura'; END IF;
  RETURN 'Asia/Jakarta';
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_get_tz_offset()
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_code TEXT := public.cbt_get_tz_code();
BEGIN
  IF v_code = 'WITA' THEN RETURN '+08:00'; END IF;
  IF v_code = 'WIT' THEN RETURN '+09:00'; END IF;
  RETURN '+07:00';
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_grade_question(p_snap jsonb, p_stu_ans jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
DECLARE
  v_w DOUBLE PRECISION := coalesce((p_snap->>'Weight')::double precision, 1);
  v_t TEXT := coalesce(p_snap->>'QuestionType', 'PG');
  v_mode TEXT := coalesce(p_snap->>'ScoringMode', 'PARTIAL');
  v_key JSONB := p_snap->'AnswerKey';
  v_ok BOOLEAN;
  v_k_arr TEXT[];
  v_s_arr TEXT[];
  v_corr INT := 0;
  v_wrong INT := 0;
  v_tot INT := 0;
  v_sc DOUBLE PRECISION := 0;
  v_lbl TEXT;
  v_kv TEXT;
  v_sv TEXT;
BEGIN
  IF v_t = 'ESSAY' THEN
    RETURN jsonb_build_object(
      'score', 0, 'max', v_w, 'full', false,
      'empty', (p_stu_ans IS NULL OR jsonb_typeof(p_stu_ans) = 'null' OR trim(coalesce(p_stu_ans #>> '{}', '')) = ''),
      'manual', true
    );
  END IF;

  IF p_stu_ans IS NULL OR jsonb_typeof(p_stu_ans) = 'null'
     OR (jsonb_typeof(p_stu_ans) = 'string' AND trim(p_stu_ans #>> '{}') = '')
     OR (jsonb_typeof(p_stu_ans) = 'array' AND jsonb_array_length(p_stu_ans) = 0)
     OR (jsonb_typeof(p_stu_ans) = 'object' AND p_stu_ans = '{}'::jsonb) THEN
    RETURN jsonb_build_object('score', 0, 'max', v_w, 'full', false, 'empty', true, 'manual', false);
  END IF;

  IF v_t = 'PG' THEN
    v_ok := upper(trim(p_stu_ans #>> '{}')) = upper(trim(v_key #>> '{}'));
    RETURN jsonb_build_object('score', CASE WHEN v_ok THEN v_w ELSE 0 END, 'max', v_w, 'full', v_ok, 'empty', false, 'manual', false);
  END IF;

  IF v_t = 'ISIAN' THEN
    v_sv := left(p_stu_ans #>> '{}', 200);
    IF public.cbt_teks_isian(v_sv) = '' THEN
      RETURN jsonb_build_object('score', 0, 'max', v_w, 'full', false, 'empty', true, 'manual', false);
    END IF;
    v_ok := EXISTS (
      SELECT 1 FROM jsonb_array_elements_text(CASE WHEN jsonb_typeof(v_key) = 'array' THEN v_key ELSE '[]'::jsonb END) AS val
      WHERE public.cbt_teks_isian(val) = public.cbt_teks_isian(v_sv) OR public.cbt_angka_isian(val) && public.cbt_angka_isian(v_sv)
    );
    RETURN jsonb_build_object('score', CASE WHEN v_ok THEN v_w ELSE 0 END, 'max', v_w, 'full', v_ok, 'empty', false, 'manual', false);
  END IF;

  IF v_t = 'PGK' THEN
    SELECT coalesce(array_agg(upper(trim(val))), ARRAY[]::text[]) INTO v_k_arr
    FROM jsonb_array_elements_text(CASE WHEN jsonb_typeof(v_key) = 'array' THEN v_key ELSE '[]'::jsonb END) AS val;

    SELECT coalesce(array_agg(upper(trim(val))), ARRAY[]::text[]) INTO v_s_arr
    FROM jsonb_array_elements_text(CASE WHEN jsonb_typeof(p_stu_ans) = 'array' THEN p_stu_ans ELSE jsonb_build_array(p_stu_ans #>> '{}') END) AS val;

    SELECT count(*) INTO v_corr FROM unnest(v_s_arr) s WHERE s = ANY(v_k_arr);
    SELECT count(*) INTO v_wrong FROM unnest(v_s_arr) s WHERE NOT (s = ANY(v_k_arr));
    v_ok := (v_corr = coalesce(array_length(v_k_arr, 1), 0) AND v_wrong = 0);

    IF v_mode = 'FULL' THEN
      v_sc := CASE WHEN v_ok THEN v_w ELSE 0 END;
    ELSE
      v_sc := round((GREATEST(0::double precision, (v_corr - v_wrong)::double precision / GREATEST(1, coalesce(array_length(v_k_arr, 1), 1))) * v_w)::numeric, 2)::double precision;
    END IF;
    RETURN jsonb_build_object('score', v_sc, 'max', v_w, 'full', v_ok, 'empty', false, 'manual', false);
  END IF;

  IF v_t IN ('MENJODOHKAN', 'BENAR_SALAH') THEN
    FOR v_lbl, v_kv IN SELECT key, value FROM jsonb_each_text(CASE WHEN jsonb_typeof(v_key) = 'object' THEN v_key ELSE '{}'::jsonb END) LOOP
      -- v6.1: baris pernyataan yang kosong tidak ikut dinilai (data lama ikut diperbaiki)
      IF v_t = 'BENAR_SALAH' AND jsonb_typeof(p_snap->'Options') = 'array' AND EXISTS (
           SELECT 1 FROM jsonb_array_elements(p_snap->'Options') o
           WHERE (o->>'OptionLabel') = v_lbl AND public.cbt_is_blank(o->>'OptionText') AND coalesce(o->>'OptionImageURL', '') = ''
         ) THEN
        CONTINUE;
      END IF;
      v_tot := v_tot + 1;
      v_sv := coalesce(p_stu_ans->>v_lbl, '');
      IF lower(trim(v_sv)) = lower(trim(v_kv)) AND trim(v_kv) <> '' THEN
        v_corr := v_corr + 1;
      END IF;
    END LOOP;
    IF v_tot > 0 THEN
      v_sc := round(((v_corr::double precision / v_tot) * v_w)::numeric, 2)::double precision;
    END IF;
    RETURN jsonb_build_object('score', v_sc, 'max', v_w, 'full', (v_tot > 0 AND v_corr = v_tot), 'empty', false, 'manual', false);
  END IF;

  RETURN jsonb_build_object('score', 0, 'max', v_w, 'full', false, 'empty', true, 'manual', false);
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_hash_password(p_plain text)
 RETURNS text LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO 'public', 'extensions'
AS $function$
  -- Kunci acak dibuat saat pemasangan, jadi tidak pernah ada di repo dan berbeda di setiap proyek.
  SELECT encode(hmac(trim(coalesce(p_plain, '')), (SELECT nilai FROM public.cbt_rahasia WHERE nama = 'kunci_sandi'), 'sha256'), 'hex');
$function$;

CREATE OR REPLACE FUNCTION public.cbt_hitung_subtes(p_part exam_participants)
 RETURNS exam_participants
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'public'
AS $function$
-- Subtes yang seharusnya berjalan sekarang. Waktu terus berjalan walau peserta keluar, dan nomor subtes hanya bisa naik.
BEGIN
  IF coalesce(p_part."SectionNumber", 0) > 0 AND p_part."Status" = 'IN_PROGRESS' THEN
    WHILE NOW() >= p_part."SectionDeadline" AND p_part."SectionNumber" < jsonb_array_length(p_part."SectionsJSON"::jsonb) LOOP
      p_part."SectionNumber" := p_part."SectionNumber" + 1;
      p_part."SectionDeadline" := p_part."SectionDeadline" + public.cbt_durasi_subtes(p_part."SectionsJSON", p_part."SectionNumber");
    END LOOP;
  END IF;
  RETURN p_part;
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_is_admin(p_sess jsonb)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
  SELECT coalesce((p_sess->>'IsAdmin')::boolean, false)
      OR lower(coalesce(p_sess->>'Username', '')) = 'admin'
      OR upper(trim(coalesce(p_sess->>'SubjectIDs', ''))) = 'ALL';
$function$;

CREATE OR REPLACE FUNCTION public.cbt_is_blank(p_val text)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
  SELECT coalesce(p_val, '') ~ '^[[:space:]_.–—-]*$';
$function$;

CREATE OR REPLACE FUNCTION public.cbt_is_guru_kelas(p_sess jsonb)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
  SELECT NOT public.cbt_is_admin(p_sess)
     AND upper(trim(coalesce(p_sess->>'TeacherMode', 'GURU_MAPEL'))) = 'GURU_KELAS';
$function$;

CREATE OR REPLACE FUNCTION public.cbt_is_true(p_val text)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
  SELECT upper(trim(coalesce(p_val, ''))) IN ('TRUE', '1', 'YES', 'ON', 'T');
$function$;

CREATE OR REPLACE FUNCTION public.cbt_majukan_subtes(p_pid text)
 RETURNS exam_participants
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_part public.exam_participants%ROWTYPE;
  v_lama INT;
BEGIN
  SELECT * INTO v_part FROM public.exam_participants WHERE "ParticipantID" = p_pid FOR UPDATE;
  v_lama := v_part."SectionNumber";
  v_part := public.cbt_hitung_subtes(v_part);
  IF v_part."SectionNumber" IS DISTINCT FROM v_lama THEN
    UPDATE public.exam_participants SET "SectionNumber" = v_part."SectionNumber", "SectionDeadline" = v_part."SectionDeadline"
    WHERE "ParticipantID" = p_pid;
  END IF;
  RETURN v_part;
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_muat_ujian(p_session jsonb, p_pid text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
-- Lembar soal untuk peserta. Pada ujian bersubtes hanya soal dan jawaban subtes yang sedang berjalan yang dikirim.
DECLARE
  v_session JSONB := p_session;
  v_part public.exam_participants%ROWTYPE;
  v_exam public.exams%ROWTYPE;
  v_id TEXT;
  v_txt TEXT;
  v_obj JSONB;
  v_res JSONB;
  v_arr JSONB;
  v_cnt INT;
  v_idx INT;
BEGIN
  v_part := public.cbt_majukan_subtes(p_pid);
  IF v_part."ParticipantID" IS NULL OR v_part."StudentID" IS DISTINCT FROM p_session->>'RefID' THEN
    RETURN jsonb_build_object('success', false, 'message', 'Sesi peserta tidak ditemukan.');
  END IF;
  IF v_part."Status" <> 'IN_PROGRESS' THEN
    RETURN jsonb_build_object('success', false, 'code', 'EXAM_CLOSED', 'message', 'Ujian sudah dikumpulkan.');
  END IF;
  v_id := v_part."ExamID";
  SELECT * INTO v_exam FROM public.exams WHERE "ExamID" = v_id;
  IF NOT FOUND THEN RETURN jsonb_build_object('success', false, 'message', 'Data ujian tidak ditemukan.'); END IF;

  v_cnt := GREATEST(0, ceil(extract(epoch from (coalesce(v_part."SectionDeadline", v_part."ServerDeadline") - NOW())))::int);
  IF v_cnt <= 0 THEN
    v_res := public.cbt_submit_exam_internal(v_session, v_part."ParticipantID", true);
    RETURN jsonb_build_object('success', false, 'autoSubmitted', true, 'message', 'Waktu pengerjaan telah habis dan jawaban dikumpulkan otomatis.', 'submitResult', v_res);
  END IF;

  -- Bangun soal tersanitasi (TANPA AnswerKey & TANPA Discussion)
  v_arr := '[]'::jsonb;
  v_idx := 0;
  FOR v_txt IN SELECT val FROM jsonb_array_elements_text(v_part."QuestionOrderJSON"::jsonb) val LOOP
    SELECT "QuestionSnapshotJSON"::jsonb INTO v_obj FROM public.exam_questions
    WHERE "ExamID" = v_id AND "QuestionID" = v_txt AND (v_part."SectionNumber" = 0 OR "SectionNumber" = v_part."SectionNumber") LIMIT 1;
    IF v_obj IS NULL THEN CONTINUE; END IF;
    v_idx := v_idx + 1;

    v_res := '[]'::jsonb;
    IF (v_obj->>'QuestionType') IN ('PG', 'PGK') THEN
      SELECT coalesce(jsonb_agg(jsonb_build_object(
        'OptionLabel', opt->>'OptionLabel',
        'OptionText', coalesce(opt->>'OptionText', ''),
        'OptionImageURL', coalesce(opt->>'OptionImageURL', '')
      ) ORDER BY ord.pos), '[]'::jsonb) INTO v_res
      FROM jsonb_array_elements_text(coalesce((v_part."OptionOrderJSON"::jsonb)->v_txt, '[]'::jsonb)) WITH ORDINALITY AS ord(lbl, pos)
      JOIN jsonb_array_elements(coalesce(v_obj->'Options', '[]'::jsonb)) opt ON (opt->>'OptionLabel') = ord.lbl;
    ELSIF (v_obj->>'QuestionType') IN ('MENJODOHKAN', 'BENAR_SALAH') THEN
      SELECT coalesce(jsonb_agg(jsonb_build_object(
        'OptionLabel', opt->>'OptionLabel',
        'OptionText', coalesce(opt->>'OptionText', ''),
        'OptionImageURL', coalesce(opt->>'OptionImageURL', '')
      )), '[]'::jsonb) INTO v_res
      FROM jsonb_array_elements(coalesce(v_obj->'Options', '[]'::jsonb)) opt
      -- v6.1: pernyataan kosong dan baris pengecoh (kiri kosong) tidak ditampilkan di kolom kiri
      WHERE NOT (public.cbt_is_blank(opt->>'OptionText') AND coalesce(opt->>'OptionImageURL', '') = '');
    END IF;

    v_arr := v_arr || jsonb_build_object(
      'Number', v_idx,
      'QuestionID', v_obj->>'QuestionID',
      'QuestionType', v_obj->>'QuestionType',
      'QuestionText', coalesce(v_obj->>'QuestionText', ''),
      'QuestionImageURL', coalesce(v_obj->>'QuestionImageURL', ''),
      'StimulusText', coalesce(v_obj->>'StimulusText', ''),
      'StimulusImageURL', coalesce(v_obj->>'StimulusImageURL', ''),
      'ImagePosition', coalesce(NULLIF(v_obj->>'ImagePosition', ''), 'bottom'),
      'Options', v_res,
      'MatchingChoices', CASE WHEN (v_obj->>'QuestionType') = 'MENJODOHKAN' THEN coalesce((v_part."OptionOrderJSON"::jsonb)->v_txt, '[]'::jsonb) ELSE '[]'::jsonb END
    );
  END LOOP;

  RETURN jsonb_build_object(
    'success', true,
    'participantId', v_part."ParticipantID",
    'exam', jsonb_build_object('ExamID', v_exam."ExamID", 'ExamTitle', v_exam."ExamTitle", 'SubjectName', v_exam."SubjectName", 'DurationMinutes', v_exam."DurationMinutes", 'QuestionCount', jsonb_array_length(v_arr), 'MaxCheatViolations', coalesce(v_exam."MaxCheatViolations", 0), 'RequireCamera', public.cbt_is_true(v_exam."RequireCamera"), 'MinSubmitMinutes', coalesce(v_exam."MinSubmitMinutes", 0)),
    'student', jsonb_build_object('FullName', v_session->>'FullName', 'NIS', v_session->>'NIS', 'ClassName', v_session->>'ClassName'),
    'remainingSeconds', v_cnt,
    'sectionNumber', v_part."SectionNumber",
    'sections', public.cbt_ringkas_subtes(v_part."SectionsJSON"),
    'questions', v_arr,
    'savedAnswers', coalesce((
      SELECT jsonb_object_agg(a."QuestionID", jsonb_build_object(
        'answer', CASE WHEN trim(coalesce(a."StudentAnswerJSON", '')) <> '' THEN a."StudentAnswerJSON"::jsonb ELSE 'null'::jsonb END,
        'isDoubt', public.cbt_is_true(a."IsDoubt")
      )) FROM public.answers a WHERE a."ParticipantID" = v_part."ParticipantID"
        AND (v_part."SectionNumber" = 0 OR EXISTS (SELECT 1 FROM public.exam_questions eq
             WHERE eq."ExamID" = v_id AND eq."QuestionID" = a."QuestionID" AND eq."SectionNumber" = v_part."SectionNumber"))
    ), '{}'::jsonb)
  );
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_now_str()
 RETURNS text
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT to_char(NOW() AT TIME ZONE public.cbt_get_tz_iana(), 'YYYY-MM-DD HH24:MI:SS');
$function$;

CREATE OR REPLACE FUNCTION public.cbt_rapikan_subtes(p_sections jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'public'
AS $function$
-- Memeriksa susunan subtes dari admin dan mengembalikannya dalam bentuk baku
DECLARE
  el JSONB;
  v_nama TEXT;
  v_jml TEXT;
  v_mnt TEXT;
  hasil JSONB := '[]'::jsonb;
BEGIN
  IF jsonb_array_length(p_sections) > 20 THEN RAISE EXCEPTION 'Paling banyak 20 subtes.'; END IF;
  FOR el IN SELECT * FROM jsonb_array_elements(p_sections) LOOP
    SELECT "SubjectName" INTO v_nama FROM public.subjects WHERE "SubjectID" = el->>'SubjectID';
    IF NOT FOUND THEN RAISE EXCEPTION 'Subtes tidak ditemukan. Muat ulang halaman lalu coba lagi.'; END IF;
    IF NOT EXISTS (SELECT 1 FROM public.question_banks WHERE "BankID" = el->>'BankID') THEN
      RAISE EXCEPTION 'Pilih naskah soal untuk %.', v_nama;
    END IF;
    IF hasil @> jsonb_build_array(jsonb_build_object('BankID', el->>'BankID')) THEN
      RAISE EXCEPTION 'Naskah untuk % sudah dipakai subtes lain.', v_nama;
    END IF;
    v_jml := coalesce(el->>'Count', '');
    v_mnt := coalesce(el->>'Minutes', '');
    IF v_jml !~ '^[0-9]{1,3}$' OR v_jml::int NOT BETWEEN 1 AND 200 THEN
      RAISE EXCEPTION 'Jumlah soal % harus 1 sampai 200.', v_nama;
    END IF;
    IF v_mnt !~ '^[0-9]{1,3}([.][0-9]{1,2})?$' OR v_mnt::numeric NOT BETWEEN 0.5 AND 300 THEN
      RAISE EXCEPTION 'Durasi % harus 0,5 sampai 300 menit.', v_nama;
    END IF;
    hasil := hasil || jsonb_build_object('SubjectID', el->>'SubjectID', 'SubjectName', v_nama, 'BankID', el->>'BankID',
      'Count', v_jml::int, 'Minutes', trim_scale(v_mnt::numeric));
  END LOOP;
  IF (SELECT sum((x->>'Minutes')::numeric) FROM jsonb_array_elements(hasil) x) > 330 THEN
    RAISE EXCEPTION 'Total durasi paling lama 330 menit.';
  END IF;
  RETURN hasil;
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_recalc_participant(p_pid text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_part public.exam_participants%ROWTYPE;
  v_exam public.exams%ROWTYPE;
  v_eq RECORD;
  v_snap JSONB;
  v_ans public.answers%ROWTYPE;
  v_has BOOLEAN;
  v_stu JSONB;
  v_grade JSONB;
  v_obt DOUBLE PRECISION := 0;
  v_max DOUBLE PRECISION := 0;
  v_corr INT := 0;
  v_wrong INT := 0;
  v_unans INT := 0;
  v_pend INT := 0;
  v_final DOUBLE PRECISION := 0;
BEGIN
  SELECT * INTO v_part FROM public.exam_participants WHERE "ParticipantID" = p_pid AND "Status" = 'SUBMITTED' LIMIT 1;
  IF NOT FOUND THEN RETURN false; END IF;
  SELECT * INTO v_exam FROM public.exams WHERE "ExamID" = v_part."ExamID" LIMIT 1;
  IF NOT FOUND THEN RETURN false; END IF;

  FOR v_eq IN SELECT * FROM public.exam_questions WHERE "ExamID" = v_part."ExamID" LOOP
    v_snap := v_eq."QuestionSnapshotJSON"::jsonb;
    SELECT * INTO v_ans FROM public.answers WHERE "ParticipantID" = p_pid AND "QuestionID" = v_eq."QuestionID" LIMIT 1;
    v_has := FOUND;

    IF coalesce(v_snap->>'QuestionType', '') = 'ESSAY' THEN
      -- Essay: bobot soal dihitung di total; belum dinilai = sementara (dihitung 0)
      v_max := v_max + greatest(0, coalesce((v_snap->>'Weight')::double precision, 1));
      IF v_has AND v_ans."IsCorrect" = 'GRADED' THEN
        v_obt := v_obt + coalesce(v_ans."ScoreObtained", 0);
      ELSE
        v_pend := v_pend + 1;
      END IF;
      CONTINUE;
    END IF;

    v_stu := NULL;
    IF v_has AND trim(coalesce(v_ans."StudentAnswerJSON", '')) <> '' THEN
      BEGIN v_stu := v_ans."StudentAnswerJSON"::jsonb; EXCEPTION WHEN OTHERS THEN v_stu := to_jsonb(v_ans."StudentAnswerJSON"); END;
    END IF;
    v_grade := public.cbt_grade_question(v_snap, v_stu);
    v_obt := v_obt + (v_grade->>'score')::double precision;
    v_max := v_max + (v_grade->>'max')::double precision;
    IF (v_grade->>'empty')::boolean THEN v_unans := v_unans + 1;
    ELSIF (v_grade->>'full')::boolean THEN v_corr := v_corr + 1;
    ELSE v_wrong := v_wrong + 1; END IF;
    IF v_has THEN
      UPDATE public.answers SET "ScoreObtained" = (v_grade->>'score')::double precision, "MaxScore" = (v_grade->>'max')::double precision,
        "IsCorrect" = CASE WHEN (v_grade->>'full')::boolean THEN 'TRUE' ELSE 'FALSE' END
      WHERE "AnswerID" = v_ans."AnswerID";
    END IF;
  END LOOP;

  -- Nilai akhir = total poin / total bobot semua soal x 100 (skala maks 100)
  IF v_max > 0 THEN
    v_final := round(((v_obt / v_max) * 100)::numeric, 2)::double precision;
  END IF;

  UPDATE public.results SET
    "TotalScoreObtained" = round(v_obt::numeric, 2)::double precision,
    "TotalMaxScore" = round(v_max::numeric, 2)::double precision,
    "FinalGrade" = v_final,
    "CorrectCount" = v_corr, "WrongCount" = v_wrong, "UnansweredCount" = v_unans,
    "IsProvisional" = CASE WHEN v_pend > 0 THEN 'TRUE' ELSE 'FALSE' END,
    "IsPassed" = CASE WHEN v_final >= coalesce(v_exam."KKM", 75) THEN 'TUNTAS' ELSE 'BELUM TUNTAS' END
  WHERE "ParticipantID" = p_pid;
  RETURN true;
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_require_admin(p_sess jsonb)
 RETURNS void
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
BEGIN
  -- Pengawas ruang boleh melihat data untuk monitoring, tetapi tidak boleh mengubah data admin.
  IF coalesce((p_sess->>'IsProctor')::boolean, false) OR NOT public.cbt_is_admin(p_sess) THEN
    RAISE EXCEPTION 'Akses Ditolak: Fitur ini hanya untuk Administrator.';
  END IF;
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_require_auth(p_token text, p_roles text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_sess JSONB;
  v_role TEXT;
BEGIN
  IF coalesce(trim(p_token), '') = '' THEN
    RAISE EXCEPTION 'Sesi tidak ditemukan. Silakan login kembali.';
  END IF;
  SELECT session_json, "Role" INTO v_sess, v_role
  FROM public.user_sessions
  WHERE token = p_token AND expires_at > NOW()
  LIMIT 1;

  IF v_sess IS NULL THEN
    RAISE EXCEPTION 'Sesi Anda telah berakhir. Silakan login kembali.';
  END IF;

  UPDATE public.user_sessions SET expires_at = NOW() + INTERVAL '6 hours' WHERE token = p_token;

  IF array_length(p_roles, 1) IS NOT NULL AND NOT (v_role = ANY(p_roles)) THEN
    RAISE EXCEPTION 'Akses Ditolak: Anda tidak memiliki izin untuk fitur ini.';
  END IF;
  RETURN v_sess;
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_ringkas_subtes(p_sections text)
 RETURNS jsonb
 LANGUAGE sql
 IMMUTABLE
AS $function$
  SELECT coalesce(jsonb_agg(jsonb_build_object('Name', el->>'SubjectName', 'Count', el->'Count', 'Minutes', el->'Minutes') ORDER BY n), '[]'::jsonb)
  FROM jsonb_array_elements(coalesce(nullif(p_sections, ''), '[]')::jsonb) WITH ORDINALITY t(el, n);
$function$;

CREATE OR REPLACE FUNCTION public.cbt_set_student_access(p_sid text, p jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  m text := upper(coalesce(p->>'AccessMode', ''));
  n integer := 0;
  tz text := public.cbt_get_tz_iana();
begin
  if m in ('DAYS', 'EXTEND') then
    if coalesce(p->>'AccessDays', '') !~ '^\d{1,4}$' or (p->>'AccessDays')::int not between 1 and 3650 then
      raise exception 'Masa aktif harus 1 sampai 3650 hari.';
    end if;
    n := (p->>'AccessDays')::int;
  end if;
  if m = 'NONE' then
    update public.students set "AccessDays" = 0, "ExpiresAt" = null where "StudentID" = p_sid;
  elsif m = 'DAYS' then
    update public.students set "AccessDays" = n, "ExpiresAt" = null where "StudentID" = p_sid;
  elsif m = 'DATE' then
    if coalesce(p->>'AccessUntil', '') !~ '^\d{4}-\d{2}-\d{2}$' then
      raise exception 'Tanggal akhir masa aktif tidak valid.';
    end if;
    update public.students set "AccessDays" = 0, "ExpiresAt" = public.cbt_akhir_hari((p->>'AccessUntil')::date)
     where "StudentID" = p_sid;
  elsif m = 'EXTEND' then
    update public.students
       set "ExpiresAt" = public.cbt_akhir_hari((greatest("ExpiresAt", now()) at time zone tz)::date + n)
     where "StudentID" = p_sid and "ExpiresAt" is not null;
    if not found then
      update public.students set "AccessDays" = "AccessDays" + n
       where "StudentID" = p_sid and coalesce("AccessDays", 0) > 0;
    end if;
  end if;
end $function$;

CREATE OR REPLACE FUNCTION public.cbt_set_student_packages(p_sid text, p_mode text, p_ids jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_old text[];
  v_new text[] := array(select jsonb_array_elements_text(coalesce(p_ids, '[]'::jsonb)));
begin
  if upper(coalesce(p_mode, '')) not in ('SET', 'ADD', 'REMOVE') then
    raise exception 'Pilihan pengaturan paket tidak valid.';
  end if;
  select string_to_array(coalesce("ExamIDs", ''), ',') into v_old from public.students where "StudentID" = p_sid;
  update public.students set "ExamIDs" = coalesce((
    select string_agg(e."ExamID", ',' order by e."ExamID") from public.exams e
    where case upper(p_mode)
      when 'SET' then e."ExamID" = any(v_new)
      when 'ADD' then e."ExamID" = any(v_old) or e."ExamID" = any(v_new)
      else e."ExamID" = any(v_old) and not (e."ExamID" = any(v_new))
    end
  ), '') where "StudentID" = p_sid;
end $function$;

CREATE OR REPLACE FUNCTION public.cbt_student_access(p_sid text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  s public.students%rowtype;
begin
  update public.students
     set "ExpiresAt" = public.cbt_akhir_hari((now() at time zone public.cbt_get_tz_iana())::date + "AccessDays")
   where "StudentID" = p_sid and "ExpiresAt" is null and coalesce("AccessDays", 0) > 0;
  select * into s from public.students where "StudentID" = p_sid;
  return jsonb_build_object(
    'active', s."ExpiresAt" is null or now() <= s."ExpiresAt",
    'expiresAt', s."ExpiresAt"
  );
end $function$;

CREATE OR REPLACE FUNCTION public.cbt_student_can_take(p_exam exams, p_sess jsonb)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.students s
    where s."StudentID" = p_sess->>'RefID'
      and (
        p_exam."ExamID" = any(string_to_array(coalesce(s."ExamIDs", ''), ','))
        or (
          string_to_array(coalesce(p_exam."ClassIDs", ''), ',') && array[s."ClassID", 'ALL']
          and not (s."StudentID" = any(string_to_array(coalesce(p_exam."ExcludedStudentIDs", ''), ',')))
        )
      )
  );
$function$;

CREATE OR REPLACE FUNCTION public.cbt_submit_exam_internal(p_session jsonb, p_pid text, p_is_auto boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_part public.exam_participants%ROWTYPE;
  v_exam public.exams%ROWTYPE;
  v_eq RECORD;
  v_snap JSONB;
  v_ans_map JSONB := '{}'::jsonb;
  v_ans_text TEXT;
  v_stu_ans JSONB;
  v_grade JSONB;
  v_tot_obt DOUBLE PRECISION := 0;
  v_tot_max DOUBLE PRECISION := 0;
  v_pend INT := 0;
  v_corr INT := 0;
  v_wrong INT := 0;
  v_unans INT := 0;
  v_final DOUBLE PRECISION := 0;
  v_passed TEXT;
  v_now TEXT := public.cbt_now_str();
  v_cid TEXT;
  v_res_id TEXT := public.cbt_gen_id('RES');
  v_res_obj JSONB;
  v_existing_res JSONB;
  v_sh_sc BOOLEAN;
  v_sh_di BOOLEAN;
BEGIN
  -- Dikunci supaya dua permintaan bersamaan tidak membuat dua hasil
  SELECT * INTO v_part FROM public.exam_participants WHERE "ParticipantID" = p_pid FOR UPDATE;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', false, 'message', 'Data peserta ujian tidak ditemukan.');
  END IF;

  IF v_part."Status" = 'SUBMITTED' THEN
    SELECT to_jsonb(r) INTO v_existing_res FROM public.results r WHERE r."ParticipantID" = p_pid LIMIT 1;
    RETURN jsonb_build_object('success', true, 'alreadySubmitted', true, 'result', v_existing_res);
  END IF;

  SELECT * INTO v_exam FROM public.exams WHERE "ExamID" = v_part."ExamID" LIMIT 1;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', false, 'message', 'Data ujian tidak ditemukan.');
  END IF;

  IF v_part."SectionNumber" > 0 THEN
    IF NOT p_is_auto AND coalesce(p_session->>'Role', '') = 'SISWA'
       AND (public.cbt_hitung_subtes(v_part))."SectionNumber" < jsonb_array_length(v_part."SectionsJSON"::jsonb) THEN
      RETURN jsonb_build_object('success', false, 'message', 'Ujian baru bisa dikumpulkan pada subtes terakhir.');
    END IF;
  ELSIF NOT p_is_auto AND coalesce(p_session->>'Role', '') = 'SISWA' AND coalesce(v_exam."MinSubmitMinutes", 0) > 0 THEN
    IF ((coalesce(v_exam."DurationMinutes", 60) * 60) - GREATEST(0, floor(extract(epoch from (v_part."ServerDeadline" - NOW())))::int)) < (v_exam."MinSubmitMinutes" * 60) THEN
      RETURN jsonb_build_object('success', false, 'message', 'Belum dapat mengumpulkan ujian. Minimal waktu pengerjaan adalah ' || v_exam."MinSubmitMinutes" || ' menit.');
    END IF;
  END IF;

  -- Baca jawaban sementara ke variabel JSONB agar kompatibel dengan PgBouncer Supabase
  SELECT coalesce(jsonb_object_agg("QuestionID", "StudentAnswerJSON"), '{}'::jsonb)
  INTO v_ans_map
  FROM public.answers
  WHERE "ParticipantID" = p_pid;

  DELETE FROM public.answers WHERE "ParticipantID" = p_pid;

  FOR v_eq IN SELECT * FROM public.exam_questions WHERE "ExamID" = v_part."ExamID" ORDER BY "OrderNumber" ASC LOOP
    v_snap := v_eq."QuestionSnapshotJSON"::jsonb;
    v_ans_text := v_ans_map->>(v_snap->>'QuestionID');
    v_stu_ans := NULL;
    IF v_ans_text IS NOT NULL AND trim(v_ans_text) <> '' THEN
      BEGIN
        v_stu_ans := v_ans_text::jsonb;
      EXCEPTION WHEN OTHERS THEN
        v_stu_ans := to_jsonb(v_ans_text);
      END;
    END IF;

    v_grade := public.cbt_grade_question(v_snap, v_stu_ans);

    IF (v_grade->>'manual')::boolean THEN
      v_tot_max := v_tot_max + (v_grade->>'max')::double precision; v_pend := v_pend + 1;
      IF (v_grade->>'empty')::boolean THEN v_unans := v_unans + 1; END IF;
      INSERT INTO public.answers ("AnswerID", "ParticipantID", "ExamID", "StudentID", "QuestionID", "StudentAnswerJSON", "IsDoubt", "ScoreObtained", "MaxScore", "IsCorrect", "UpdatedAt")
      VALUES (public.cbt_gen_id('ANS'), p_pid, v_part."ExamID", v_part."StudentID", v_snap->>'QuestionID', coalesce(v_ans_text, ''), 'FALSE', 0, (v_grade->>'max')::double precision, 'MANUAL', v_now);
    ELSE
      v_tot_obt := v_tot_obt + (v_grade->>'score')::double precision;
      v_tot_max := v_tot_max + (v_grade->>'max')::double precision;
      IF (v_grade->>'empty')::boolean THEN v_unans := v_unans + 1;
      ELSIF (v_grade->>'full')::boolean THEN v_corr := v_corr + 1;
      ELSE v_wrong := v_wrong + 1; END IF;

      INSERT INTO public.answers ("AnswerID", "ParticipantID", "ExamID", "StudentID", "QuestionID", "StudentAnswerJSON", "IsDoubt", "ScoreObtained", "MaxScore", "IsCorrect", "UpdatedAt")
      VALUES (public.cbt_gen_id('ANS'), p_pid, v_part."ExamID", v_part."StudentID", v_snap->>'QuestionID', coalesce(v_ans_text, ''), 'FALSE', (v_grade->>'score')::double precision, (v_grade->>'max')::double precision, CASE WHEN (v_grade->>'full')::boolean THEN 'TRUE' ELSE 'FALSE' END, v_now);
    END IF;
  END LOOP;

  IF v_tot_max > 0 THEN
    v_final := round(((v_tot_obt / v_tot_max) * 100)::numeric, 2)::double precision;
  END IF;
  v_passed := CASE WHEN v_final >= coalesce(v_exam."KKM", 75) THEN 'TUNTAS' ELSE 'BELUM TUNTAS' END;

  UPDATE public.exam_participants SET "SubmitTime" = v_now, "Status" = 'SUBMITTED' WHERE "ParticipantID" = p_pid;

  SELECT "ClassID" INTO v_cid FROM public.students WHERE "StudentID" = v_part."StudentID" LIMIT 1;

  INSERT INTO public.results ("ResultID", "ParticipantID", "ExamID", "StudentID", "NIS", "StudentName", "ClassID", "ClassName", "TotalScoreObtained", "TotalMaxScore", "FinalGrade", "CorrectCount", "WrongCount", "UnansweredCount", "IsPassed", "SubmitTime")
  VALUES (v_res_id, p_pid, v_part."ExamID", v_part."StudentID", v_part."NIS", v_part."StudentName", coalesce(v_cid, ''), v_part."ClassName", round(v_tot_obt::numeric, 2)::double precision, round(v_tot_max::numeric, 2)::double precision, v_final, v_corr, v_wrong, v_unans, v_passed, v_now);

  UPDATE public.results SET "IsProvisional" = CASE WHEN v_pend > 0 THEN 'TRUE' ELSE 'FALSE' END WHERE "ResultID" = v_res_id;
  SELECT to_jsonb(r) INTO v_res_obj FROM public.results r WHERE r."ResultID" = v_res_id LIMIT 1;
  v_sh_sc := public.cbt_is_true(v_exam."ShowScore");
  v_sh_di := public.cbt_is_true(v_exam."ShowDiscussion");

  INSERT INTO public.activity_logs ("LogID", "Timestamp", "UserID", "Username", "Role", "Action", "Details")
  VALUES (public.cbt_gen_id('LOG'), v_now, p_session->>'UserID', p_session->>'Username', p_session->>'Role', CASE WHEN p_is_auto THEN 'AUTO_SUBMIT_EXAM' ELSE 'SUBMIT_EXAM' END, v_exam."ExamTitle" || ' - Nilai: ' || v_final);

  RETURN jsonb_build_object(
    'success', true,
    'showScore', v_sh_sc,
    'showDiscussion', v_sh_di,
    'result', CASE WHEN v_sh_sc THEN v_res_obj ELSE jsonb_build_object('ExamTitle', v_exam."ExamTitle", 'SubmitTime', v_now, 'FinalGrade', 'Disembunyikan oleh Guru') END,
    'message', 'Ujian berhasil dikumpulkan!'
  );
END;
$function$;

CREATE OR REPLACE FUNCTION public.cbt_teks_isian(p_val text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$
  -- Huruf besar/kecil, spasi berlebih, spasi di sekitar angka dan tanda, serta titik di akhir tidak dibedakan
  SELECT rtrim(regexp_replace(regexp_replace(regexp_replace(regexp_replace(
    trim(lower(replace(replace(translate(coalesce(p_val, ''), '−–', '--'), chr(160), ' '), chr(8239), ' '))),
    '\s+', ' ', 'g'), '\s*([-+*/=:%(),.])\s*', '\1', 'g'), '([0-9]) (?=[^0-9])', '\1', 'g'), '([^0-9]) (?=[0-9])', '\1', 'g'), '.');
$function$;

CREATE OR REPLACE FUNCTION public.izin_unggah_berlaku(p_nama text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (select 1 from public.cbt_izin_unggah where nama = p_nama and berlaku_sampai > now());
$function$;

-- ===== HAK AKSES =====
-- Publik hanya boleh memanggil cbt_api. Semua tabel dan fungsi lain tertutup.
do $$
declare r record;
begin
  for r in select unnest(array['exams', 'activity_logs', 'answers', 'cbt_izin_unggah', 'cheat_logs', 'classes', 'exam_participants', 'exam_questions', 'item_analysis', 'question_banks', 'question_options', 'questions', 'results', 'rooms', 'settings', 'students', 'subjects', 'supervisors', 'teachers', 'user_sessions', 'users', 'cbt_rahasia', 'cbt_gagal_masuk']) as t loop
    execute format('alter table public.%I enable row level security', r.t);
    execute format('revoke all on public.%I from public, anon, authenticated', r.t);
  end loop;
  for r in select p.oid::regprocedure as f from pg_proc p
           where p.pronamespace = 'public'::regnamespace and (p.proname like 'cbt\_%' or p.proname = 'izin_unggah_berlaku') loop
    execute format('revoke all on function %s from public, anon, authenticated', r.f);
  end loop;
end $$;
grant usage on schema public to anon;
grant execute on function public.cbt_api(text, jsonb) to anon;
grant execute on function public.izin_unggah_berlaku(text) to anon;

-- ===== PENYIMPANAN GAMBAR =====
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('cbt-assets', 'cbt-assets', true, 10485760, array['image/png', 'image/jpeg', 'image/gif', 'image/webp'])
on conflict (id) do update set public = true, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;
drop policy if exists cbt_assets_izin_unggah on storage.objects;
create policy cbt_assets_izin_unggah on storage.objects for insert to public
  with check (bucket_id = 'cbt-assets' and public.izin_unggah_berlaku(name));

-- ===== DATA AWAL =====
insert into public.settings ("Key", "Value") values ('SCHOOL_NAME', 'Tryout UTBK-SNBT'), ('TIMEZONE', 'WIB') on conflict do nothing;
insert into public.subjects ("SubjectID", "SubjectCode", "SubjectName") values
  ('SUB-PU',  'PU',  'Penalaran Umum'),
  ('SUB-PPU', 'PPU', 'Pengetahuan dan Pemahaman Umum'),
  ('SUB-PBM', 'PBM', 'Pemahaman Bacaan dan Menulis'),
  ('SUB-PK',  'PK',  'Pengetahuan Kuantitatif'),
  ('SUB-LIP', 'LIP', 'Literasi Ilmu Pengetahuan'),
  ('SUB-LBE', 'LBE', 'Literasi dalam Bahasa Inggris'),
  ('SUB-PM',  'PM',  'Penalaran Matematika')
on conflict do nothing;
insert into public.classes ("ClassID", "ClassName", "GradeLevel") values
  ('CLS-SNBT', 'Pejuang SNBT', '12') on conflict do nothing;

create temp table if not exists hasil_pasang (urut int, keterangan text, nilai text);
truncate hasil_pasang;
do $$
declare
  v_sandi text := encode(extensions.gen_random_bytes(8), 'hex');
  v_kode  text := upper(encode(extensions.gen_random_bytes(10), 'hex'));
begin
  if exists (select 1 from public.users where "UserID" = 'USR-ADMIN01') then
    insert into hasil_pasang values (1, 'Status', 'Sudah pernah dipasang. Kata sandi admin tidak diubah.');
  else
    insert into public.teachers ("TeacherID", "FullName", "Username", "SubjectIDs") values ('TCH-ADMIN01', 'Administrator', 'admin', 'ALL');
    insert into public.users ("UserID", "Username", "PasswordHash", "Role", "RefID", "FullName", "IsActive")
    values ('USR-ADMIN01', 'admin', public.cbt_hash_password(v_sandi), 'GURU', 'TCH-ADMIN01', 'Administrator', 'TRUE');
    insert into public.settings ("Key", "Value") values ('ADMIN_RECOVERY_CODE', v_kode);
    insert into hasil_pasang values (1, 'Status', 'Pemasangan berhasil'), (2, 'Username admin', 'admin'),
      (3, 'Kata sandi admin', v_sandi), (4, 'Kode pemulihan', v_kode);
  end if;
end $$;

commit;

select keterangan, nilai from hasil_pasang order by urut;
