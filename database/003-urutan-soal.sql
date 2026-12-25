-- 003: Soal yang memakai bacaan (stimulus) sama selalu berdampingan, baik pengacakan nomor aktif maupun mati.
-- Jika acak: urutan bacaan diacak, lalu urutan soal di dalam tiap bacaan diacak. Soal tanpa bacaan diacak sendiri-sendiri.
-- Berlaku untuk siswa yang mulai sesudah file ini dijalankan. Siswa yang sedang mengerjakan tidak terganggu.
-- Jalankan sekali di Supabase SQL Editor. Aman diulang. Jika tidak cocok, semuanya batal otomatis.
begin;

-- Soal yang diimpor bersamaan dulu tercatat pada waktu yang sama persis, sehingga urutannya bisa bergeser.
alter table public.questions alter column "CreatedAt" set default clock_timestamp();

create or replace function public.cbt_urutan_soal(p_exam text, p_acak boolean)
 returns jsonb
 language sql
 volatile security definer
 set search_path to 'public'
as $function$
  with soal as (
    select "QuestionID" id, "SectionNumber" bagian, "OrderNumber" nomor,
      coalesce(nullif(concat(btrim(s.snap->>'StimulusText'), '|', btrim(s.snap->>'StimulusImageURL')), '|'), 'soal:' || "QuestionID") bacaan
    from public.exam_questions
    cross join lateral (select "QuestionSnapshotJSON"::jsonb snap) s
    where "ExamID" = p_exam
  ), kelompok as materialized (
    select bagian, bacaan, case when p_acak then random() else min(nomor) end posisi from soal group by bagian, bacaan
  )
  select coalesce(jsonb_agg(s.id order by s.bagian, k.posisi, s.bacaan, case when p_acak then random() else s.nomor end), '[]'::jsonb)
  from soal s join kelompok k on k.bagian is not distinct from s.bagian and k.bacaan = s.bacaan;
$function$;

revoke all on function public.cbt_urutan_soal(text, boolean) from public, anon, authenticated;

do $ganti$
declare
  v_def text := pg_get_functiondef('public.cbt_api(text,jsonb)'::regprocedure);
  v_dari text := $blok$      -- Acak soal jika RandomizeQuestions = TRUE
      IF public.cbt_is_true(v_exam."RandomizeQuestions") THEN
        SELECT coalesce(jsonb_agg("QuestionID"), '[]'::jsonb) INTO v_arr FROM (
          SELECT "QuestionID" FROM public.exam_questions WHERE "ExamID" = v_id ORDER BY "SectionNumber", random()
        ) sq;
      ELSE
        SELECT coalesce(jsonb_agg("QuestionID" ORDER BY "OrderNumber"), '[]'::jsonb) INTO v_arr
        FROM public.exam_questions WHERE "ExamID" = v_id;
      END IF;
$blok$;
  v_ke text := $blok$      -- [003-MULAI] Soal satu bacaan selalu berdampingan
      v_arr := public.cbt_urutan_soal(v_id, public.cbt_is_true(v_exam."RandomizeQuestions"));
      -- [003-SELESAI]
$blok$;
begin
  if position('[003-MULAI]' in v_def) = 0 then
    if (length(v_def) - length(replace(v_def, v_dari, ''))) / length(v_dari) <> 1 then
      raise exception 'Isi cbt_api tidak sesuai perkiraan. Tidak ada yang diubah.';
    end if;
    execute replace(v_def, v_dari, v_ke);
  end if;
  if position('[003-MULAI]' in pg_get_functiondef('public.cbt_api(text,jsonb)'::regprocedure)) = 0 then
    raise exception 'Urutan soal gagal dipasang. Tidak ada yang diubah.';
  end if;
end $ganti$;

commit;
select 'Berhasil. Soal satu bacaan sekarang selalu berdampingan.' as hasil;
