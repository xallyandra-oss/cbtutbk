-- 002: Perkiraan skor per subtes, peringkat, dan data kemajuan siswa.
-- Skor 0 sampai 1000. Soal Mudah berbobot 1, Sedang 2, Sukar 3 (dikalikan bobot soal). Jawaban salah tidak mengurangi skor.
-- Skor total = rata-rata skor semua subtes. Peringkat memakai percobaan pertama tiap siswa.
-- Jalankan sekali di Supabase SQL Editor, setelah 001. Aman diulang. Jika tidak cocok, semuanya batal otomatis.
begin;

-- Skor disimpan saat ujian dikumpulkan, supaya beranda siswa tetap ringan. Isinya selalu bisa dihitung ulang dari jawaban.
create table if not exists public.exam_scores (
  "ParticipantID" text primary key,
  "ExamID" text not null,
  "StudentID" text not null default '',
  "Score" integer not null,
  "Sections" jsonb not null default '[]'
);
create index if not exists idx_exam_scores_exam on public.exam_scores ("ExamID");
alter table public.exam_scores enable row level security;
revoke all on public.exam_scores from public, anon, authenticated;

create or replace function public.cbt_hitung_skor(p_pid text)
 returns void
 language sql
 security definer
 set search_path to 'public'
as $function$
  with peserta as (
    select r."ParticipantID" pid, r."ExamID" eid, r."StudentID" sid, e."SubjectID", e."SubjectName",
      coalesce(nullif(e."SectionsJSON", ''), '[]')::jsonb subtes
    from public.results r join public.exams e on e."ExamID" = r."ExamID"
    where r."ParticipantID" = p_pid limit 1
  ), soal as (
    select q."SectionNumber" no,
      greatest(0, coalesce((q.snap->>'Weight')::float8, 1))
        * case lower(q.snap->>'Difficulty') when 'mudah' then 1 when 'sukar' then 3 else 2 end bobot,
      case when a."MaxScore" > 0 then least(1, greatest(0, coalesce(a."ScoreObtained", 0) / a."MaxScore")) else 0 end nilai,
      coalesce(a."MaxScore" > 0 and a."ScoreObtained" >= a."MaxScore", false) benar
    from peserta p
    cross join lateral (select "QuestionID", "SectionNumber", "QuestionSnapshotJSON"::jsonb snap
                        from public.exam_questions where "ExamID" = p.eid) q
    left join lateral (select "ScoreObtained", "MaxScore" from public.answers
                       where "ParticipantID" = p.pid and "QuestionID" = q."QuestionID" limit 1) a on true
  ), bagian as (
    select no, coalesce(round((1000 * sum(bobot * nilai) / nullif(sum(bobot), 0))::numeric), 0)::int skor,
      count(*) filter (where benar) benar, count(*) jumlah
    from soal group by no
  )
  insert into public.exam_scores ("ParticipantID", "ExamID", "StudentID", "Score", "Sections")
  select p.pid, p.eid, coalesce(p.sid, ''), round(avg(b.skor))::int,
    jsonb_agg(jsonb_build_object(
      'SubjectID', case when b.no > 0 then p.subtes->(b.no - 1)->>'SubjectID' else p."SubjectID" end,
      'Name', case when b.no > 0 then p.subtes->(b.no - 1)->>'SubjectName' else p."SubjectName" end,
      'Score', b.skor, 'Correct', b.benar, 'Count', b.jumlah) order by b.no)
  from peserta p cross join bagian b
  group by p.pid, p.eid, p.sid
  on conflict ("ParticipantID") do update set "ExamID" = excluded."ExamID", "StudentID" = excluded."StudentID",
    "Score" = excluded."Score", "Sections" = excluded."Sections";
$function$;

-- Skor mengikuti tabel results: dikumpulkan, dihitung ulang, dipulihkan dari cadangan, atau dihapus.
create or replace function public.cbt_jaga_skor()
 returns trigger
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
begin
  if tg_op = 'DELETE' then
    delete from public.exam_scores where "ParticipantID" = old."ParticipantID";
    return old;
  end if;
  begin
    perform public.cbt_hitung_skor(new."ParticipantID");
  exception when others then
    -- Pengumpulan ujian tidak boleh gagal karena skor. Admin bisa menekan Hitung Ulang Nilai.
    raise warning 'Skor % belum terhitung: %', new."ParticipantID", sqlerrm;
  end;
  return new;
end;
$function$;
drop trigger if exists results_jaga_skor on public.results;
create trigger results_jaga_skor after insert or update or delete on public.results
  for each row execute function public.cbt_jaga_skor();

-- Peringkat satu ujian: hanya percobaan pertama tiap siswa, skor sama mendapat peringkat sama.
create or replace function public.cbt_peringkat(p_exam text)
 returns table(pid text, percobaan int, peringkat int, jumlah int)
 language sql
 stable security definer
 set search_path to 'public'
