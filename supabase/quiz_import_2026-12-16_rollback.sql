-- Retour arrière de quiz_import_2026-12-16.sql : remet les 13 questions dans leur état d'avant.
begin;
-- 2026-12-18 créneau 4
update public.quiz_questions set theme_id=3, position_in_theme=37, code='T03-Q037', prompt=$q$Combien de questeurs compte l'Assemblée nationale ?$q$, answer=$q$3$q$, explanation=null, data_as_of=null, updated_at=now() where id='41f0f794-b696-4bae-88fb-b9f2f45e0876';
delete from public.quiz_question_choices where question_id='41f0f794-b696-4bae-88fb-b9f2f45e0876';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('41f0f794-b696-4bae-88fb-b9f2f45e0876',$q$3$q$,true,1),('41f0f794-b696-4bae-88fb-b9f2f45e0876',$q$2$q$,false,2),('41f0f794-b696-4bae-88fb-b9f2f45e0876',$q$4$q$,false,3),('41f0f794-b696-4bae-88fb-b9f2f45e0876',$q$5$q$,false,4);

-- 2026-12-18 créneau 5
update public.quiz_questions set theme_id=4, position_in_theme=37, code='T04-Q037', prompt=$q$Quel référendum de 2000 a instauré le quinquennat ?$q$, answer=$q$Le référendum du 24 septembre 2000$q$, explanation=null, data_as_of=null, updated_at=now() where id='774fd879-5718-4ee1-810e-f4767da3cea7';
delete from public.quiz_question_choices where question_id='774fd879-5718-4ee1-810e-f4767da3cea7';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('774fd879-5718-4ee1-810e-f4767da3cea7',$q$Le référendum du 24 septembre 2000$q$,true,1),('774fd879-5718-4ee1-810e-f4767da3cea7',$q$Le référendum du 20 septembre 1992$q$,false,2),('774fd879-5718-4ee1-810e-f4767da3cea7',$q$Le référendum du 29 mai 2005$q$,false,3),('774fd879-5718-4ee1-810e-f4767da3cea7',$q$Le référendum du 6 novembre 1988$q$,false,4);

-- 2026-12-20 créneau 2
update public.quiz_questions set theme_id=11, position_in_theme=37, code='T11-Q037', prompt=$q$Combien de thèmes structurent le programme d'Édouard Philippe selon le panorama ?$q$, answer=$q$7 thèmes, pour 33 mesures sourcées à ce stade$q$, explanation=null, data_as_of='2026-09-16', updated_at=now() where id='a6a734ad-fb21-423c-a6ac-305691b3594d';
delete from public.quiz_question_choices where question_id='a6a734ad-fb21-423c-a6ac-305691b3594d';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('a6a734ad-fb21-423c-a6ac-305691b3594d',$q$7 thèmes, pour 33 mesures sourcées à ce stade$q$,true,1),('a6a734ad-fb21-423c-a6ac-305691b3594d',$q$5 thèmes, pour 20 mesures sourcées à ce stade$q$,false,2),('a6a734ad-fb21-423c-a6ac-305691b3594d',$q$10 thèmes, pour 40 mesures sourcées à ce stade$q$,false,3),('a6a734ad-fb21-423c-a6ac-305691b3594d',$q$6 thèmes, pour 25 mesures sourcées à ce stade$q$,false,4);

-- 2026-12-20 créneau 3
update public.quiz_questions set theme_id=1, position_in_theme=38, code='T01-Q038', prompt=$q$En quelle année la QPC a-t-elle été instaurée ?$q$, answer=$q$2010 (entrée en vigueur), suite à la révision de 2008$q$, explanation=null, data_as_of=null, updated_at=now() where id='a3b349bf-3a82-40db-9a54-1746c35e0648';
delete from public.quiz_question_choices where question_id='a3b349bf-3a82-40db-9a54-1746c35e0648';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('a3b349bf-3a82-40db-9a54-1746c35e0648',$q$2010 (entrée en vigueur), suite à la révision de 2008$q$,true,1),('a3b349bf-3a82-40db-9a54-1746c35e0648',$q$2008 (entrée en vigueur immédiate)$q$,false,2),('a3b349bf-3a82-40db-9a54-1746c35e0648',$q$2005, suite à la révision de 2003$q$,false,3),('a3b349bf-3a82-40db-9a54-1746c35e0648',$q$2012, suite à la révision de 2011$q$,false,4);

-- 2026-12-20 créneau 5
update public.quiz_questions set theme_id=3, position_in_theme=38, code='T03-Q038', prompt=$q$Quel est le rôle des vice-présidents de l'Assemblée nationale ?$q$, answer=$q$Assister le président et présider les séances en son absence$q$, explanation=null, data_as_of=null, updated_at=now() where id='c5f9bf12-e880-44b8-a2f1-71e67962c07c';
delete from public.quiz_question_choices where question_id='c5f9bf12-e880-44b8-a2f1-71e67962c07c';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('c5f9bf12-e880-44b8-a2f1-71e67962c07c',$q$Assister le président et présider les séances en son absence$q$,true,1),('c5f9bf12-e880-44b8-a2f1-71e67962c07c',$q$Diriger les commissions permanentes$q$,false,2),('c5f9bf12-e880-44b8-a2f1-71e67962c07c',$q$Représenter la France à l'étranger$q$,false,3),('c5f9bf12-e880-44b8-a2f1-71e67962c07c',$q$Gérer le budget de l'institution$q$,false,4);

