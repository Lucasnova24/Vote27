-- Taux de réussite par question du quiz.
-- Renvoie, pour chaque question demandée (déjà ouverte), le nombre de réponses
-- données et le nombre de bonnes réponses. N'expose aucune donnée individuelle ni
-- la bonne réponse. Les réponses libres non auto-évaluées (answered_at null) sont ignorées.
create or replace function public.get_question_success_rates(p_question_ids uuid[])
returns table(question_id uuid, attempts bigint, correct bigint)
language sql
stable
security definer
set search_path = ''
as $$
  select a.question_id,
         count(*) as attempts,
         count(*) filter (where a.is_correct) as correct
    from public.quiz_answers a
   where a.question_id = any(p_question_ids)
     and a.answered_at is not null
     and exists (select 1 from public.quiz_daily_set_questions d
                  where d.question_id = a.question_id and d.quiz_date <= public.vote27_today())
   group by a.question_id;
$$;
revoke all on function public.get_question_success_rates(uuid[]) from public;
grant execute on function public.get_question_success_rates(uuid[]) to authenticated;
