-- Membatalkan 003-urutan-soal.sql. Ujian yang sedang atau sudah dikerjakan tidak terganggu.
begin;

do $ganti$
declare
  v_def text := pg_get_functiondef('public.cbt_api(text,jsonb)'::regprocedure);
  v_dari text := $blok$      -- [003-MULAI] Soal satu bacaan selalu berdampingan
      v_arr := public.cbt_urutan_soal(v_id, public.cbt_is_true(v_exam."RandomizeQuestions"));
      -- [003-SELESAI]
$blok$;
  v_ke text := $blok$      -- Acak soal jika RandomizeQuestions = TRUE
      IF public.cbt_is_true(v_exam."RandomizeQuestions") THEN
        SELECT coalesce(jsonb_agg("QuestionID"), '[]'::jsonb) INTO v_arr FROM (
          SELECT "QuestionID" FROM public.exam_questions WHERE "ExamID" = v_id ORDER BY "SectionNumber", random()
        ) sq;
      ELSE
        SELECT coalesce(jsonb_agg("QuestionID" ORDER BY "OrderNumber"), '[]'::jsonb) INTO v_arr
        FROM public.exam_questions WHERE "ExamID" = v_id;
      END IF;
$blok$;
begin
  if position('[003-MULAI]' in v_def) > 0 then
    if (length(v_def) - length(replace(v_def, v_dari, ''))) / length(v_dari) <> 1 then
      raise exception 'Isi cbt_api tidak sesuai perkiraan. Tidak ada yang diubah.';
    end if;
    execute replace(v_def, v_dari, v_ke);
  end if;
  if position('[003-MULAI]' in pg_get_functiondef('public.cbt_api(text,jsonb)'::regprocedure)) > 0 then
    raise exception 'Pembatalan gagal. Tidak ada yang diubah.';
  end if;
end $ganti$;

drop function if exists public.cbt_urutan_soal(text, boolean);
alter table public.questions alter column "CreatedAt" set default now();

commit;
select 'Urutan soal kembali seperti semula.' as hasil;