-- 2026-12-22 créneau 4
update public.quiz_questions set theme_id=1, position_in_theme=39, code='T01-Q039', prompt=$q$Quelle révision constitutionnelle majeure a eu lieu en 2008 sous Nicolas Sarkozy ?$q$, answer=$q$La révision constitutionnelle du 23 juillet 2008$q$, explanation=null, data_as_of=null, updated_at=now() where id='ed0f7a10-e5d2-40f5-bfce-ce606842b466';
delete from public.quiz_question_choices where question_id='ed0f7a10-e5d2-40f5-bfce-ce606842b466';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('ed0f7a10-e5d2-40f5-bfce-ce606842b466',$q$La révision constitutionnelle du 23 juillet 2008$q$,true,1),('ed0f7a10-e5d2-40f5-bfce-ce606842b466',$q$La révision constitutionnelle du 4 août 1995$q$,false,2),('ed0f7a10-e5d2-40f5-bfce-ce606842b466',$q$La révision constitutionnelle du 28 mars 2003$q$,false,3),('ed0f7a10-e5d2-40f5-bfce-ce606842b466',$q$La révision constitutionnelle du 23 février 2007$q$,false,4);

-- 2026-12-23 créneau 4
update public.quiz_questions set theme_id=6, position_in_theme=39, code='T06-Q039', prompt=$q$Quelle loi encadre le financement public des partis politiques depuis 1988 ?$q$, answer=$q$La loi du 11 mars 1988 sur la transparence financière de la vie politique$q$, explanation=null, data_as_of=null, updated_at=now() where id='677e5f24-1b79-4485-8ffa-0ac488bc919b';
delete from public.quiz_question_choices where question_id='677e5f24-1b79-4485-8ffa-0ac488bc919b';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('677e5f24-1b79-4485-8ffa-0ac488bc919b',$q$La loi du 11 mars 1988 sur la transparence financière de la vie politique$q$,true,1),('677e5f24-1b79-4485-8ffa-0ac488bc919b',$q$La loi du 15 janvier 1990 relative à la limitation des dépenses électorales$q$,false,2),('677e5f24-1b79-4485-8ffa-0ac488bc919b',$q$La loi du 19 janvier 1995 sur le financement de la vie politique$q$,false,3),('677e5f24-1b79-4485-8ffa-0ac488bc919b',$q$La loi organique du 5 février 2001$q$,false,4);

-- 2026-12-24 créneau 2
update public.quiz_questions set theme_id=9, position_in_theme=39, code='T09-Q039', prompt=$q$Quel a été le résultat du référendum français de 2005 sur le traité constitutionnel européen ?$q$, answer=$q$Le "non" l'a emporté (environ 55%)$q$, explanation=null, data_as_of=null, updated_at=now() where id='7d798acc-65bd-4a76-9180-de6950b91bd8';
delete from public.quiz_question_choices where question_id='7d798acc-65bd-4a76-9180-de6950b91bd8';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('7d798acc-65bd-4a76-9180-de6950b91bd8',$q$Le "non" l'a emporté (environ 55%)$q$,true,1),('7d798acc-65bd-4a76-9180-de6950b91bd8',$q$Le "oui" l'a emporté (environ 55%)$q$,false,2),('7d798acc-65bd-4a76-9180-de6950b91bd8',$q$Le "non" l'a emporté (environ 60%)$q$,false,3),('7d798acc-65bd-4a76-9180-de6950b91bd8',$q$Le "oui" l'a emporté (environ 51%)$q$,false,4);

-- 2026-12-24 créneau 3
update public.quiz_questions set theme_id=10, position_in_theme=39, code='T10-Q039', prompt=$q$Quel référendum français de 2005 a rejeté le traité constitutionnel européen ?$q$, answer=$q$Le référendum du 29 mai 2005$q$, explanation=null, data_as_of=null, updated_at=now() where id='13f2ca2c-57bb-4f70-85ef-a3e7f38bf200';
delete from public.quiz_question_choices where question_id='13f2ca2c-57bb-4f70-85ef-a3e7f38bf200';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('13f2ca2c-57bb-4f70-85ef-a3e7f38bf200',$q$Le référendum du 29 mai 2005$q$,true,1),('13f2ca2c-57bb-4f70-85ef-a3e7f38bf200',$q$Le référendum du 20 septembre 1992$q$,false,2),('13f2ca2c-57bb-4f70-85ef-a3e7f38bf200',$q$Le référendum du 24 septembre 2000$q$,false,3),('13f2ca2c-57bb-4f70-85ef-a3e7f38bf200',$q$Le référendum du 6 novembre 1988$q$,false,4);

