-- Import quiz du 18/12/2026 au 25/12/2026 — 13 questions modifiées dans quiz-a-venir.xlsx
-- (5 questions par jour conservées ; 10 nouvelles questions « Économie et société »,
--  2 questions reformulées, 1 question aux mauvaises réponses corrigées).
-- Rien n'est écrit si une vérification échoue (tout est dans une transaction).
-- Retour arrière : supabase/quiz_import_2026-12-16_rollback.sql
begin;

-- 1) Garde-fous : chaque créneau doit contenir exactement la question attendue,
--    sans aucune réponse d'utilisateur, et ne pas être dans le passé.
do $$
declare r record; n int;
begin
  for r in select * from (values
  ('2026-12-18'::date,4,'41f0f794-b696-4bae-88fb-b9f2f45e0876'::uuid,$q$Combien de questeurs compte l'Assemblée nationale ?$q$),
  ('2026-12-18'::date,5,'774fd879-5718-4ee1-810e-f4767da3cea7'::uuid,$q$Quel référendum de 2000 a instauré le quinquennat ?$q$),
  ('2026-12-20'::date,2,'a6a734ad-fb21-423c-a6ac-305691b3594d'::uuid,$q$Combien de thèmes structurent le programme d'Édouard Philippe selon le panorama ?$q$),
  ('2026-12-20'::date,3,'a3b349bf-3a82-40db-9a54-1746c35e0648'::uuid,$q$En quelle année la QPC a-t-elle été instaurée ?$q$),
  ('2026-12-20'::date,5,'c5f9bf12-e880-44b8-a2f1-71e67962c07c'::uuid,$q$Quel est le rôle des vice-présidents de l'Assemblée nationale ?$q$),
  ('2026-12-22'::date,4,'ed0f7a10-e5d2-40f5-bfce-ce606842b466'::uuid,$q$Quelle révision constitutionnelle majeure a eu lieu en 2008 sous Nicolas Sarkozy ?$q$),
  ('2026-12-23'::date,4,'677e5f24-1b79-4485-8ffa-0ac488bc919b'::uuid,$q$Quelle loi encadre le financement public des partis politiques depuis 1988 ?$q$),
  ('2026-12-24'::date,2,'7d798acc-65bd-4a76-9180-de6950b91bd8'::uuid,$q$Quel a été le résultat du référendum français de 2005 sur le traité constitutionnel européen ?$q$),
  ('2026-12-24'::date,3,'13f2ca2c-57bb-4f70-85ef-a3e7f38bf200'::uuid,$q$Quel référendum français de 2005 a rejeté le traité constitutionnel européen ?$q$),
  ('2026-12-24'::date,5,'1a2bff0f-7eed-400d-a0b5-b758a41373be'::uuid,$q$Quel nouveau droit la révision de 2008 a-t-elle créé pour les citoyens ?$q$),
  ('2026-12-25'::date,1,'8f9b7db5-3272-4393-8e29-9f19fd39e80f'::uuid,$q$Quels actes du Président sont dispensés de contreseing ?$q$),
  ('2026-12-25'::date,2,'092b633b-3a97-4e48-b7db-868a2be6be3f'::uuid,$q$Quel est le groupe politique le plus important en nombre à l'Assemblée nationale appelé ?$q$),
  ('2026-12-25'::date,3,'f3bb9c2f-b89f-4cd9-9bcb-0e23927836a7'::uuid,$q$Quel référendum de 1992 a porté sur le traité de Maastricht ?$q$)
  ) as t(d,slot,qid,old_prompt)
  loop
    select count(*) into n from public.quiz_daily_set_questions s
      join public.quiz_questions q on q.id=s.question_id
     where s.quiz_date=r.d and s.slot=r.slot and s.question_id=r.qid and q.prompt=r.old_prompt;
    if n<>1 then raise exception 'Créneau % / % : la question en base n''est plus celle attendue', r.d, r.slot; end if;
    if r.d <= public.vote27_today() then raise exception 'Créneau % déjà ouvert', r.d; end if;
    select count(*) into n from public.quiz_answers where question_id=r.qid;
    if n>0 then raise exception 'Créneau % / % : des réponses existent déjà', r.d, r.slot; end if;
  end loop;
end $$;

-- 2) Nouveau thème
insert into public.quiz_themes (id,slug,label,position,is_time_sensitive)
values (12,'economie-et-societe',$q$L'économie et la société (PIB, dette, déficit, inflation, éducation, banque centrale)$q$,12,false)
on conflict (id) do nothing;

-- 3) Mise à jour des 13 questions (correcte en position 1, comme toute la base : l'appli mélange à l'affichage)
-- 2026-12-18 créneau 4 : T03-Q037 -> T12-Q001
update public.quiz_questions set theme_id=12, position_in_theme=1, code='T12-Q001', prompt=$q$Quelle part de la dette publique française est détenue par des investisseurs non résidents ?$q$, answer=$q$Un peu plus de la moitié (environ 55 %)$q$, explanation=null, data_as_of=null, review_note=null, status='active', updated_at=now() where id='41f0f794-b696-4bae-88fb-b9f2f45e0876';
delete from public.quiz_question_choices where question_id='41f0f794-b696-4bae-88fb-b9f2f45e0876';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('41f0f794-b696-4bae-88fb-b9f2f45e0876',$q$Un peu plus de la moitié (environ 55 %)$q$,true,1),('41f0f794-b696-4bae-88fb-b9f2f45e0876',$q$Environ 10 %$q$,false,2),('41f0f794-b696-4bae-88fb-b9f2f45e0876',$q$Environ 25 %$q$,false,3),('41f0f794-b696-4bae-88fb-b9f2f45e0876',$q$Environ 80 %$q$,false,4);

-- 2026-12-18 créneau 5 : T04-Q037 -> T04-Q037
update public.quiz_questions set theme_id=4, position_in_theme=37, code='T04-Q037', prompt=$q$Quel référendum a instauré le quinquennat ?$q$, answer=$q$Le référendum du 24 septembre 2000$q$, explanation=null, data_as_of=null, review_note=null, status='active', updated_at=now() where id='774fd879-5718-4ee1-810e-f4767da3cea7';
delete from public.quiz_question_choices where question_id='774fd879-5718-4ee1-810e-f4767da3cea7';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('774fd879-5718-4ee1-810e-f4767da3cea7',$q$Le référendum du 24 septembre 2000$q$,true,1),('774fd879-5718-4ee1-810e-f4767da3cea7',$q$Le référendum du 20 septembre 1992$q$,false,2),('774fd879-5718-4ee1-810e-f4767da3cea7',$q$Le référendum du 29 mai 2005$q$,false,3),('774fd879-5718-4ee1-810e-f4767da3cea7',$q$Le référendum du 6 novembre 1988$q$,false,4);

-- 2026-12-20 créneau 2 : T11-Q037 -> T12-Q002
update public.quiz_questions set theme_id=12, position_in_theme=2, code='T12-Q002', prompt=$q$Environ quel déficit public la France a-t-elle enregistré en 2020, année du Covid-19 ?$q$, answer=$q$Environ 9 % du PIB$q$, explanation=null, data_as_of=null, review_note=null, status='active', updated_at=now() where id='a6a734ad-fb21-423c-a6ac-305691b3594d';
delete from public.quiz_question_choices where question_id='a6a734ad-fb21-423c-a6ac-305691b3594d';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('a6a734ad-fb21-423c-a6ac-305691b3594d',$q$Environ 9 % du PIB$q$,true,1),('a6a734ad-fb21-423c-a6ac-305691b3594d',$q$Environ 3 % du PIB$q$,false,2),('a6a734ad-fb21-423c-a6ac-305691b3594d',$q$Environ 5 % du PIB$q$,false,3),('a6a734ad-fb21-423c-a6ac-305691b3594d',$q$Environ 14 % du PIB$q$,false,4);

-- 2026-12-20 créneau 3 : T01-Q038 -> T12-Q003
update public.quiz_questions set theme_id=12, position_in_theme=3, code='T12-Q003', prompt=$q$Quelle est la deuxième économie mondiale par son PIB ?$q$, answer=$q$La Chine$q$, explanation=null, data_as_of=null, review_note=null, status='active', updated_at=now() where id='a3b349bf-3a82-40db-9a54-1746c35e0648';
delete from public.quiz_question_choices where question_id='a3b349bf-3a82-40db-9a54-1746c35e0648';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('a3b349bf-3a82-40db-9a54-1746c35e0648',$q$La Chine$q$,true,1),('a3b349bf-3a82-40db-9a54-1746c35e0648',$q$Le Japon$q$,false,2),('a3b349bf-3a82-40db-9a54-1746c35e0648',$q$L'Allemagne$q$,false,3),('a3b349bf-3a82-40db-9a54-1746c35e0648',$q$L'Inde$q$,false,4);

-- 2026-12-20 créneau 5 : T03-Q038 -> T12-Q004
update public.quiz_questions set theme_id=12, position_in_theme=4, code='T12-Q004', prompt=$q$Environ quel est le PIB par habitant de la France ?$q$, answer=$q$Environ 43 000 euros par an$q$, explanation=null, data_as_of=null, review_note=null, status='active', updated_at=now() where id='c5f9bf12-e880-44b8-a2f1-71e67962c07c';
delete from public.quiz_question_choices where question_id='c5f9bf12-e880-44b8-a2f1-71e67962c07c';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('c5f9bf12-e880-44b8-a2f1-71e67962c07c',$q$Environ 43 000 euros par an$q$,true,1),('c5f9bf12-e880-44b8-a2f1-71e67962c07c',$q$Environ 25 000 euros par an$q$,false,2),('c5f9bf12-e880-44b8-a2f1-71e67962c07c',$q$Environ 60 000 euros par an$q$,false,3),('c5f9bf12-e880-44b8-a2f1-71e67962c07c',$q$Environ 90 000 euros par an$q$,false,4);

-- 2026-12-22 créneau 4 : T01-Q039 -> T12-Q005
update public.quiz_questions set theme_id=12, position_in_theme=5, code='T12-Q005', prompt=$q$À partir de quelle hausse des prix le SMIC est-il automatiquement revalorisé en cours d'année ?$q$, answer=$q$2 % depuis la dernière revalorisation$q$, explanation=null, data_as_of=null, review_note=null, status='active', updated_at=now() where id='ed0f7a10-e5d2-40f5-bfce-ce606842b466';
delete from public.quiz_question_choices where question_id='ed0f7a10-e5d2-40f5-bfce-ce606842b466';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('ed0f7a10-e5d2-40f5-bfce-ce606842b466',$q$2 % depuis la dernière revalorisation$q$,true,1),('ed0f7a10-e5d2-40f5-bfce-ce606842b466',$q$0,5 % depuis la dernière revalorisation$q$,false,2),('ed0f7a10-e5d2-40f5-bfce-ce606842b466',$q$5 % depuis la dernière revalorisation$q$,false,3),('ed0f7a10-e5d2-40f5-bfce-ce606842b466',$q$10 % depuis la dernière revalorisation$q$,false,4);

-- 2026-12-23 créneau 4 : T06-Q039 -> T12-Q006
update public.quiz_questions set theme_id=12, position_in_theme=6, code='T12-Q006', prompt=$q$Parmi ces pays européens, lequel a obtenu le meilleur score moyen en mathématiques à PISA 2022 ?$q$, answer=$q$L'Estonie$q$, explanation=null, data_as_of=null, review_note=null, status='active', updated_at=now() where id='677e5f24-1b79-4485-8ffa-0ac488bc919b';
delete from public.quiz_question_choices where question_id='677e5f24-1b79-4485-8ffa-0ac488bc919b';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('677e5f24-1b79-4485-8ffa-0ac488bc919b',$q$L'Estonie$q$,true,1),('677e5f24-1b79-4485-8ffa-0ac488bc919b',$q$La Finlande$q$,false,2),('677e5f24-1b79-4485-8ffa-0ac488bc919b',$q$L'Allemagne$q$,false,3),('677e5f24-1b79-4485-8ffa-0ac488bc919b',$q$La Suède$q$,false,4);

-- 2026-12-24 créneau 2 : T09-Q039 -> T09-Q039
update public.quiz_questions set theme_id=9, position_in_theme=39, code='T09-Q039', prompt=$q$Quel a été le résultat du référendum français de 2005 sur le traité constitutionnel européen ?$q$, answer=$q$Le "non" l'a emporté (environ 55%)$q$, explanation=null, data_as_of=null, review_note=null, status='active', updated_at=now() where id='7d798acc-65bd-4a76-9180-de6950b91bd8';
delete from public.quiz_question_choices where question_id='7d798acc-65bd-4a76-9180-de6950b91bd8';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('7d798acc-65bd-4a76-9180-de6950b91bd8',$q$Le "non" l'a emporté (environ 55%)$q$,true,1),('7d798acc-65bd-4a76-9180-de6950b91bd8',$q$Le "oui" l'a emporté (environ 55%)$q$,false,2),('7d798acc-65bd-4a76-9180-de6950b91bd8',$q$Exactement le même nombre de voix pour et contre$q$,false,3),('7d798acc-65bd-4a76-9180-de6950b91bd8',$q$Le "oui" l'a emporté (environ 70%)$q$,false,4);

-- 2026-12-24 créneau 3 : T10-Q039 -> T12-Q007
update public.quiz_questions set theme_id=12, position_in_theme=7, code='T12-Q007', prompt=$q$Combien de pays utilisent l'euro depuis le 1er janvier 2026, avec l'arrivée de la Bulgarie ?$q$, answer=$q$21$q$, explanation=null, data_as_of=null, review_note=null, status='active', updated_at=now() where id='13f2ca2c-57bb-4f70-85ef-a3e7f38bf200';
delete from public.quiz_question_choices where question_id='13f2ca2c-57bb-4f70-85ef-a3e7f38bf200';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('13f2ca2c-57bb-4f70-85ef-a3e7f38bf200',$q$21$q$,true,1),('13f2ca2c-57bb-4f70-85ef-a3e7f38bf200',$q$19$q$,false,2),('13f2ca2c-57bb-4f70-85ef-a3e7f38bf200',$q$23$q$,false,3),('13f2ca2c-57bb-4f70-85ef-a3e7f38bf200',$q$27$q$,false,4);

-- 2026-12-24 créneau 5 : T01-Q040 -> T12-Q008
update public.quiz_questions set theme_id=12, position_in_theme=8, code='T12-Q008', prompt=$q$Environ quel est le budget annuel de l'Éducation nationale en France, hors contribution aux pensions ?$q$, answer=$q$Environ 65 milliards d'euros$q$, explanation=null, data_as_of=null, review_note=null, status='active', updated_at=now() where id='1a2bff0f-7eed-400d-a0b5-b758a41373be';
delete from public.quiz_question_choices where question_id='1a2bff0f-7eed-400d-a0b5-b758a41373be';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('1a2bff0f-7eed-400d-a0b5-b758a41373be',$q$Environ 65 milliards d'euros$q$,true,1),('1a2bff0f-7eed-400d-a0b5-b758a41373be',$q$Environ 15 milliards d'euros$q$,false,2),('1a2bff0f-7eed-400d-a0b5-b758a41373be',$q$Environ 120 milliards d'euros$q$,false,3),('1a2bff0f-7eed-400d-a0b5-b758a41373be',$q$Environ 200 milliards d'euros$q$,false,4);

-- 2026-12-25 créneau 1 : T02-Q040 -> T12-Q009
update public.quiz_questions set theme_id=12, position_in_theme=9, code='T12-Q009', prompt=$q$Quel pays de la zone euro a la dette publique la plus élevée par rapport à son PIB ?$q$, answer=$q$La Grèce$q$, explanation=null, data_as_of=null, review_note=null, status='active', updated_at=now() where id='8f9b7db5-3272-4393-8e29-9f19fd39e80f';
delete from public.quiz_question_choices where question_id='8f9b7db5-3272-4393-8e29-9f19fd39e80f';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('8f9b7db5-3272-4393-8e29-9f19fd39e80f',$q$La Grèce$q$,true,1),('8f9b7db5-3272-4393-8e29-9f19fd39e80f',$q$L'Allemagne$q$,false,2),('8f9b7db5-3272-4393-8e29-9f19fd39e80f',$q$L'Espagne$q$,false,3),('8f9b7db5-3272-4393-8e29-9f19fd39e80f',$q$L'Irlande$q$,false,4);

-- 2026-12-25 créneau 2 : T03-Q040 -> T12-Q010
update public.quiz_questions set theme_id=12, position_in_theme=10, code='T12-Q010', prompt=$q$Quelle part du PIB mondial la France représente-t-elle environ ?$q$, answer=$q$Environ 3 %$q$, explanation=null, data_as_of=null, review_note=null, status='active', updated_at=now() where id='092b633b-3a97-4e48-b7db-868a2be6be3f';
delete from public.quiz_question_choices where question_id='092b633b-3a97-4e48-b7db-868a2be6be3f';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('092b633b-3a97-4e48-b7db-868a2be6be3f',$q$Environ 3 %$q$,true,1),('092b633b-3a97-4e48-b7db-868a2be6be3f',$q$Environ 8 %$q$,false,2),('092b633b-3a97-4e48-b7db-868a2be6be3f',$q$Environ 12 %$q$,false,3),('092b633b-3a97-4e48-b7db-868a2be6be3f',$q$Environ 0,5 %$q$,false,4);

-- 2026-12-25 créneau 3 : T04-Q040 -> T04-Q040
update public.quiz_questions set theme_id=4, position_in_theme=40, code='T04-Q040', prompt=$q$En quelle année a été signé le traité de Maastricht ?$q$, answer=$q$1992$q$, explanation=null, data_as_of=null, review_note=null, status='active', updated_at=now() where id='f3bb9c2f-b89f-4cd9-9bcb-0e23927836a7';
delete from public.quiz_question_choices where question_id='f3bb9c2f-b89f-4cd9-9bcb-0e23927836a7';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('f3bb9c2f-b89f-4cd9-9bcb-0e23927836a7',$q$1992$q$,true,1),('f3bb9c2f-b89f-4cd9-9bcb-0e23927836a7',$q$1994$q$,false,2),('f3bb9c2f-b89f-4cd9-9bcb-0e23927836a7',$q$2000$q$,false,3),('f3bb9c2f-b89f-4cd9-9bcb-0e23927836a7',$q$2002$q$,false,4);

-- 4) Vérifications finales
do $$
declare n int;
begin
  select count(*) into n from public.quiz_questions where theme_id=12;
  if n<>10 then raise exception 'Attendu 10 questions au thème 12, trouvé %', n; end if;
  select count(*) into n from (select quiz_date from public.quiz_daily_set_questions where quiz_date>=public.vote27_today() group by 1 having count(*)<>5) x;
  if n<>0 then raise exception 'Des jours n''ont pas 5 questions'; end if;
  select count(*) into n from public.quiz_questions q where q.id in (select question_id from public.quiz_daily_set_questions where quiz_date>='2026-12-18')
     and (select count(*) from public.quiz_question_choices c where c.question_id=q.id)<>4;
  if n<>0 then raise exception 'Des questions n''ont pas 4 choix'; end if;
end $$;

commit;