as $function$
  with urut as (
    select r."ParticipantID" id, s."Score" skor,
      row_number() over (partition by r."StudentID" order by r."SubmitTime", r."ParticipantID")::int ke
    from public.results r join public.exam_scores s on s."ParticipantID" = r."ParticipantID"
    where r."ExamID" = p_exam
  )
  select id, ke,
    case when ke = 1 then (rank() over (partition by ke order by skor desc))::int end,
    (count(*) filter (where ke = 1) over ())::int
  from urut;
$function$;

-- Siswa: skor miliknya sendiri di ujian yang nilainya ditampilkan. Nama dan skor siswa lain tidak ikut.
create or replace function public.cbt_kemajuan_siswa(p_sid text)
 returns jsonb
 language sql
 stable security definer
 set search_path to 'public'
as $function$
  select jsonb_build_object('success', true, 'scores', coalesce(jsonb_agg(jsonb_build_object(
    'ParticipantID', r."ParticipantID", 'ExamID', r."ExamID", 'ExamTitle', e."ExamTitle", 'SubmitTime', r."SubmitTime",
    'IsProvisional', public.cbt_is_true(r."IsProvisional"), 'HasSections', coalesce(e."SectionsJSON", '') <> '',
    'Score', s."Score", 'Sections', s."Sections",
    'Attempt', k.percobaan, 'Rank', k.peringkat, 'RankTotal', k.jumlah) order by r."SubmitTime", r."ParticipantID"), '[]'::jsonb))
  from public.results r
  join public.exams e on e."ExamID" = r."ExamID" and public.cbt_is_true(e."ShowScore")
  join public.exam_scores s on s."ParticipantID" = r."ParticipantID"
  cross join lateral (select * from public.cbt_peringkat(r."ExamID") x where x.pid = r."ParticipantID") k
  where r."StudentID" = p_sid;
$function$;

-- Admin: skor semua peserta satu ujian.
create or replace function public.cbt_skor_ujian(p_exam text)
 returns jsonb
 language sql
 stable security definer
 set search_path to 'public'
as $function$
  select jsonb_build_object('success', true, 'scores', coalesce(jsonb_agg(jsonb_build_object(
    'ParticipantID', s."ParticipantID", 'Score', s."Score", 'Sections', s."Sections",
    'Attempt', k.percobaan, 'Rank', k.peringkat, 'RankTotal', k.jumlah)), '[]'::jsonb))
  from public.exam_scores s join public.cbt_peringkat(p_exam) k on k.pid = s."ParticipantID"
  where s."ExamID" = p_exam;
$function$;

revoke all on function public.cbt_hitung_skor(text), public.cbt_jaga_skor(), public.cbt_peringkat(text),
  public.cbt_kemajuan_siswa(text), public.cbt_skor_ujian(text) from public, anon, authenticated;

do $pasang$
declare
  v_def text := pg_get_functiondef('public.cbt_api(text,jsonb)'::regprocedure);
  v_jangkar text := '  -- ======================== 1. PUBLIC SETTINGS ========================';
  v_blok text := $blok$  -- [002-MULAI] Perkiraan skor, peringkat, dan kemajuan
  IF p_action = 'getStudentProgress' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['SISWA']);
    RETURN public.cbt_kemajuan_siswa(v_session->>'RefID');
  END IF;
  IF p_action = 'getExamScores' THEN
    v_session := public.cbt_require_auth(v_token, ARRAY['GURU']);
    IF coalesce((v_session->>'IsProctor')::boolean, false) THEN
      RAISE EXCEPTION 'Akses Ditolak: Fitur ini hanya untuk Administrator.';
    END IF;
    RETURN public.cbt_skor_ujian(coalesce(p_args->>1, ''));
  END IF;
  -- [002-SELESAI]
$blok$;
begin
  if position('[001-MULAI]' in v_def) = 0 then
    raise exception 'Jalankan 001-batasi-pengawas.sql lebih dulu. Tidak ada yang diubah.';
  end if;
  if position('[002-MULAI]' in v_def) = 0 then
    if (length(v_def) - length(replace(v_def, v_jangkar, ''))) / length(v_jangkar) <> 1 then
      raise exception 'Isi cbt_api tidak sesuai perkiraan. Tidak ada yang diubah.';
    end if;
    execute replace(v_def, v_jangkar, v_blok || v_jangkar);
  end if;
  if position('[002-MULAI]' in pg_get_functiondef('public.cbt_api(text,jsonb)'::regprocedure)) = 0 then
    raise exception 'Skor subtes gagal dipasang. Tidak ada yang diubah.';
  end if;
  -- Hasil ujian yang sudah ada ikut dihitung.
  perform public.cbt_hitung_skor("ParticipantID") from public.results;
end $pasang$;

commit;
select 'Berhasil. Skor per subtes aktif untuk ' || count(*) || ' hasil ujian.' as hasil from public.exam_scores;