-- 2026-12-24 créneau 5
update public.quiz_questions set theme_id=1, position_in_theme=40, code='T01-Q040', prompt=$q$Quel nouveau droit la révision de 2008 a-t-elle créé pour les citoyens ?$q$, answer=$q$La question prioritaire de constitutionnalité$q$, explanation=null, data_as_of=null, updated_at=now() where id='1a2bff0f-7eed-400d-a0b5-b758a41373be';
delete from public.quiz_question_choices where question_id='1a2bff0f-7eed-400d-a0b5-b758a41373be';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('1a2bff0f-7eed-400d-a0b5-b758a41373be',$q$La question prioritaire de constitutionnalité$q$,true,1),('1a2bff0f-7eed-400d-a0b5-b758a41373be',$q$Le droit de pétition citoyenne$q$,false,2),('1a2bff0f-7eed-400d-a0b5-b758a41373be',$q$Le référendum d'initiative partagée$q$,false,3),('1a2bff0f-7eed-400d-a0b5-b758a41373be',$q$Le droit de saisine directe du Conseil d'État$q$,false,4);

-- 2026-12-25 créneau 1
update public.quiz_questions set theme_id=2, position_in_theme=40, code='T02-Q040', prompt=$q$Quels actes du Président sont dispensés de contreseing ?$q$, answer=$q$Notamment la nomination du Premier ministre, le recours au référendum, la dissolution, l'article 16 (article 19)$q$, explanation=null, data_as_of=null, updated_at=now() where id='8f9b7db5-3272-4393-8e29-9f19fd39e80f';
delete from public.quiz_question_choices where question_id='8f9b7db5-3272-4393-8e29-9f19fd39e80f';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('8f9b7db5-3272-4393-8e29-9f19fd39e80f',$q$Notamment la nomination du Premier ministre, le recours au référendum, la dissolution, l'article 16 (article 19)$q$,true,1),('8f9b7db5-3272-4393-8e29-9f19fd39e80f',$q$Notamment la promulgation des lois et la nomination des ambassadeurs$q$,false,2),('8f9b7db5-3272-4393-8e29-9f19fd39e80f',$q$Notamment la présidence du Conseil des ministres et le droit de grâce$q$,false,3),('8f9b7db5-3272-4393-8e29-9f19fd39e80f',$q$Tous les actes présidentiels sont dispensés de contreseing depuis 2008$q$,false,4);

-- 2026-12-25 créneau 2
update public.quiz_questions set theme_id=3, position_in_theme=40, code='T03-Q040', prompt=$q$Quel est le groupe politique le plus important en nombre à l'Assemblée nationale appelé ?$q$, answer=$q$La majorité (variable selon les législatures)$q$, explanation=null, data_as_of=null, updated_at=now() where id='092b633b-3a97-4e48-b7db-868a2be6be3f';
delete from public.quiz_question_choices where question_id='092b633b-3a97-4e48-b7db-868a2be6be3f';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('092b633b-3a97-4e48-b7db-868a2be6be3f',$q$La majorité (variable selon les législatures)$q$,true,1),('092b633b-3a97-4e48-b7db-868a2be6be3f',$q$Le groupe socialiste, historiquement toujours majoritaire$q$,false,2),('092b633b-3a97-4e48-b7db-868a2be6be3f',$q$Le groupe des non-inscrits$q$,false,3),('092b633b-3a97-4e48-b7db-868a2be6be3f',$q$L'opposition, par tradition parlementaire$q$,false,4);

-- 2026-12-25 créneau 3
update public.quiz_questions set theme_id=4, position_in_theme=40, code='T04-Q040', prompt=$q$Quel référendum de 1992 a porté sur le traité de Maastricht ?$q$, answer=$q$Le référendum du 20 septembre 1992 (approuvé de justesse)$q$, explanation=null, data_as_of=null, updated_at=now() where id='f3bb9c2f-b89f-4cd9-9bcb-0e23927836a7';
delete from public.quiz_question_choices where question_id='f3bb9c2f-b89f-4cd9-9bcb-0e23927836a7';
insert into public.quiz_question_choices (question_id,label,is_correct,position) values
  ('f3bb9c2f-b89f-4cd9-9bcb-0e23927836a7',$q$Le référendum du 20 septembre 1992 (approuvé de justesse)$q$,true,1),('f3bb9c2f-b89f-4cd9-9bcb-0e23927836a7',$q$Le référendum du 29 mai 2005 (rejeté)$q$,false,2),('f3bb9c2f-b89f-4cd9-9bcb-0e23927836a7',$q$Le référendum du 24 septembre 2000 (approuvé)$q$,false,3),('f3bb9c2f-b89f-4cd9-9bcb-0e23927836a7',$q$Le référendum du 23 avril 1972 (approuvé)$q$,false,4);

delete from public.quiz_themes where id=12 and not exists (select 1 from public.quiz_questions where theme_id=12);
commit;
