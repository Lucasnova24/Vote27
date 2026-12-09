-- ═════════════════════════════════════════════════════════════
-- Vote2027 — « Mes affinités » v2 : positions de 28 candidats + règle de couverture
-- Généré le 2026-12-09 depuis « Mes affinités — comparatif v1 / v2 » (Drive).
--
-- 1. Sauvegarde de affinite_candidate_positions (table _backup_20261209).
-- 2. Lignes vierges pour tout candidat × question manquant (Ruffin, Polony, Becht, Riner).
-- 3. Positions v2 des 28 candidats : position -2..2 ou NULL + confiance
--    ('sourcee' avec source_url ; 'deduite' ; 'inconnue' => position NULL).
--    Corrige le bug de la v1 : les « inconnues » y étaient importées avec
--    position = 0 / 'deduite', ce qui les comptait comme des positions neutres.
--    Les notes de justification et les sources des lignes « deduite » restent
--    dans le classeur Drive ; les notes précédentes sont dans la table de sauvegarde.
-- 4. get_affinite_resultats() : tous les candidats en lice, avec couverture
--    (% des affirmations où la position est connue) ; sous 49 % de couverture
--    (ou moins de 5 questions communes) => score NULL et info_insuffisante = true
--    (« Pas assez d'informations disponibles », pas de pourcentage d'affinité).
-- 5. get_affinite_scores() conservée pour les versions déjà installées de l'appli :
--    elle ne renvoie plus que les candidats suffisamment documentés.
-- Idempotent : peut être rejouée.
-- ═════════════════════════════════════════════════════════════

-- 1. Sauvegarde (une seule fois)
create table if not exists public.affinite_candidate_positions_backup_20261209 as
  table public.affinite_candidate_positions;
alter table public.affinite_candidate_positions_backup_20261209 enable row level security;

-- 2. Lignes vierges manquantes
insert into public.affinite_candidate_positions (candidate_id, question_id)
select c.id, q.id from public.candidates c cross join public.affinite_questions q
on conflict (candidate_id, question_id) do nothing;

-- 3. Positions v2. Codage : Qxxx=. (inconnue) | Qxxx=<pos>d (déduite) | Qxxx=<pos>s<id source> (sourcée)
with urls(id, url) as (values
  (1,'https://solutiondemocratique.fr/marine-le-pen-programme-2027/'),
  (2,'https://marinelepen.com/actualites/discours-de-marine-le-pen-a-orleans'),
  (3,'https://rassemblementnational.fr/petition/non-au-droit-de-vote-des-etrangers-aux-elections-municipales'),
  (4,'https://marinelepen.com/actualites/marine-le-pen-presente-un-plan-de-redressement-budgetaire-pour-la-france'),
  (5,'https://x.com/mlp_officiel/status/1464933507625541633'),
  (6,'https://x.com/MLP_officiel/status/582948161838321664'),
  (7,'https://www.franceinfo.fr/politique/front-national/marine-le-pen-revoit-sa-position-sur-la-sortie-de-l-euro-plus-une-priorite-du-front-national_2414353.html'),
  (8,'https://www.jean-jaures.org/publication/les-contradictions-du-programme-social-du-rassemblement-national/'),
  (9,'https://marinelepen.com/actualites/marine-le-pen-presente-sa-reforme-pour-reparer-le-systeme-de-retraites'),
  (10,'https://lcp.fr/actualites/reforme-du-rsa-france-travail-l-assemblee-nationale-adopte-le-projet-de-loi-pour-le'),
  (11,'https://actu.orange.fr/politique/reforme-de-l-assurance-chomage-marine-le-pen-s-attend-a-une-cohorte-de-cinquantenaires-au-rsa-magic-CNT000002e18Qi.html'),
  (12,'https://www.institutmontaigne.org/presidentielle-2022/marine-le-pen/exonerer-de-cotisations-patronales-les-hausses-de-10-des-salaires-inferieurs-a-3-smic/'),
  (13,'https://votons-2027.fr/candidats/le-pen/programme'),
  (14,'https://marinelepen.com/actualites/deplacement-a-bruxelles-pour-une-renaissance-europeenne'),
  (15,'https://rassemblementnational.fr/petition/zfe-stop-au-racket'),
  (16,'https://www.institutmontaigne.org/presidentielle-2022/marine-le-pen/porter-le-budget-de-la-defense-a-55-milliards-deuros-a-lhorizon-2027/'),
  (17,'https://www.europe1.fr/international/la-france-ne-doit-pas-partager-sa-dissuasion-nucleaire-qui-doit-rester-francaise-estime-le-pen-666146'),
  (18,'https://rassemblementnational.fr/communiques/balkans-lineluctable-elargissement'),
  (19,'https://www.web-agri.fr/accord-commercial-ue-mercosur/article/135405/marine-le-pen-accuse-emmanuel-macron-de-sacrifier-des-milliers-d-eleveurs-'),
  (20,'https://rassemblementnational.fr/communiques/presomption-dirresponsabilite-des-delinquants-mineurs-lirresponsable-mesure-de-belloubet'),
  (21,'https://rassemblementnational.fr/communiques/alerte-le-cannabis-detruit-le-cerveau-des-jeunes'),
  (22,'https://lessurligneurs.eu/immigration-les-promesses-et-les-non-dits-du-programme-du-rassemblement-national/'),
  (23,'https://actu.orange.fr/politique/immigration-marine-le-pen-pourrait-voter-en-faveur-du-projet-de-loi-si-l-article-sur-la-regularisation-des-sans-papiers-est-supprime-magic-CNT0000028Hzph.html'),
  (24,'https://rassemblementnational.fr/petition/supprimons-le-droit-du-sol-automatique'),
  (25,'https://www.institutmontaigne.org/presidentielle-2022/marine-le-pen/reformer-la-politique-de-lasile-et-mettre-fin-a-laccueil-des-mineurs-non-accompagnes/'),
  (26,'https://rassemblementnational.fr/communiques/explosion-de-limmigration-clandestine-limperatif-retour-aux-frontieres-nationales'),
  (27,'https://twitter.com/mlp_officiel/status/1003229816676601856'),
  (28,'https://www.orientation-education.com/article/le-programme-education-de-marine-le-pen'),
  (29,'https://lcp.fr/actualites/deserts-medicaux-l-assemblee-adopte-la-proposition-de-loi-qui-prevoit-de-reguler-l'),
  (30,'https://www.franceinfo.fr/societe/euthanasie/aide-a-mourir-le-rassemblement-national-saisit-le-conseil-constitutionnel_8115284.html'),
  (31,'https://rassemblementnational.fr/communiques/fin-du-numerus-clausus-la-fin-des-deserts-medicaux'),
  (32,'https://rassemblementnational.fr/petition/logement-avec-marine-le-pen-appliquons-la-priorite-nationale'),
  (33,'https://lcp.fr/actualites/zero-artificialisation-nette-des-sols-fin-de-seance-houleuse-a-l-assemblee-avant-la-mise'),
  (34,'https://lcp.fr/actualites/meubles-de-tourisme-l-assemblee-adopte-une-proposition-de-loi-transpartisane-pour'),
  (35,'https://twitter.com/jlmelenchon/status/1469224197272621057'),
  (36,'https://www.institutmontaigne.org/presidentielle-2022/jean-luc-melenchon/rendre-effectif-le-principe-du-non-cumul-des-mandats-et-des-indemnites/'),
  (37,'https://www.lagazettedescommunes.com/495789/les-propositions-institutionnelles-de-jean-luc-melenchon-en-route-pour-une-vie-republique/'),
  (38,'https://www.publicsenat.fr/actualites/politique/senatoriales-apres-sa-percee-aux-municipales-lfi-espere-faire-son-entree-au-senat'),
  (39,'https://www.franceinfo.fr/politique/melenchon/politique-la-revocation-des-elus-une-proposition-de-la-france-insoumise_4952340.html'),
  (40,'https://lcp.fr/actualites/contre-budget-lfi-propose-1064-milliards-d-euros-de-recettes-supplementaires-et-817'),
  (41,'https://melenchon2027.fr/programme/livre/une-economie-au-service-des-besoins/chapitre2'),
  (42,'https://lafacture2027.fr/programme-fiscal-melenchon-2027'),
  (43,'https://melenchon2027.fr/programme/livre/mettre-en-securite-sociale/chapitre1'),
  (44,'https://melenchon2027.fr/programme/livre/un-monde-ordonne/chapitre1'),
  (45,'https://melenchon2027.fr/programme/livre/une-economie-au-service-des-besoins/chapitre3'),
  (46,'https://melenchon2027.fr/programme/livre/introduction'),
  (47,'https://www.planet.fr/politique-retour-de-la-retraite-a-60-ans-cest-possible-dapres-jean-luc-melenchon.2997356.29334.html'),
  (48,'https://www.institutmontaigne.org/presidentielle-2022/jean-luc-melenchon/creer-une-garantie-demploi-au-smic-pour-les-chomeurs-de-longue-duree-dans-un-secteur-durgence/'),
  (49,'https://www.institutmontaigne.org/presidentielle-2022/jean-luc-melenchon/augmenter-les-droits-de-succession-sur-les-plus-hauts-patrimoines-et-creer-un-heritage-maximal-de-12-me/'),
  (50,'https://melenchon2027.fr/programme/livre/pour-une-bifurcation-ecologique-et-sociale/chapitre1'),
  (51,'https://www.21news.be/melenchon-si-je-suis-elu-president-on-sortira-du-nucleaire/'),
  (52,'https://reseauactionclimat.org/presidentielle-que-vaut-jean-luc-melenchon-pour-le-climat/'),
  (53,'https://melenchon2027.fr/programme/livre/pour-une-bifurcation-ecologique-et-sociale/chapitre3'),
  (54,'https://melenchon2027.fr/programme/livre/pour-une-bifurcation-ecologique-et-sociale/chapitre2'),
  (55,'https://melenchon2027.fr/programme/livre/le-gout-du-futur-aux-nouvelles-frontieres-de-l-humanite/chapitre5'),
  (56,'https://lafranceinsoumise.fr/2026/01/09/accord-ue-mercosur-valide-les-agriculteurs-abandonnes-par-macron-et-la-commission-europeenne/'),
  (57,'https://www.usinenouvelle.com/article/pourquoi-jean-luc-melenchon-remet-en-cause-la-dissuasion-nucleaire-pilier-de-la-defense-francaise.N1783117'),
  (58,'https://melenchon2027.fr/programme/livre/un-monde-ordonne/chapitre2'),
  (59,'https://melenchon2027.fr/programme/livre/fonder-la-6e-republique/chapitre2'),
  (60,'https://melenchon2027.fr/programme/livre/mettre-en-securite-sociale/chapitre2'),
  (61,'https://www.institutmontaigne.org/presidentielle-2022/jean-luc-melenchon/legaliser-et-encadrer-par-un-monopole-detat-la-vente-production-et-consommation-de-cannabis-a-des-fins-recreatives/'),
  (62,'https://ccfd-terresolidaire.org/respect-des-droits-des-migrants-jean-luc-melenchon/'),
  (63,'https://www.lejdd.fr/politique/immigration-jean-luc-melenchon-compte-inscrire-le-droit-du-sol-dans-la-constitution-154904'),
  (64,'https://melenchon2027.fr/programme/livre/un-monde-ordonne/chapitre3'),
  (65,'https://melenchon2027.fr/programme/livre/le-gout-du-futur-aux-nouvelles-frontieres-de-l-humanite/chapitre2'),
  (66,'https://www.institutmontaigne.org/presidentielle-2022/jean-luc-melenchon/creer-une-garantie-dautonomie-de-trois-ans-sous-reserve-dune-formation-qualifiante-et-sous-conditions-de-ressources-pour-les-18-25-ans/'),
  (67,'https://www.lequotidiendumedecin.fr/actus-medicales/politique-de-sante/vous-vous-allez-dans-le-lot-dix-ans-dans-un-desert-pour-les-jeunes-medecins-la-proposition-radicale'),
  (68,'https://www.lejdd.fr/politique/aide-a-mourir-melenchon-felicite-de-tout-coeur-les-deputes-qui-ont-fait-adopter-le-texte-158529'),
  (69,'https://melenchon2027.fr/programme/livre/le-gout-du-futur-aux-nouvelles-frontieres-de-l-humanite/chapitre4'),
  (70,'https://twitter.com/jlmelenchon/status/1416013335150145543'),
  (71,'https://melenchon2027.fr/programme/livre/fonder-la-6e-republique/chapitre3'),
  (72,'https://www.institutmontaigne.org/presidentielle-2022/jean-luc-melenchon/encadrer-les-loyers-partout-sur-le-territoire-et-a-la-baisse-dans-les-grandes-villes/'),
  (73,'https://melenchon2027.fr/programme/livre/fonder-la-6e-republique/chapitre1'),
  (74,'https://melenchon2027.fr/programme/livre/le-gout-du-futur-aux-nouvelles-frontieres-de-l-humanite/chapitre7'),
  (75,'https://www.europe1.fr/politique/le-referendum-dinitiative-citoyenne-ca-me-herisse-declare-edouard-philippe-3845711'),
  (76,'https://www.publicsenat.fr/actualites/non-classe/edouard-philippe-l-introduction-de-10-ou-25-de-proportionnelle-ne-remet-pas-en-cause-les-institutions'),
  (77,'https://www.lejdd.fr/Politique/edouard-philippe-candidat-au-havre-non-il-ne-pourra-pas-etre-premier-ministre-et-maire-3946668'),
  (78,'https://www.lejdd.fr/politique/un-enjeu-de-justice-lfi-veut-accorder-le-droit-de-vote-aux-etrangers-pour-les-elections-locales-164623'),
  (79,'https://www.franceinfo.fr/france/corse/corse/baisse-du-nombre-de-parlementaires-proportionnelle-aux-legislatives-ce-qu-il-faut-retenir-des-annonces-du-gouvernement-sur-les-institutions_2689488.html'),
  (80,'https://www.edouardphilippe.fr/priorites/pour-une-france-plus-prospere'),
  (81,'https://www.boursedescredits.com/actualite-edouard-philippe-prend-distances-fiscalite-immobiliere-29058.php'),
  (82,'https://entrevue.fr/presidentielle-2027/heritage-edouard-philippe-veut-doubler-les-abattements-sur-les-donations-aux-enfants-et-petits-enfants/'),
  (83,'https://www.revolutionpermanente.fr/Edouard-Philippe-refuse-d-augmenter-le-SMIC-en-disant-que-seul-le-travail-paye'),
  (84,'https://www.edouardphilippe.fr/programme/travail'),
  (85,'https://www.edouardphilippe.fr/programme/comptes-publics'),
  (86,'https://en.wikipedia.org/wiki/Horizons_(France)'),
  (87,'https://www.franceinfo.fr/politique/gouvernement-d-edouard-philippe/edouard-philippe-veut-publier-le-nom-des-fraudeurs-fiscaux_2588104.html'),
  (88,'https://www.publicsenat.fr/actualites/politique/retraites-edouard-philippe-sort-du-bois-et-propose-un-age-de-depart-a-65-ans'),
  (89,'https://www.edouardphilippe.fr/programme/energie'),
  (90,'https://votons-2027.fr/candidats/philippe/programme/europe'),
  (91,'https://www.edouardphilippe.fr/programme/defense'),
  (92,'https://www.edouardphilippe.fr/priorites/pour-une-france-plus-sure'),
  (93,'https://www.edouardphilippe.fr/programme/sante'),
  (94,'https://www.edouardphilippe.fr/programme/securite'),
  (95,'https://www.edouardphilippe.fr/programme/justice'),
  (96,'https://www.europe1.fr/politique/immigration-edouard-philippe-confirme-linstauration-dobjectifs-qualitatifs-ou-de-quotas-3929658'),
  (97,'https://www.edouardphilippe.fr/programme/immigration'),
  (98,'https://www.parlons-politique.fr/elections/pour-les-citoyens-la-strategie-dedouard-philippe-sur-limmigration-de-travail-et-le-regroupement-familial-force-un-choix-entre-pragmatisme-economique-et-controle-renforce_11650/'),
  (99,'https://www.franceinfo.fr/france/mayotte/fin-du-droit-du-sol-a-mayotte-a-situation-exceptionnelle-mesure-exceptionnelle-defend-edouard-philippe_6367252.html'),
  (100,'https://www.franceinfo.fr/monde/europe/migrants/edouard-philippe-va-annoncer-plusieurs-mesures-pour-restreindre-l-acces-a-l-ame_3690935.html'),
  (101,'https://www.cnews.fr/france/2026-08-10/presidentielle-2027-verrou-schengen-suspension-de-lasile-ce-que-propose-edouard'),
  (102,'https://www.edouardphilippe.fr/programme/ecole'),
  (103,'https://www.edouardphilippe.fr/priorites/pour-une-france-plus-attentive-a-ses-enfants'),
  (104,'https://www.info.gouv.fr/discours/11584-lancement-du-segur-de-la-sante'),
  (105,'https://actu.orange.fr/politique/fin-de-vie-edouard-philippe-se-confie-sur-son-parcours-personnel-sans-etre-pour-une-inscription-dans-la-loi-magic-CNT000002hd3Ip.html'),
  (106,'https://www.franceinfo.fr/politique/gouvernement-d-edouard-philippe/medecine-vers-la-fin-du-numerus-clausus_2926719.html'),
  (107,'https://www.edouardphilippe.fr/programme/logement'),
  (108,'https://www.publicsenat.fr/actualites/politique/capitalisation-suppression-de-250-000-postes-de-fonctionnaires-autonomie-des-ecoles-fin-des-35-heures-aides-pour-les-familles-edouard-philippe-presente-son-projet-massif-et'),
  (109,'https://lcp.fr/actualites/presidentielle-2027-raphael-glucksmann-promet-la-proportionnelle-avant-de-dissoudre-l'),
  (110,'https://place-publique.eu/document/6J8wjk3EW8dBCLwKxa7J96/projet-placepublique-acte1.pdf'),
  (111,'https://www.infos-dijon.com/news/vie-locale/vie-locale/europeennes-nous-proposons-avec-raphael-glucksmann-de-mettre-en-place-un-impot-sur-la-fortune-europeen-declare-pierre-jouvet.html'),
  (112,'https://www.wikiglucksmann.fr/themes/glucksmann-fiscalite.html'),
  (113,'https://www.publicsenat.fr/actualites/politique/jupiter-cest-fini-place-au-collectif-tres-offensif-raphael-glucksmann-reussit-son-premier-grand-meeting-de-campagne'),
  (114,'https://www.wikiglucksmann.fr/themes/glucksmann-ecologie.html'),
  (115,'https://france3-regions.franceinfo.fr/occitanie/tarn/albi/elections-europeennes-2024-l-autoroute-a69-un-projet-d-une-autre-epoque-selon-la-tete-de-liste-du-ps-raphael-glucksmann-2979809.html'),
  (116,'https://legrandcontinent.eu/fr/2024/05/16/batir-leurope-de-2030-la-doctrine-glucksmann-gc/'),
  (117,'https://www.wikiglucksmann.fr/themes/glucksmann-europe.html'),
  (118,'https://www.terre-net.fr/salon-de-lagriculture/article/863506/glucksmann-etrille-la-pac-actuelle'),
  (119,'https://www.franceinfo.fr/elections/europeennes/elections-europeennes-2024-le-socialiste-raphael-glucksmann-propose-un-fonds-de-defense-de-100-milliards-d-euros_6507344.html'),
  (120,'https://actu.orange.fr/videos/politique/dissuasion-nucleaire-francaise-ce-ne-sera-jamais-un-partage-estime-raphael-glucksmann-depute-europeen-place-publique-CNT000002hIA8Y.html'),
  (121,'https://www.wikiglucksmann.fr/themes/glucksmann-immigration.html'),
  (122,'https://www.wikiglucksmann.fr/themes/glucksmann-education.html'),
  (123,'https://www.franceinfo.fr/monde/europe/manifestations-en-ukraine/service-militaire-volontaire-raphael-glucksmann-veut-aller-plus-loin-avec-un-service-universel-et-obligatoire-pas-necessairement-militaire-mais-civique_7636481.html'),
  (124,'https://votons-2027.fr/candidats/glucksmann/programme'),
  (125,'https://www.terre-net.fr/europe/article/147450/glucksmann-ne-veut-pas-opposer-le-rural-a-l-urbain'),
  (126,'https://attalpresident.fr/programme/mesures/trois-cent-cinquante-deputes'),
  (127,'https://actu.orange.fr/politique/presidentielle-2027-gabriel-attal-annonce-la-plus-grande-reforme-institutionnelle-en-cas-d-election-magic-CNT000002qRGYZ.html'),
  (128,'https://votons-2027.fr/candidats/attal/programme/institutions'),
  (129,'https://attalpresident.fr/programme/mesures/aucune-hausse-impots'),
  (130,'https://attalpresident.fr/programme/mesures/aucune-hausse-impot-heritage'),
  (131,'https://attalpresident.fr/programme/mesures/supprimer-plafond-heures-supplementaires'),
  (132,'https://www.europe1.fr/politique/le-projet-dune-generation-gabriel-attal-appelle-a-creer-les-etats-unis-deurope-1085021'),
  (133,'https://attalpresident.fr/programme/mesures/regle-d-or-constitution'),
  (134,'https://attalpresident.fr/programme/mesures/retraite-duree-cotisation'),
  (135,'https://www.europe1.fr/politique/gabriel-attal-annonce-que-le-conditionnement-du-rsa-a-15-heures-dactivite-sera-generalise-dici-a-2025-4227980'),
  (136,'https://attalpresident.fr/programme/mesures/reforme-assurance-chomage-cinq-milliards'),
  (137,'https://www.nlto.fr/Pourquoi-Gabriel-Attal-veut-la-semaine-en-4-jours-et-pas-de-4-jours_a4803.html'),
  (138,'https://votons-2027.fr/candidats/attal/programme'),
  (139,'https://votons-2027.fr/candidats/attal/programme/climat'),
  (140,'https://attalpresident.fr/programme/mesures/pac-moyens-renforces'),
  (141,'https://freedom.fr/wp-content/uploads/2026/12/Conference-de-presse-2-decembre.pdf'),
  (142,'https://votons-2027.fr/candidats/attal/programme/securite'),
  (143,'https://attalpresident.fr/programme/mesures/refuser-mercosur'),
  (144,'https://lcp.fr/actualites/justice-des-mineurs-gabriel-attal-veut-restaurer-l-autorite-aupres-des-jeunes'),
  (145,'https://www.franceinfo.fr/faits-divers/terrorisme/antiterrorisme/video-nouvelle-loi-antiterroriste-il-faut-que-nos-services-de-renseignement-aient-la-possibilite-via-des-algorithmes-de-reperer-une-menace-explique-gabriel-attal_4385775.html'),
  (146,'https://attalpresident.fr/programme/mesures/quotas-migratoires-revises'),
  (147,'https://monvote2027.fr/candidat/attal'),
  (148,'https://www.europe1.fr/sante/gabriel-attal-annonce-une-reforme-de-laide-medicale-detat-avant-lete-4227975'),
  (149,'https://votons-2027.fr/candidats/attal/programme/immigration'),
  (150,'https://attalpresident.fr/programme/mesures/vingt-eleves-par-classe'),
  (151,'https://attalpresident.fr/programme/mesures/retablir-redoublement'),
  (152,'https://lcp.fr/actualites/fin-de-vie-l-assemblee-nationale-examine-le-projet-de-loi-visant-a-instaurer-une-3'),
  (153,'https://www.letudiant.fr/etudes/medecine-sante/numerus-apertus-le-nombre-de-places-en-medecine-passera-de-11-500-a-16-000-dici-2027.html'),
  (154,'https://www.publicsenat.fr/actualites/politique/hostile-a-la-proportionnelle-bruno-retailleau-necarte-pas-une-demission-du-gouvernement'),
  (155,'https://www.frontieresmedia.fr/politique/budget-2026-bruno-retailleau-fustige-une-folie-fiscale-et-un-texte-encore-moins-votable'),
  (156,'https://www.publicsenat.fr/actualites/non-classe/retailleau-juge-que-macron-sait-que-ses-declarations-sur-l-isf-sont-des-balivernes'),
  (157,'https://contrepoints.org/impot-sur-les-successions-bruno-retailleau-releve-le-niveau/'),
  (158,'https://www.politiquematin.fr/bruno-retailleau-bfmtv-smic-finances-17-novembre-2026'),
  (159,'https://www.publicsenat.fr/actualites/politique/la-fete-est-finie-bruno-retailleau-veut-supprimer-les-35-heures-inciter-a-la-reprise-dactivite-et-plafonner-les-aides-sociales-pour-relancer-lemploi'),
  (160,'https://www.avecretailleau.fr/projet/theme/comptes-publics'),
  (161,'https://www.lejdd.fr/politique/presidentielle-bruno-retailleau-devoile-sa-reforme-choc-des-retraites-184203'),
  (162,'https://fr.finance.yahoo.com/actualites/travail-gagnant-propositions-chocs-bruno-182132757.html'),
  (163,'https://entrevue.fr/politique/presidentielle-2027/presidentielle-2027-bruno-retailleau-veut-supprimer-les-35-heures-et-promet/'),
  (164,'https://www.avecretailleau.fr/projet/theme/travail'),
  (165,'https://votons-2027.fr/candidats/retailleau/programme/economie'),
  (166,'https://www.boursorama.com/actualite-economique/actualites/energie-miser-sur-le-nucleaire-seulement-comme-le-propose-bruno-retailleau-renforce-la-dependance-a-l-etranger-selon-le-lobby-des-energies-renouvelables-6ab64070d6aca316b5b011532f78a038'),
  (167,'https://votons-2027.fr/candidats/retailleau/programme/europe'),
  (168,'https://www.europe1.fr/politique/suppression-des-zfe-par-le-conseil-constitutionnel-une-grande-partie-de-la-classe-politique-revoltee-937349'),
  (169,'https://votons-2027.fr/candidats/retailleau/programme/climat'),
  (170,'https://www.publicsenat.fr/actualites/politique/fin-des-subventions-aux-eoliennes-et-au-photovoltaique-la-tribune-de-bruno-retailleau-met-le-socle-commun-en-surchauffe'),
  (171,'https://www.elyseescope.com/candidat/bruno-retailleau/europe'),
  (172,'https://www.lejdd.fr/politique/bruno-retailleau-la-dissuasion-nucleaire-francaise-ne-se-partage-pas-167502'),
  (173,'https://www.franceinfo.fr/economie/commerce/mercosur/mercosur-le-vote-positif-de-la-france-serait-une-sorte-d-acte-d-agression-estime-bruno-retailleau_7728055.html'),
  (174,'https://actu.orange.fr/politique/violences-apres-le-sacre-du-psg-bruno-retailleau-est-pret-a-une-revolution-penale-magic-CNT000002j0Wzj.html'),
  (175,'https://www.vie-publique.fr/discours/297078-bruno-retailleau-28012025-france-2-ordre-public'),
  (176,'https://www.europe1.fr/politique/legalisation-du-cannabis-ca-ne-marche-pas-estime-bruno-retailleau-396031'),
  (177,'https://www.avecretailleau.fr/projet/theme/immigration'),
  (178,'https://www.vie-publique.fr/discours/295775-bruno-retailleau-15102024-france-2-politique-de-limmigration'),
  (179,'https://votons-2027.fr/candidats/retailleau/programme/immigration'),
  (180,'https://www.lejdd.fr/politique/presidentielle-bruno-retailleau-veut-supprimer-le-droit-du-sol-177978'),
  (181,'https://www.franceinfo.fr/sante/suppression-de-l-ame-la-proposition-de-bruno-retailleau-divise-jusqu-au-sein-de-la-majorite-gouvernementale_6799522.html'),
  (182,'https://republicains.fr/wp-content/uploads/2026/08/CP_BR_31_07_26.pdf'),
  (183,'https://www.publicsenat.fr/actualites/politique/presidentielle-2027-bruno-retailleau-veut-refonder-lecole-autour-de-quatre-axes-principaux'),
  (184,'https://votons-2027.fr/candidats/retailleau/programme/education'),
  (185,'https://www.publicsenat.fr/actualites/sante/deserts-medicaux-la-proposition-d-une-quatrieme-annee-d-internat-pour-les'),
  (186,'https://www.europe1.fr/societe/fin-de-vie-je-reste-contre-leuthanasie-'),
  (187,'https://www.aefinfo.fr/depeche/751513-fin-du-zan-et-de-lanru-pacte-logement-famille-logement-social-pour-les-salaries-les-propositions-de-bruno-retailleau'),
  (188,'https://www.cnews.fr/france/2026-05-28/tolerance-zero-contre-le-squat-fin-de-lencadrement-des-loyers-bruno-retailleau'),
  (189,'https://solutiondemocratique.fr/eric-zemmour-programme-presidentielle2027/'),
  (190,'https://www.politiquematin.fr/zemmour-presidentielle-2027-confirme-candidature-tf1-programme-101126-2055'),
  (191,'https://www.france-vote.fr/candidats/eric-zemmour'),
  (192,'https://monvote2027.fr/candidat/zemmour'),
  (193,'https://www.franceinfo.fr/economie/retraite/reforme-des-retraites/changement-de-systeme-passage-a-60-ou-a-65-ans-capitalisation-que-proposent-les-principaux-candidats-a-l-election-presidentielle-pour-les-retraites_8215784.html'),
  (194,'https://votons-2027.fr/candidats/zemmour/programme'),
  (195,'https://candidats-presidentielle-2027.fr/candidat/eric-zemmour'),
  (196,'https://candidats-presidentielle-2027.fr/parti/reconquete'),
  (197,'https://fr.wikipedia.org/wiki/%C3%89ric_Zemmour'),
  (198,'https://marinetondelier.fr/s/Programme-2027.pdf'),
  (199,'https://www.publicsenat.fr/actualites/politique/les-ecologistes-presentent-leur-plan-de-sortie-de-crise-et-preparent-la-cohabitation'),
  (200,'https://www.lopinion.fr/economie/smic-a-2-000-euros-taxe-zucman-retraite-a-60-ans-tout-savoir-du-programme-economique-des-ecologistes'),
  (201,'https://www.tf1info.fr/politique/environnement-changement-climatique-presidentielle-en-quoi-consiste-le-conge-climatique-que-propose-marine-tondelier-2439209.html'),
  (202,'https://www.bfmtv.com/politique/elections/presidentielle/nucleaire-hausse-du-smic-gaza-taxe-zucman-le-programme-presidentiel-de-marine-tondelier-est-il-different-de-celui-du-nfp_AN-202607130506.html'),
  (203,'https://www.challenges.fr/politique/chaque-citoyen-doit-voir-au-minimum-trois-arbres-depuis-chez-soi-le-plan-de-tondelier-pour-la-sante-environnementale_643760'),
  (204,'https://fr.wikipedia.org/wiki/Marine_Tondelier'),
  (205,'https://www.lefigaro.fr/politique/fin-du-presidentialisme-instauration-d-un-isf-climatique-et-d-une-tva-verte-les-ecologistes-devoilent-leur-programme-pour-la-campagne-presidentielle-2027-20260713'),
  (206,'https://www.publicsenat.fr/actualites/politique/budget-de-la-secu-les-senateurs-ecologistes-veulent-creer-une-taxe-sur-le-cannabis'),
  (207,'https://www.lefigaro.fr/politique/il-convoque-les-sujets-de-l-extreme-droite-marine-tondelier-en-colere-contre-francois-ruffin-qui-s-est-dit-hostile-a-l-immigration-de-travail-20260501'),
  (208,'https://www.aefinfo.fr/depeche/754399-reduire-les-effectifs-augmenter-les-salaires-reformer-le-lycee-ce-que-proposent-les-ecologistes-pour-2027'),
  (209,'https://www.challenges.fr/immobilier/passoires-energetiques-tondelier-plaide-pour-un-fort-encadrement-avec-des-loyers-30-moins-chers_642999'),
  (210,'https://www.aefinfo.fr/depeche/754267-les-ecologistes-presentent-leurs-mesures-en-matiere-de-logement-et-durbanisme-visant-a-garantir-un-monde-habitable'),
  (211,'https://www.nextplz.fr/societe/567020-impots-nouvelle-taxe-redoutee-que-marine-tondelier-veut-imposer-aux-proprietaires'),
  (212,'https://votons-2027.fr/candidats/roussel/programme'),
  (213,'https://lcp.fr/actualites/fabien-roussel-officiellement-candidat-du-pcf-a-l-election-presidentielle-de-2027-441389'),
  (214,'https://lcp.fr/actualites/presidentielle-a-la-fete-de-l-huma-fabien-roussel-au-defi-de-prouver-l-utilite-d-une'),
  (215,'https://votons-2027.fr/candidats/dupont-aignan/programme/institutions'),
  (216,'https://votons-2027.fr/candidats/dupont-aignan/programme'),
  (217,'https://votons-2027.fr/candidats/dupont-aignan/programme/immigration'),
  (218,'https://votons-2027.fr/candidats/dupont-aignan/programme/economie'),
  (219,'https://www.economiematin.fr/?p=243809'),
  (220,'https://votons-2027.fr/candidats/dupont-aignan/programme/climat'),
  (221,'https://votons-2027.fr/candidats/dupont-aignan/programme/europe'),
  (222,'https://votons-2027.fr/candidats/dupont-aignan/programme/securite'),
  (223,'https://votons-2027.fr/candidats/dupont-aignan/programme/education'),
  (224,'https://votons-2027.fr/candidats/dupont-aignan/programme/sante'),
  (225,'https://votons-2027.fr/candidats/arthaud/programme'),
  (226,'https://www.lutte-ouvriere.org/medias/document/fichiers/2026/11/Depliant-NA-3nov.pdf'),
  (227,'https://nouspresident.fr/pour-une-democratie-en-continu-vive-les-etats-generaux/'),
  (228,'https://nouspresident.fr/separation-argent-etat/'),
  (229,'https://nouspresident.fr/statut-travailleurs-essentiels/'),
  (230,'https://votons-2027.fr/candidats/ruffin/programme'),
  (231,'https://nouspresident.fr/pour-proteger-notre-industrie-relocaliser-100-produits-strategiques/'),
  (232,'https://nouspresident.fr/redonner-aux-jeunes-les-clefs-de-leur-avenir/'),
  (233,'https://nouspresident.fr/travaillisme-ecologique/'),
  (234,'https://nouspresident.fr/pour-une-exception-agriculturelle-francaise/'),
  (235,'https://nouspresident.fr/education-une-ecole-de-tous-les-savoirs/'),
  (236,'https://nouspresident.fr/face-a-la-crise-du-logement-faire-sauter-le-verrou/'),
  (237,'https://assets.nationbuilder.com/laconvention/pages/2513/attachments/original/1784135398/Synthese_mesuresVfinale.pdf'),
  (238,'https://www.delphinebatho.fr/priorites/la-republique-terrestre/'),
  (239,'https://delphinebatho.fr/priorites/'),
  (240,'https://nouvelle-energie-media-prod.s3.fr-par.scw.cloud/media/legacy/2026/06/Discours-de-David-Lisnard-a-Bayeux-17062026.pdf'),
  (241,'https://cryptoast.fr/david-lisnard-programme-200-milliards-economies-salaires-nets/'),
  (242,'https://votons-2027.fr/candidats/lisnard/programme/economie'),
  (243,'https://votons-2027.fr/candidats/lisnard/programme/climat'),
  (244,'https://votons-2027.fr/candidats/lisnard/programme/institutions'),
  (245,'https://votons-2027.fr/candidats/lisnard/programme/europe'),
  (246,'https://votons-2027.fr/candidats/lisnard/programme/securite'),
  (247,'https://www.unenouvelleenergie.fr/notre-programme/securite/'),
  (248,'https://www.unenouvelleenergie.fr/notre-programme/immigration/'),
  (249,'https://votons-2027.fr/candidats/lisnard/programme/immigration'),
  (250,'https://votons-2027.fr/candidats/lisnard/programme/education'),
  (251,'https://www.unenouvelleenergie.fr/notre-programme/generer-un-renouveau-civique/'),
  (252,'https://votons-2027.fr/candidats/lisnard/programme/sante'),
  (253,'https://nouvelle-energie-media-prod.s3.fr-par.scw.cloud/media/legacy/2026/05/Livret-Sante-Nouvelle-Energie.pdf'),
  (254,'https://votons-2027.fr/candidats/bertrand/programme/institutions'),
  (255,'https://votons-2027.fr/candidats/bertrand/programme/economie'),
  (256,'https://votons-2027.fr/candidats/bertrand/programme/climat'),
  (257,'https://votons-2027.fr/candidats/bertrand/programme/securite'),
  (258,'https://votons-2027.fr/candidats/bertrand/programme/immigration'),
  (259,'https://votons-2027.fr/candidats/bertrand/programme/education'),
  (260,'https://votons-2027.fr/candidats/bertrand/programme/sante'),
  (261,'https://votons-2027.fr/candidats/villepin/programme/institutions'),
  (262,'https://votons-2027.fr/candidats/villepin/programme/economie'),
  (263,'https://votons-2027.fr/candidats/villepin/programme/climat'),
  (264,'https://lafrancehumaniste.fr/programme/reussir-a-nouveau/chapitre-10.html'),
  (265,'https://lafrancehumaniste.fr/programme/reussir-a-nouveau/chapitre-6.html'),
  (266,'https://votons-2027.fr/candidats/villepin/programme/securite'),
  (267,'https://votons-2027.fr/candidats/villepin/programme/immigration'),
  (268,'https://lafrancehumaniste.fr/programme/reussir-a-nouveau/chapitre-20.html'),
  (269,'https://votons-2027.fr/candidats/villepin/programme/education'),
  (270,'https://lafrancehumaniste.fr/programme/reussir-a-nouveau/chapitre-15.html'),
  (271,'https://lafrancehumaniste.fr/programme/reussir-a-nouveau/chapitre-13.html'),
  (272,'https://votons-2027.fr/candidats/villepin/programme/sante'),
  (273,'https://lafrancehumaniste.fr/programme/reussir-a-nouveau/chapitre-25.html'),
  (274,'https://lcp.fr/actualites/presidentielle-2027-que-retenir-des-258-propositions-du-programme-de-dominique-de'),
  (275,'https://les-patriotes.fr/wp-content/uploads/2026/09/Projet-pour-la-France-2026-v2.pdf'),
  (276,'https://les-patriotes.fr/projetpourlafrance/'),
  (277,'https://www.elyseescope.com/le-radar/francois-asselineau-point-campagne-20261208'),
  (278,'https://www.sudradio.fr/sud-radio/natacha-polony-je-lance-un-appel-aux-orphelins-de-la-politique'),
  (279,'https://www.youtube.com/watch?v=aNgAuWlnM_0&t=1606s'),
  (280,'https://www.npolony.fr/projet/monnaie'),
  (281,'https://www.npolony.fr/projet/produire'),
  (282,'https://repere2027.fr/programmes/natacha-polony/'),
  (283,'https://www.youtube.com/watch?v=JhYasmFT_uQ&t=1895s'),
  (284,'https://www.npolony.fr/projet/paysans'),
  (285,'https://www.youtube.com/watch?v=LcC11i20EPA&t=3468s'),
  (286,'https://www.youtube.com/watch?v=LcC11i20EPA&t=823s'),
  (287,'https://www.youtube.com/watch?v=LcC11i20EPA&t=849s'),
  (288,'https://www.youtube.com/watch?v=jBlFECCVs-Y&t=841s'),
  (289,'https://www.youtube.com/watch?v=jBlFECCVs-Y&t=956s'),
  (290,'https://www.youtube.com/watch?v=CUFOjHR_vY0&t=139s'),
  (291,'https://www.mollat.com/livres/3470059/natacha-polony-la-france-corps-et-ame'),
  (292,'https://www.npolony.fr/projet/main'),
  (293,'https://www.youtube.com/watch?v=yDbYR-gTmXA&t=230s'),
  (294,'https://www.npolony.fr/projet/ecoliers'),
  (295,'https://fr.finance.yahoo.com/actualites/retraite-à-60-ans-c-165527090.html'),
  (296,'https://votons-2027.fr/candidats/bouamrane/programme'),
  (297,'https://karimbouamrane2027.org/output/pdf/manifeste-karim-bouamrane-2027-v2.pdf'),
  (298,'https://becht2027.fr/chapitre/partie-8/'),
  (299,'https://lesprogrammes.org/mesures/olivier-becht/rabot-3-pour-cent-depenses/'),
  (300,'https://becht2027.fr/chapitre/partie-4/'),
  (301,'https://becht2027.fr/chapitre/partie-10/'),
  (302,'https://becht2027.fr/chapitre/partie-5/'),
  (303,'https://becht2027.fr/chapitre/partie-9/'),
  (304,'https://lesprogrammes.org/mesures/olivier-becht/ambition-phyto-zero-mesures-miroirs/'),
  (305,'https://www.assemblee-nationale.fr/dyn/17/scrutins/7905'),
  (306,'https://becht2027.fr/chapitre/partie-7/'),
  (307,'https://www.assemblee-nationale.fr/dyn/17/scrutins/1624'),
  (308,'https://lesprogrammes.org/mesures/olivier-becht/defense-engagement-citoyen/'),
  (309,'https://www.assemblee-nationale.fr/dyn/17/scrutins/8280'),
  (310,'https://becht2027.fr/chapitre/partie-6/'),
  (311,'https://lesprogrammes.org/mesures/olivier-becht/pacte-territorial-investissements/'),
  (312,'https://anasse2027.fr/programme'),
  (313,'https://anasse2027.fr/programme/programme-2022.pdf'),
  (314,'https://www.npa-revolutionnaires.org/articles/meeting-de-lancement-de-campagne-de-selma-labib-conductrice-de-bus-et-candidate-du-npa-r'),
  (315,'https://npa-revolutionnaires.org/reponse-de-selma-labib-a-philippe-juvin-rapporteur-general-de-la-commission-des-finances/'),
  (316,'https://npa-revolutionnaires.org/qui-seme-la-misere-recolte-la-colere/'),
  (317,'https://votons-2027.fr/candidats/labib/programme'),
  (318,'https://npa-revolutionnaires.org/amputation-de-lame-un-vote-raciste-et-visant-les-plus-precaires/'),
  (319,'https://npa-revolutionnaires.org/allons-zenfants-de-la-patri-i-euh/'),
  (320,'https://npa-revolutionnaires.org/loi-sru-deux-tiers-des-communes-hors-des-clous/'),
  (321,'https://www.parlons-politique.fr/elections/candidature-presidentielle-de-francis-lalanne-ce-que-son-programme-changerait-pour-les-citoyens-francais_25379/'),
  (322,'https://lcp.fr/actualites/retraites-salaires-securite-que-propose-teddy-riner-pour-la-presidentielle-444935'),
  (323,'https://repere2027.fr/programmes/teddy-riner/'),
  (324,'https://2027presidentielle.fr/uploads/candidates/documents/Programme_Sylvain_Pierre_Durif_2027Presidentielle.pdf')
),
raw(slug, codes) as (values
  ('marine-le-pen','Q001=.;Q002=2s1;Q003=.;Q004=1s2;Q005=-1d;Q006=2d;Q007=.;Q008=-2s3;Q009=.;Q010=1d;Q011=1s4;Q012=-1s4;Q013=2s5;Q014=-1s6;Q015=-1d;Q016=1d;Q017=-2s7;Q018=1s4;Q019=2s8;Q020=1s4;Q021=1s9;Q022=-1s10;Q023=-1s11;Q024=-2d;Q025=.;Q026=.;Q027=.;Q028=2s12;Q029=.;Q030=-2d;Q031=-2d;Q032=2s13;Q033=-2d;Q034=1s14;Q035=2s15;Q036=-2d;Q037=.;Q038=2s13;Q039=-1d;Q040=1d;Q041=-2d;Q042=2d;Q043=2d;Q044=2s16;Q045=2s17;Q046=-2s18;Q047=1d;Q048=-2d;Q049=1d;Q050=2s19;Q051=1s13;Q052=2s13;Q053=.;Q054=2s20;Q055=.;Q056=0d;Q057=-1d;Q058=-2s21;Q059=1d;Q060=2s13;Q061=2s22;Q062=2s8;Q063=2s13;Q064=-2s23;Q065=-2s24;Q066=2s22;Q067=-2s25;Q068=2s13;Q069=2d;Q070=2s26;Q071=1d;Q072=2s27;Q073=.;Q074=.;Q075=-2d;Q076=1d;Q077=2s28;Q078=0d;Q079=1d;Q080=.;Q081=-1s29;Q082=1d;Q083=-2s30;Q084=0d;Q085=1d;Q086=.;Q087=.;Q088=2s31;Q089=.;Q090=-1d;Q091=-2s32;Q092=-1d;Q093=2d;Q094=-2s33;Q095=-1d;Q096=0d;Q097=1d;Q098=1d;Q099=-1s34;Q100=.'),
  ('jean-luc-melenchon','Q001=2s35;Q002=2s35;Q003=2s36;Q004=2s37;Q005=2s38;Q006=.;Q007=1d;Q008=2s37;Q009=2s39;Q010=.;Q011=-2s40;Q012=2s41;Q013=-1s41;Q014=2s42;Q015=1s43;Q016=1s41;Q017=-2s44;Q018=-2s45;Q019=2s46;Q020=2s41;Q021=2s47;Q022=-2s43;Q023=-2s43;Q024=-1s48;Q025=1d;Q026=.;Q027=1s43;Q028=-2d;Q029=2s43;Q030=2s49;Q031=2s50;Q032=-2s51;Q033=.;Q034=2s52;Q035=1s53;Q036=2s54;Q037=1s50;Q038=-2s55;Q039=2s53;Q040=.;Q041=-1d;Q042=1d;Q043=2s56;Q044=0d;Q045=1s57;Q046=.;Q047=1s58;Q048=1s44;Q049=.;Q050=2s56;Q051=-1s59;Q052=-2d;Q053=1d;Q054=-2s60;Q055=-2s59;Q056=1s59;Q057=1s59;Q058=2s61;Q059=-2s59;Q060=-2s59;Q061=-2s62;Q062=-2d;Q063=-2s62;Q064=2s62;Q065=2s63;Q066=-2s43;Q067=2s64;Q068=-2d;Q069=-1d;Q070=-2d;Q071=2s65;Q072=-2s65;Q073=-1d;Q074=.;Q075=1s65;Q076=1s65;Q077=1s65;Q078=2s65;Q079=.;Q080=1s66;Q081=2s67;Q082=2s43;Q083=2s68;Q084=2s46;Q085=1s69;Q086=2s43;Q087=1d;Q088=1d;Q089=2s46;Q090=-2s70;Q091=2s71;Q092=2s72;Q093=2s71;Q094=0d;Q095=1d;Q096=0d;Q097=1s73;Q098=2s74;Q099=2s71;Q100=2s71'),
  ('edouard-philippe','Q001=.;Q002=-2s75;Q003=1d;Q004=-1s76;Q005=-1d;Q006=.;Q007=2s77;Q008=-2s78;Q009=.;Q010=2s79;Q011=2s80;Q012=-2s81;Q013=2s82;Q014=-2s83;Q015=-2s84;Q016=-2s85;Q017=-2s86;Q018=2s80;Q019=-1d;Q020=1s87;Q021=-2s88;Q022=1d;Q023=2s84;Q024=-2d;Q025=-2d;Q026=-1d;Q027=-1d;Q028=2s80;Q029=-2s84;Q030=-2s82;Q031=-1d;Q032=2s89;Q033=.;Q034=2s89;Q035=.;Q036=-1d;Q037=-2d;Q038=.;Q039=.;Q040=1d;Q041=0d;Q042=-1s90;Q043=1d;Q044=2s91;Q045=2s91;Q046=-1s90;Q047=-2s92;Q048=-1d;Q049=.;Q050=1d;Q051=1d;Q052=2s92;Q053=.;Q054=1s92;Q055=1s92;Q056=-1d;Q057=-2s92;Q058=-2s93;Q059=1s94;Q060=2s95;Q061=2s96;Q062=1d;Q063=2s97;Q064=1s98;Q065=-1s99;Q066=-1s100;Q067=-2s101;Q068=.;Q069=2s92;Q070=-2s101;Q071=1d;Q072=1s102;Q073=2s102;Q074=1d;Q075=-1d;Q076=2s91;Q077=2s103;Q078=-1d;Q079=2s102;Q080=-2d;Q081=1s93;Q082=0s104;Q083=-1s105;Q084=-1s93;Q085=1s93;Q086=.;Q087=1s93;Q088=2s106;Q089=-1d;Q090=2s93;Q091=-1d;Q092=-2s107;Q093=.;Q094=-2s108;Q095=-2s85;Q096=2s107;Q097=.;Q098=.;Q099=.;Q100=-1d'),
  ('raphael-glucksmann','Q001=.;Q002=1s109;Q003=1d;Q004=2s109;Q005=-1d;Q006=.;Q007=.;Q008=2s110;Q009=.;Q010=.;Q011=-1d;Q012=1s111;Q013=-2s112;Q014=2s110;Q015=.;Q016=1d;Q017=-2d;Q018=-1d;Q019=2d;Q020=2d;Q021=-1d;Q022=.;Q023=-2s110;Q024=-1d;Q025=.;Q026=1d;Q027=.;Q028=.;Q029=2s110;Q030=2s113;Q031=1d;Q032=1s110;Q033=.;Q034=1d;Q035=-2d;Q036=1s114;Q037=1s115;Q038=-2d;Q039=1s114;Q040=-1d;Q041=2s116;Q042=-2s117;Q043=1s118;Q044=2s119;Q045=2s120;Q046=2s116;Q047=-2d;Q048=2s117;Q049=-1d;Q050=2s118;Q051=-1s110;Q052=-1d;Q053=.;Q054=-2d;Q055=.;Q056=1d;Q057=2s110;Q058=1s110;Q059=.;Q060=-1d;Q061=1d;Q062=-1d;Q063=-2d;Q064=2s110;Q065=2d;Q066=-2d;Q067=1s121;Q068=.;Q069=.;Q070=-2d;Q071=1s122;Q072=.;Q073=.;Q074=.;Q075=-1s122;Q076=2s123;Q077=.;Q078=.;Q079=1d;Q080=1d;Q081=-1d;Q082=2s110;Q083=.;Q084=.;Q085=2s110;Q086=.;Q087=1s124;Q088=1d;Q089=1d;Q090=.;Q091=1s110;Q092=1s110;Q093=1s110;Q094=-1d;Q095=1d;Q096=2s125;Q097=-1d;Q098=1d;Q099=2s110;Q100=2s110'),
  ('gabriel-attal','Q001=-1d;Q002=-1d;Q003=.;Q004=-1d;Q005=-2s126;Q006=.;Q007=.;Q008=-1d;Q009=.;Q010=2s127;Q011=2s128;Q012=-2s129;Q013=1s130;Q014=-1d;Q015=-2s131;Q016=-2s129;Q017=-2s132;Q018=1s133;Q019=-1d;Q020=.;Q021=-2s134;Q022=2s135;Q023=2s136;Q024=-2d;Q025=-2s137;Q026=.;Q027=-1d;Q028=2s138;Q029=-1d;Q030=-2s130;Q031=-1d;Q032=2s139;Q033=-1d;Q034=1d;Q035=-2d;Q036=-2d;Q037=-2s128;Q038=-2d;Q039=1s139;Q040=.;Q041=2s132;Q042=-2d;Q043=1s140;Q044=2s141;Q045=2s142;Q046=1d;Q047=-2d;Q048=-1d;Q049=.;Q050=2s143;Q051=1d;Q052=1d;Q053=.;Q054=2s144;Q055=1d;Q056=0d;Q057=-2d;Q058=-1d;Q059=2s145;Q060=2s142;Q061=2s146;Q062=1d;Q063=2s147;Q064=1d;Q065=1d;Q066=-1s148;Q067=-1d;Q068=-1d;Q069=2d;Q070=-2s149;Q071=2s150;Q072=1d;Q073=1d;Q074=2s151;Q075=-2d;Q076=1d;Q077=1d;Q078=.;Q079=1d;Q080=-1d;Q081=-1d;Q082=0d;Q083=2s152;Q084=-1d;Q085=.;Q086=-1d;Q087=1d;Q088=2s153;Q089=-1d;Q090=.;Q091=-1d;Q092=-2d;Q093=1d;Q094=-2d;Q095=-1d;Q096=2s141;Q097=.;Q098=1d;Q099=1d;Q100=.'),
  ('bruno-retailleau','Q001=.;Q002=0d;Q003=-1d;Q004=-2s154;Q005=-2d;Q006=.;Q007=-1d;Q008=-2d;Q009=.;Q010=0d;Q011=2s155;Q012=-2s156;Q013=2s157;Q014=-1s158;Q015=-2s159;Q016=-1d;Q017=-2d;Q018=2s155;Q019=.;Q020=1s160;Q021=-2s161;Q022=2s159;Q023=2s162;Q024=-2d;Q025=-2s163;Q026=-1d;Q027=-1d;Q028=2s164;Q029=-2s165;Q030=-2s157;Q031=-1d;Q032=2s166;Q033=-2d;Q034=2s167;Q035=2s168;Q036=-2s169;Q037=-2s165;Q038=2s170;Q039=-1d;Q040=2d;Q041=-2s171;Q042=2s171;Q043=1s167;Q044=2d;Q045=2s172;Q046=.;Q047=-2d;Q048=-2d;Q049=1d;Q050=2s173;Q051=1d;Q052=2s174;Q053=.;Q054=2s175;Q055=1d;Q056=-1d;Q057=-1d;Q058=-2s176;Q059=1d;Q060=1d;Q061=2s177;Q062=2s177;Q063=2s178;Q064=-2s179;Q065=-2s180;Q066=2s181;Q067=-2d;Q068=1d;Q069=2s179;Q070=-1s182;Q071=.;Q072=1d;Q073=2s183;Q074=2s183;Q075=-2d;Q076=1d;Q077=2s184;Q078=.;Q079=1d;Q080=-1d;Q081=1s185;Q082=-1d;Q083=-2s186;Q084=-1d;Q085=.;Q086=-1d;Q087=.;Q088=.;Q089=-2d;Q090=.;Q091=-2s187;Q092=-2s188;Q093=2d;Q094=-2s187;Q095=-1d;Q096=0d;Q097=1d;Q098=1d;Q099=-1d;Q100=-1d'),
  ('eric-zemmour','Q001=.;Q002=-2s189;Q003=.;Q004=.;Q005=.;Q006=.;Q007=-1d;Q008=-2d;Q009=.;Q010=.;Q011=2s190;Q012=-2s191;Q013=1d;Q014=-2s191;Q015=-2s191;Q016=-1d;Q017=-2d;Q018=2s192;Q019=1d;Q020=.;Q021=-2s193;Q022=2s191;Q023=1d;Q024=-2d;Q025=-2s191;Q026=1d;Q027=.;Q028=1d;Q029=.;Q030=-2d;Q031=-2s191;Q032=2s192;Q033=-2s194;Q034=2d;Q035=1d;Q036=-2s191;Q037=-2d;Q038=2s195;Q039=-1d;Q040=2d;Q041=-2s194;Q042=2d;Q043=2d;Q044=2s195;Q045=2d;Q046=-2s195;Q047=0d;Q048=-2s194;Q049=1d;Q050=2d;Q051=2d;Q052=2s196;Q053=.;Q054=2s192;Q055=1d;Q056=-1d;Q057=-2d;Q058=-2s191;Q059=2d;Q060=2s192;Q061=2d;Q062=2s191;Q063=2s197;Q064=-2d;Q065=-2s197;Q066=2s194;Q067=-2s194;Q068=2s192;Q069=2d;Q070=1d;Q071=.;Q072=2s191;Q073=2s191;Q074=1d;Q075=-2s191;Q076=-1d;Q077=2s191;Q078=.;Q079=1d;Q080=-1d;Q081=-1d;Q082=0d;Q083=-2s192;Q084=-1d;Q085=.;Q086=.;Q087=.;Q088=2d;Q089=-1d;Q090=-1d;Q091=-2d;Q092=-1d;Q093=2d;Q094=-2d;Q095=.;Q096=-1d;Q097=1d;Q098=2d;Q099=.;Q100=-2d'),
  ('marine-tondelier','Q001=.;Q002=1d;Q003=1s198;Q004=2s198;Q005=-2s198;Q006=2s198;Q007=.;Q008=2s198;Q009=.;Q010=.;Q011=-2s199;Q012=2s200;Q013=-2s200;Q014=2s200;Q015=1s198;Q016=2s200;Q017=-2d;Q018=-2s199;Q019=2d;Q020=2d;Q021=1s200;Q022=-2s198;Q023=-2s200;Q024=-1d;Q025=-1d;Q026=1d;Q027=2d;Q028=-2s200;Q029=1d;Q030=2s200;Q031=2s201;Q032=-2s202;Q033=-2s198;Q034=2d;Q035=-2d;Q036=2s203;Q037=2s198;Q038=-2d;Q039=2s199;Q040=-2s204;Q041=2s205;Q042=-2d;Q043=1s198;Q044=1d;Q045=1s198;Q046=1s198;Q047=-1d;Q048=2d;Q049=-1d;Q050=2d;Q051=-1s202;Q052=-2d;Q053=2s198;Q054=-2s198;Q055=-2s198;Q056=1d;Q057=2s198;Q058=2s206;Q059=-2s198;Q060=-2s198;Q061=-2d;Q062=-1d;Q063=-1d;Q064=2s207;Q065=2d;Q066=-2s198;Q067=1d;Q068=-2d;Q069=-1d;Q070=-2d;Q071=2s208;Q072=.;Q073=.;Q074=.;Q075=-1s198;Q076=-2d;Q077=1d;Q078=2d;Q079=.;Q080=1d;Q081=1s198;Q082=1d;Q083=2s198;Q084=2s198;Q085=2s203;Q086=2s198;Q087=1s198;Q088=1d;Q089=2s198;Q090=.;Q091=1d;Q092=2s209;Q093=1d;Q094=2s210;Q095=1s211;Q096=2s199;Q097=1s198;Q098=.;Q099=1d;Q100=1d'),
  ('fabien-roussel','Q001=.;Q002=2d;Q003=1d;Q004=2d;Q005=-1d;Q006=.;Q007=.;Q008=2d;Q009=.;Q010=-1d;Q011=-2d;Q012=2s212;Q013=-1d;Q014=2d;Q015=2s212;Q016=2d;Q017=-1d;Q018=-2d;Q019=2d;Q020=2s213;Q021=2s212;Q022=-1d;Q023=-2d;Q024=-1d;Q025=2d;Q026=.;Q027=2d;Q028=-2d;Q029=2d;Q030=2d;Q031=1d;Q032=2s212;Q033=-1d;Q034=1d;Q035=2d;Q036=1d;Q037=-1d;Q038=-2d;Q039=2d;Q040=1d;Q041=-2d;Q042=1d;Q043=1d;Q044=-2s214;Q045=-2s212;Q046=-1d;Q047=2s212;Q048=-1d;Q049=.;Q050=2d;Q051=0d;Q052=-2d;Q053=2d;Q054=-2d;Q055=-2d;Q056=1d;Q057=2d;Q058=-2d;Q059=-1d;Q060=-2d;Q061=.;Q062=-2d;Q063=-1d;Q064=2d;Q065=2d;Q066=-2d;Q067=2d;Q068=-1d;Q069=.;Q070=-2d;Q071=1d;Q072=.;Q073=-1d;Q074=-1d;Q075=.;Q076=-2d;Q077=2d;Q078=2d;Q079=.;Q080=2s212;Q081=1d;Q082=2s212;Q083=.;Q084=2d;Q085=1d;Q086=2d;Q087=2d;Q088=2d;Q089=2d;Q090=.;Q091=2d;Q092=2d;Q093=2d;Q094=-1d;Q095=2d;Q096=-1d;Q097=.;Q098=1d;Q099=1d;Q100=2s212'),
  ('nicolas-dupont-aignan','Q001=1s215;Q002=2s216;Q003=.;Q004=1d;Q005=-2s215;Q006=2s216;Q007=.;Q008=-2s217;Q009=2s216;Q010=-1s215;Q011=1d;Q012=-2s218;Q013=2s218;Q014=1s219;Q015=.;Q016=0d;Q017=1d;Q018=0d;Q019=1s220;Q020=2s218;Q021=-1d;Q022=2d;Q023=2d;Q024=-2d;Q025=-2d;Q026=.;Q027=1d;Q028=2s218;Q029=-1d;Q030=-2s218;Q031=-1d;Q032=2s216;Q033=-2s220;Q034=1s220;Q035=2s220;Q036=-2s220;Q037=-1d;Q038=2s216;Q039=2s216;Q040=2d;Q041=-2s216;Q042=2s221;Q043=2s221;Q044=2s221;Q045=2s222;Q046=-2s216;Q047=.;Q048=-2s216;Q049=1s221;Q050=2s218;Q051=2s222;Q052=2s222;Q053=.;Q054=2s216;Q055=.;Q056=0d;Q057=-2s222;Q058=-2d;Q059=1s222;Q060=2s222;Q061=1s217;Q062=2s217;Q063=2s216;Q064=-2s217;Q065=-2s217;Q066=2s216;Q067=-2s217;Q068=2d;Q069=2s217;Q070=2s216;Q071=.;Q072=2s216;Q073=.;Q074=2s223;Q075=-1d;Q076=2s222;Q077=2s223;Q078=.;Q079=2s223;Q080=.;Q081=.;Q082=1s224;Q083=.;Q084=.;Q085=1d;Q086=.;Q087=1d;Q088=.;Q089=-1d;Q090=-2d;Q091=-1d;Q092=-1d;Q093=2s215;Q094=-2s215;Q095=.;Q096=-2s215;Q097=1s215;Q098=2s215;Q099=2s218;Q100=.'),
  ('nathalie-arthaud','Q001=.;Q002=.;Q003=.;Q004=.;Q005=.;Q006=.;Q007=.;Q008=2s225;Q009=.;Q010=.;Q011=-2s226;Q012=2d;Q013=-1d;Q014=2s226;Q015=2s226;Q016=2d;Q017=.;Q018=-2d;Q019=2d;Q020=1d;Q021=2d;Q022=-2d;Q023=-2s226;Q024=.;Q025=2d;Q026=.;Q027=2d;Q028=-2d;Q029=2d;Q030=2d;Q031=1d;Q032=.;Q033=.;Q034=-1d;Q035=.;Q036=1d;Q037=.;Q038=.;Q039=.;Q040=.;Q041=-1d;Q042=.;Q043=.;Q044=-2s226;Q045=-2d;Q046=.;Q047=2s225;Q048=-1d;Q049=.;Q050=.;Q051=-2d;Q052=-2d;Q053=.;Q054=-2d;Q055=-2d;Q056=1d;Q057=1d;Q058=1d;Q059=-2d;Q060=-2d;Q061=-2d;Q062=-2d;Q063=-2d;Q064=2s225;Q065=2d;Q066=-2d;Q067=2d;Q068=-2d;Q069=-1d;Q070=-2d;Q071=2d;Q072=-1d;Q073=-2d;Q074=-1d;Q075=2d;Q076=-2s226;Q077=.;Q078=2d;Q079=.;Q080=1d;Q081=.;Q082=2d;Q083=2s225;Q084=1d;Q085=1d;Q086=.;Q087=.;Q088=1d;Q089=.;Q090=.;Q091=.;Q092=1d;Q093=2d;Q094=.;Q095=.;Q096=.;Q097=.;Q098=.;Q099=.;Q100=1d'),
  ('francois-ruffin','Q001=.;Q002=2s227;Q003=.;Q004=1d;Q005=.;Q006=.;Q007=1s228;Q008=.;Q009=1d;Q010=.;Q011=-1d;Q012=2d;Q013=-1d;Q014=2s229;Q015=.;Q016=2s230;Q017=-2d;Q018=-1d;Q019=2s231;Q020=1d;Q021=1d;Q022=-1d;Q023=-2d;Q024=.;Q025=.;Q026=.;Q027=1s232;Q028=-1s231;Q029=1d;Q030=1d;Q031=1d;Q032=1s230;Q033=.;Q034=2s231;Q035=-1s233;Q036=2s234;Q037=.;Q038=-2s233;Q039=2s230;Q040=.;Q041=-1d;Q042=.;Q043=2s234;Q044=.;Q045=.;Q046=.;Q047=.;Q048=.;Q049=-1s231;Q050=2s230;Q051=.;Q052=.;Q053=.;Q054=.;Q055=.;Q056=.;Q057=.;Q058=.;Q059=.;Q060=.;Q061=.;Q062=.;Q063=.;Q064=1d;Q065=1d;Q066=-2d;Q067=.;Q068=.;Q069=.;Q070=.;Q071=1d;Q072=.;Q073=.;Q074=.;Q075=0s235;Q076=-1d;Q077=2s235;Q078=1d;Q079=.;Q080=1s232;Q081=1d;Q082=1d;Q083=.;Q084=.;Q085=.;Q086=.;Q087=1d;Q088=.;Q089=.;Q090=.;Q091=1d;Q092=2s236;Q093=1d;Q094=-1d;Q095=2s236;Q096=.;Q097=1d;Q098=.;Q099=2s236;Q100=1d'),
  ('bernard-cazeneuve','Q001=.;Q002=-1d;Q003=.;Q004=-1d;Q005=-2d;Q006=1s237;Q007=.;Q008=.;Q009=.;Q010=.;Q011=0d;Q012=1d;Q013=-1d;Q014=.;Q015=-2d;Q016=.;Q017=-2d;Q018=0d;Q019=.;Q020=.;Q021=-2d;Q022=.;Q023=.;Q024=-2d;Q025=-2d;Q026=1d;Q027=2s237;Q028=.;Q029=.;Q030=1d;Q031=1d;Q032=1s237;Q033=.;Q034=1d;Q035=.;Q036=1s237;Q037=-1d;Q038=1d;Q039=1s237;Q040=.;Q041=1s237;Q042=-1d;Q043=1d;Q044=1s237;Q045=2d;Q046=.;Q047=.;Q048=1d;Q049=.;Q050=1d;Q051=-1d;Q052=.;Q053=.;Q054=.;Q055=.;Q056=1d;Q057=1s237;Q058=-1d;Q059=.;Q060=-1d;Q061=.;Q062=.;Q063=.;Q064=.;Q065=1d;Q066=-2d;Q067=1d;Q068=.;Q069=1d;Q070=-2d;Q071=.;Q072=.;Q073=.;Q074=.;Q075=-2d;Q076=.;Q077=1d;Q078=.;Q079=.;Q080=.;Q081=.;Q082=1d;Q083=.;Q084=.;Q085=.;Q086=.;Q087=2s237;Q088=.;Q089=.;Q090=.;Q091=1d;Q092=1d;Q093=1s237;Q094=-1d;Q095=.;Q096=1s237;Q097=.;Q098=.;Q099=.;Q100=1d'),
  ('delphine-batho','Q001=.;Q002=.;Q003=.;Q004=1d;Q005=.;Q006=.;Q007=.;Q008=.;Q009=.;Q010=.;Q011=.;Q012=1d;Q013=.;Q014=1d;Q015=.;Q016=1d;Q017=-2d;Q018=.;Q019=1d;Q020=1d;Q021=.;Q022=-1d;Q023=.;Q024=.;Q025=.;Q026=.;Q027=.;Q028=.;Q029=.;Q030=.;Q031=2s238;Q032=-2d;Q033=1d;Q034=2d;Q035=-2d;Q036=2s239;Q037=1d;Q038=-1d;Q039=2s239;Q040=-1d;Q041=.;Q042=.;Q043=1d;Q044=1d;Q045=.;Q046=.;Q047=.;Q048=.;Q049=.;Q050=1d;Q051=.;Q052=.;Q053=.;Q054=.;Q055=-1d;Q056=.;Q057=.;Q058=.;Q059=.;Q060=.;Q061=.;Q062=.;Q063=.;Q064=.;Q065=1d;Q066=-2d;Q067=.;Q068=.;Q069=.;Q070=.;Q071=.;Q072=.;Q073=.;Q074=.;Q075=.;Q076=.;Q077=.;Q078=.;Q079=.;Q080=.;Q081=1s239;Q082=1d;Q083=.;Q084=.;Q085=1d;Q086=.;Q087=.;Q088=.;Q089=.;Q090=.;Q091=1d;Q092=.;Q093=1d;Q094=1d;Q095=1d;Q096=1s238;Q097=.;Q098=.;Q099=1d;Q100=.'),
  ('david-lisnard','Q001=-1d;Q002=2s240;Q003=.;Q004=.;Q005=-2s240;Q006=1s240;Q007=.;Q008=-2d;Q009=.;Q010=1d;Q011=2s241;Q012=-2s242;Q013=1d;Q014=-1d;Q015=-1s242;Q016=-2d;Q017=-2d;Q018=2s242;Q019=-1d;Q020=.;Q021=-2s242;Q022=2d;Q023=1d;Q024=-2d;Q025=-2d;Q026=-1d;Q027=-1s242;Q028=2s242;Q029=-2d;Q030=-2d;Q031=-1s243;Q032=2s243;Q033=-2d;Q034=1d;Q035=2s240;Q036=-2s243;Q037=-2s244;Q038=1s243;Q039=.;Q040=2d;Q041=-2s240;Q042=1s245;Q043=2s245;Q044=2d;Q045=2d;Q046=-1d;Q047=-1d;Q048=-2d;Q049=1d;Q050=2s245;Q051=2d;Q052=2s246;Q053=.;Q054=2s246;Q055=1s247;Q056=1d;Q057=0d;Q058=-2d;Q059=2d;Q060=2d;Q061=1s248;Q062=2s248;Q063=2s248;Q064=-2s248;Q065=-2s249;Q066=2s249;Q067=-2s248;Q068=2d;Q069=2d;Q070=-1d;Q071=-1d;Q072=1d;Q073=2s250;Q074=1s250;Q075=-2s250;Q076=1d;Q077=1s251;Q078=-1d;Q079=1d;Q080=-1d;Q081=-2s252;Q082=-1s252;Q083=.;Q084=-1d;Q085=2s253;Q086=-1d;Q087=1s253;Q088=2s252;Q089=-2d;Q090=.;Q091=-2s244;Q092=-2d;Q093=1s251;Q094=-1s243;Q095=-1d;Q096=2s244;Q097=.;Q098=1s242;Q099=.;Q100=.'),
  ('xavier-bertrand','Q001=.;Q002=-1d;Q003=.;Q004=-1d;Q005=-2d;Q006=-1s254;Q007=.;Q008=-2d;Q009=.;Q010=1d;Q011=1d;Q012=-2d;Q013=1d;Q014=-1d;Q015=-1s255;Q016=-1d;Q017=-2d;Q018=1d;Q019=1d;Q020=.;Q021=-2s255;Q022=2d;Q023=1d;Q024=-2d;Q025=-2d;Q026=.;Q027=.;Q028=1d;Q029=.;Q030=-2d;Q031=-1d;Q032=2d;Q033=-2d;Q034=1d;Q035=1d;Q036=-1d;Q037=-1d;Q038=2s256;Q039=.;Q040=2d;Q041=-1d;Q042=1d;Q043=2d;Q044=2d;Q045=2d;Q046=-1d;Q047=.;Q048=-2d;Q049=.;Q050=1d;Q051=2d;Q052=2s257;Q053=.;Q054=2s257;Q055=1d;Q056=0d;Q057=-1d;Q058=-2d;Q059=2d;Q060=2s257;Q061=2s258;Q062=2s258;Q063=1s258;Q064=-2s258;Q065=-2d;Q066=2s258;Q067=-1d;Q068=2d;Q069=2d;Q070=-1d;Q071=.;Q072=1d;Q073=2s259;Q074=1d;Q075=-2d;Q076=1d;Q077=1d;Q078=.;Q079=1d;Q080=.;Q081=-2s260;Q082=.;Q083=-1s260;Q084=.;Q085=1d;Q086=.;Q087=.;Q088=1d;Q089=-1d;Q090=.;Q091=.;Q092=-1d;Q093=2s259;Q094=.;Q095=.;Q096=2s254;Q097=.;Q098=1d;Q099=.;Q100=.'),
  ('dominique-de-villepin','Q001=1s261;Q002=1s261;Q003=.;Q004=.;Q005=.;Q006=.;Q007=.;Q008=.;Q009=.;Q010=.;Q011=1d;Q012=2s262;Q013=1s262;Q014=-1d;Q015=.;Q016=1d;Q017=-2d;Q018=1s262;Q019=1s262;Q020=.;Q021=-1d;Q022=.;Q023=.;Q024=-1d;Q025=-1d;Q026=1d;Q027=.;Q028=1s262;Q029=.;Q030=1s262;Q031=1d;Q032=1s263;Q033=.;Q034=2s264;Q035=.;Q036=1s263;Q037=.;Q038=.;Q039=1d;Q040=.;Q041=1s264;Q042=.;Q043=.;Q044=2s265;Q045=1d;Q046=0d;Q047=.;Q048=1d;Q049=.;Q050=1d;Q051=0d;Q052=.;Q053=.;Q054=.;Q055=.;Q056=2s266;Q057=0d;Q058=.;Q059=.;Q060=1d;Q061=1s267;Q062=.;Q063=.;Q064=.;Q065=1d;Q066=-1d;Q067=.;Q068=.;Q069=.;Q070=-2d;Q071=0d;Q072=.;Q073=1d;Q074=.;Q075=-2d;Q076=-1d;Q077=1s268;Q078=-1s269;Q079=2s268;Q080=1s270;Q081=-1d;Q082=.;Q083=.;Q084=1s271;Q085=2s272;Q086=.;Q087=2s270;Q088=.;Q089=.;Q090=.;Q091=.;Q092=.;Q093=2s273;Q094=1s263;Q095=.;Q096=1s274;Q097=.;Q098=.;Q099=.;Q100=1d'),
  ('florian-philippot','Q001=.;Q002=2s275;Q003=1d;Q004=2d;Q005=.;Q006=.;Q007=1d;Q008=-2d;Q009=1d;Q010=1d;Q011=1s275;Q012=1d;Q013=1s275;Q014=1d;Q015=.;Q016=1d;Q017=2s276;Q018=1s275;Q019=1d;Q020=2s275;Q021=1s275;Q022=.;Q023=-2s275;Q024=.;Q025=.;Q026=.;Q027=.;Q028=.;Q029=.;Q030=1d;Q031=0d;Q032=2s276;Q033=-2s276;Q034=1d;Q035=1d;Q036=1d;Q037=.;Q038=2s276;Q039=.;Q040=1d;Q041=-2s276;Q042=2d;Q043=1d;Q044=2d;Q045=2s275;Q046=-2d;Q047=0d;Q048=-2s276;Q049=1s275;Q050=2s276;Q051=1s276;Q052=2s276;Q053=.;Q054=2s275;Q055=-1d;Q056=.;Q057=-2d;Q058=.;Q059=1d;Q060=2s276;Q061=1d;Q062=1d;Q063=2s275;Q064=-2s275;Q065=-1d;Q066=1d;Q067=-2d;Q068=1d;Q069=2s275;Q070=2s275;Q071=.;Q072=2d;Q073=-2d;Q074=1d;Q075=.;Q076=1d;Q077=1s276;Q078=.;Q079=1d;Q080=.;Q081=-1d;Q082=1d;Q083=-1d;Q084=1d;Q085=1d;Q086=.;Q087=1s275;Q088=.;Q089=.;Q090=-2s276;Q091=.;Q092=.;Q093=1s276;Q094=1d;Q095=.;Q096=-1d;Q097=.;Q098=.;Q099=.;Q100=.'),
  ('francois-asselineau','Q001=.;Q002=2d;Q003=.;Q004=1d;Q005=-1d;Q006=1d;Q007=.;Q008=-2d;Q009=.;Q010=2d;Q011=.;Q012=1d;Q013=1d;Q014=2d;Q015=.;Q016=.;Q017=2s277;Q018=.;Q019=1d;Q020=2d;Q021=1d;Q022=.;Q023=2d;Q024=.;Q025=.;Q026=.;Q027=.;Q028=2d;Q029=.;Q030=.;Q031=.;Q032=2d;Q033=.;Q034=1d;Q035=.;Q036=1d;Q037=.;Q038=.;Q039=.;Q040=.;Q041=-2s277;Q042=2d;Q043=1d;Q044=2d;Q045=2d;Q046=-2d;Q047=1d;Q048=-2d;Q049=2d;Q050=2d;Q051=1d;Q052=2d;Q053=.;Q054=.;Q055=.;Q056=1d;Q057=0d;Q058=.;Q059=1d;Q060=.;Q061=.;Q062=.;Q063=1d;Q064=-1d;Q065=-1d;Q066=.;Q067=-1d;Q068=1d;Q069=2d;Q070=2d;Q071=.;Q072=1d;Q073=.;Q074=1d;Q075=.;Q076=.;Q077=2d;Q078=.;Q079=1d;Q080=1d;Q081=-1d;Q082=2d;Q083=.;Q084=1d;Q085=1d;Q086=.;Q087=.;Q088=.;Q089=.;Q090=-2d;Q091=.;Q092=.;Q093=2d;Q094=-1d;Q095=.;Q096=-2d;Q097=.;Q098=.;Q099=.;Q100=.'),
  ('jean-lassalle','Q001=.;Q002=2d;Q003=.;Q004=.;Q005=.;Q006=.;Q007=.;Q008=.;Q009=1d;Q010=.;Q011=.;Q012=2d;Q013=1d;Q014=1d;Q015=.;Q016=.;Q017=.;Q018=.;Q019=.;Q020=.;Q021=.;Q022=.;Q023=.;Q024=.;Q025=.;Q026=.;Q027=.;Q028=1d;Q029=.;Q030=.;Q031=.;Q032=1d;Q033=.;Q034=.;Q035=.;Q036=.;Q037=.;Q038=-1d;Q039=.;Q040=2d;Q041=-1d;Q042=.;Q043=1d;Q044=.;Q045=.;Q046=.;Q047=2d;Q048=.;Q049=.;Q050=.;Q051=1d;Q052=.;Q053=.;Q054=.;Q055=.;Q056=.;Q057=.;Q058=2d;Q059=.;Q060=.;Q061=1d;Q062=.;Q063=.;Q064=.;Q065=.;Q066=.;Q067=.;Q068=.;Q069=1d;Q070=.;Q071=.;Q072=.;Q073=1d;Q074=.;Q075=.;Q076=2d;Q077=1d;Q078=.;Q079=.;Q080=.;Q081=0d;Q082=1d;Q083=.;Q084=.;Q085=1d;Q086=.;Q087=.;Q088=.;Q089=.;Q090=.;Q091=.;Q092=.;Q093=2d;Q094=.;Q095=.;Q096=1d;Q097=1d;Q098=2d;Q099=.;Q100=.'),
  ('natacha-polony','Q001=.;Q002=1d;Q003=.;Q004=.;Q005=.;Q006=.;Q007=.;Q008=-1d;Q009=.;Q010=.;Q011=1s278;Q012=.;Q013=.;Q014=1s279;Q015=-2d;Q016=1d;Q017=-2s280;Q018=0d;Q019=2s281;Q020=1d;Q021=-1d;Q022=1d;Q023=.;Q024=-1d;Q025=-2d;Q026=.;Q027=1d;Q028=1s282;Q029=.;Q030=.;Q031=-1d;Q032=2s283;Q033=.;Q034=1s282;Q035=.;Q036=1d;Q037=-1d;Q038=.;Q039=.;Q040=.;Q041=-2d;Q042=1d;Q043=1s284;Q044=1s285;Q045=2d;Q046=.;Q047=.;Q048=-2d;Q049=.;Q050=2d;Q051=.;Q052=2s286;Q053=.;Q054=1d;Q055=-1d;Q056=.;Q057=-1s287;Q058=1d;Q059=.;Q060=.;Q061=1d;Q062=1d;Q063=1s288;Q064=.;Q065=.;Q066=.;Q067=-2s289;Q068=.;Q069=2d;Q070=-1d;Q071=1s290;Q072=2s291;Q073=.;Q074=1d;Q075=.;Q076=2s291;Q077=2s292;Q078=.;Q079=.;Q080=.;Q081=.;Q082=1s293;Q083=.;Q084=.;Q085=.;Q086=.;Q087=1d;Q088=1d;Q089=.;Q090=.;Q091=1d;Q092=.;Q093=2s294;Q094=-1d;Q095=.;Q096=0d;Q097=.;Q098=.;Q099=.;Q100=.'),
  ('karim-bouamrane','Q001=.;Q002=.;Q003=.;Q004=.;Q005=.;Q006=.;Q007=.;Q008=.;Q009=.;Q010=.;Q011=0d;Q012=1d;Q013=.;Q014=1d;Q015=.;Q016=1d;Q017=-2d;Q018=.;Q019=1d;Q020=.;Q021=-2s295;Q022=.;Q023=.;Q024=.;Q025=.;Q026=.;Q027=1d;Q028=.;Q029=1d;Q030=1d;Q031=.;Q032=1d;Q033=.;Q034=1d;Q035=.;Q036=.;Q037=.;Q038=-1d;Q039=1s296;Q040=.;Q041=1d;Q042=.;Q043=.;Q044=1s297;Q045=2s297;Q046=.;Q047=-1d;Q048=.;Q049=.;Q050=1s297;Q051=1d;Q052=.;Q053=.;Q054=.;Q055=.;Q056=1d;Q057=.;Q058=.;Q059=.;Q060=.;Q061=.;Q062=.;Q063=.;Q064=1d;Q065=1d;Q066=-2d;Q067=1d;Q068=-1d;Q069=.;Q070=-2d;Q071=.;Q072=.;Q073=.;Q074=.;Q075=-1d;Q076=.;Q077=1s296;Q078=1d;Q079=.;Q080=.;Q081=.;Q082=1d;Q083=1d;Q084=1d;Q085=.;Q086=.;Q087=.;Q088=1d;Q089=.;Q090=.;Q091=1d;Q092=1d;Q093=1d;Q094=-1d;Q095=.;Q096=1d;Q097=.;Q098=.;Q099=.;Q100=1d'),
  ('olivier-becht','Q001=.;Q002=2s298;Q003=.;Q004=.;Q005=.;Q006=.;Q007=.;Q008=.;Q009=.;Q010=.;Q011=2s299;Q012=-2d;Q013=1s300;Q014=-1d;Q015=-2d;Q016=-2d;Q017=-2d;Q018=1s301;Q019=.;Q020=2s301;Q021=-1d;Q022=1s302;Q023=1s302;Q024=-2d;Q025=-2d;Q026=.;Q027=1d;Q028=1d;Q029=.;Q030=-2d;Q031=1d;Q032=1d;Q033=-2d;Q034=2s303;Q035=.;Q036=1s304;Q037=-2d;Q038=.;Q039=.;Q040=.;Q041=2s303;Q042=-1d;Q043=.;Q044=2s305;Q045=2s303;Q046=1s303;Q047=-1d;Q048=2s303;Q049=1s303;Q050=1d;Q051=1s306;Q052=1d;Q053=.;Q054=1s307;Q055=.;Q056=.;Q057=1d;Q058=-2s306;Q059=1d;Q060=2s306;Q061=2s306;Q062=1d;Q063=2s306;Q064=-1d;Q065=.;Q066=.;Q067=-1s306;Q068=.;Q069=2s306;Q070=-2d;Q071=.;Q072=.;Q073=.;Q074=.;Q075=.;Q076=1s308;Q077=.;Q078=.;Q079=1d;Q080=-1s302;Q081=.;Q082=.;Q083=2s309;Q084=.;Q085=1s310;Q086=.;Q087=1s310;Q088=1d;Q089=.;Q090=1d;Q091=.;Q092=.;Q093=1s311;Q094=-2s300;Q095=.;Q096=2s298;Q097=.;Q098=.;Q099=.;Q100=.'),
  ('anasse-kazib','Q001=.;Q002=.;Q003=.;Q004=1d;Q005=2s312;Q006=-2s312;Q007=.;Q008=2s313;Q009=2d;Q010=.;Q011=-2s312;Q012=2d;Q013=-2d;Q014=2s312;Q015=2s312;Q016=2d;Q017=-2d;Q018=-2d;Q019=1d;Q020=2d;Q021=2s312;Q022=-2d;Q023=-2d;Q024=1d;Q025=2s312;Q026=.;Q027=2s312;Q028=-2d;Q029=2d;Q030=2d;Q031=2d;Q032=-2d;Q033=.;Q034=.;Q035=.;Q036=1d;Q037=.;Q038=-1d;Q039=1d;Q040=.;Q041=0d;Q042=-1d;Q043=.;Q044=-2s312;Q045=-2d;Q046=.;Q047=2s312;Q048=.;Q049=.;Q050=.;Q051=-2d;Q052=-2d;Q053=.;Q054=-2d;Q055=-2d;Q056=.;Q057=1d;Q058=2s313;Q059=-2d;Q060=-2d;Q061=-2d;Q062=-2d;Q063=-2s313;Q064=2s312;Q065=2d;Q066=-2d;Q067=2d;Q068=-2d;Q069=-2d;Q070=-2d;Q071=1d;Q072=-1d;Q073=.;Q074=-1d;Q075=2d;Q076=-2s312;Q077=.;Q078=2d;Q079=.;Q080=2s312;Q081=.;Q082=2d;Q083=.;Q084=2d;Q085=1d;Q086=1d;Q087=.;Q088=2d;Q089=2s313;Q090=-1d;Q091=2d;Q092=2s312;Q093=2d;Q094=-1d;Q095=2d;Q096=.;Q097=.;Q098=.;Q099=1d;Q100=2s312'),
  ('selma-labib','Q001=.;Q002=.;Q003=.;Q004=.;Q005=.;Q006=.;Q007=.;Q008=2s314;Q009=2d;Q010=.;Q011=-2s315;Q012=2d;Q013=-2d;Q014=2s316;Q015=2s314;Q016=2s315;Q017=-2d;Q018=-2s315;Q019=1d;Q020=2s315;Q021=2d;Q022=-2d;Q023=-2d;Q024=.;Q025=2d;Q026=.;Q027=2d;Q028=-2s315;Q029=2d;Q030=2d;Q031=2d;Q032=-2d;Q033=.;Q034=.;Q035=.;Q036=2d;Q037=.;Q038=.;Q039=.;Q040=.;Q041=-1d;Q042=.;Q043=.;Q044=-2s314;Q045=-2d;Q046=.;Q047=2d;Q048=.;Q049=.;Q050=.;Q051=-2s315;Q052=-2d;Q053=.;Q054=-2d;Q055=-2s317;Q056=.;Q057=.;Q058=1d;Q059=-2d;Q060=-2d;Q061=-2d;Q062=-2s314;Q063=-2d;Q064=2s317;Q065=2d;Q066=-2s318;Q067=2d;Q068=-2d;Q069=-2d;Q070=-2s314;Q071=2d;Q072=.;Q073=.;Q074=.;Q075=2d;Q076=-2s319;Q077=.;Q078=2d;Q079=.;Q080=2d;Q081=.;Q082=2d;Q083=.;Q084=2d;Q085=.;Q086=2d;Q087=.;Q088=.;Q089=2d;Q090=.;Q091=2s320;Q092=2d;Q093=2d;Q094=.;Q095=2d;Q096=.;Q097=.;Q098=.;Q099=.;Q100=2d'),
  ('francis-lalanne','Q001=.;Q002=2s321;Q003=.;Q004=.;Q005=.;Q006=.;Q007=.;Q008=.;Q009=1d;Q010=.;Q011=.;Q012=1d;Q013=.;Q014=.;Q015=.;Q016=.;Q017=2s321;Q018=.;Q019=.;Q020=.;Q021=.;Q022=.;Q023=.;Q024=.;Q025=.;Q026=.;Q027=.;Q028=.;Q029=.;Q030=.;Q031=1d;Q032=.;Q033=.;Q034=.;Q035=.;Q036=1d;Q037=.;Q038=-1d;Q039=.;Q040=.;Q041=-2s321;Q042=2d;Q043=1d;Q044=.;Q045=.;Q046=-2d;Q047=.;Q048=-2d;Q049=1d;Q050=1d;Q051=.;Q052=.;Q053=.;Q054=.;Q055=-2d;Q056=.;Q057=.;Q058=.;Q059=-1d;Q060=.;Q061=.;Q062=.;Q063=.;Q064=.;Q065=.;Q066=.;Q067=.;Q068=.;Q069=.;Q070=1d;Q071=1d;Q072=.;Q073=.;Q074=.;Q075=.;Q076=.;Q077=.;Q078=.;Q079=.;Q080=.;Q081=.;Q082=1d;Q083=.;Q084=.;Q085=.;Q086=.;Q087=.;Q088=.;Q089=.;Q090=-2d;Q091=.;Q092=.;Q093=.;Q094=.;Q095=.;Q096=.;Q097=.;Q098=.;Q099=.;Q100=1d'),
  ('teddy-riner','Q001=.;Q002=.;Q003=.;Q004=.;Q005=.;Q006=.;Q007=.;Q008=.;Q009=.;Q010=.;Q011=1s322;Q012=.;Q013=.;Q014=.;Q015=-2s322;Q016=-1d;Q017=-2d;Q018=1s322;Q019=.;Q020=.;Q021=-2d;Q022=.;Q023=.;Q024=.;Q025=-2d;Q026=.;Q027=.;Q028=2s322;Q029=.;Q030=.;Q031=-1d;Q032=.;Q033=.;Q034=.;Q035=.;Q036=.;Q037=.;Q038=.;Q039=.;Q040=.;Q041=.;Q042=.;Q043=.;Q044=1s323;Q045=.;Q046=.;Q047=1d;Q048=.;Q049=.;Q050=.;Q051=.;Q052=.;Q053=.;Q054=.;Q055=.;Q056=.;Q057=.;Q058=.;Q059=.;Q060=.;Q061=.;Q062=.;Q063=.;Q064=.;Q065=.;Q066=.;Q067=.;Q068=.;Q069=.;Q070=.;Q071=.;Q072=.;Q073=.;Q074=.;Q075=.;Q076=.;Q077=1d;Q078=.;Q079=.;Q080=.;Q081=.;Q082=1s323;Q083=.;Q084=.;Q085=.;Q086=.;Q087=.;Q088=.;Q089=.;Q090=.;Q091=.;Q092=.;Q093=1d;Q094=.;Q095=.;Q096=.;Q097=.;Q098=.;Q099=.;Q100=.'),
  ('sylvain-durif','Q001=.;Q002=.;Q003=.;Q004=.;Q005=.;Q006=.;Q007=.;Q008=2d;Q009=.;Q010=.;Q011=.;Q012=-2s324;Q013=2s324;Q014=.;Q015=.;Q016=-2s324;Q017=.;Q018=.;Q019=.;Q020=-1d;Q021=.;Q022=.;Q023=.;Q024=1d;Q025=.;Q026=.;Q027=.;Q028=.;Q029=.;Q030=-2s324;Q031=1d;Q032=-2s324;Q033=-1d;Q034=-2d;Q035=.;Q036=2d;Q037=.;Q038=.;Q039=.;Q040=.;Q041=-2d;Q042=1d;Q043=.;Q044=-2s324;Q045=-2s324;Q046=.;Q047=2d;Q048=.;Q049=.;Q050=.;Q051=-1d;Q052=-2d;Q053=.;Q054=-2d;Q055=.;Q056=.;Q057=2d;Q058=-2s324;Q059=.;Q060=-2s324;Q061=-2d;Q062=-2d;Q063=-2d;Q064=2d;Q065=1d;Q066=-2d;Q067=2d;Q068=-2d;Q069=-2d;Q070=-2s324;Q071=.;Q072=.;Q073=.;Q074=.;Q075=.;Q076=-1d;Q077=.;Q078=.;Q079=1d;Q080=.;Q081=.;Q082=.;Q083=.;Q084=2s324;Q085=1d;Q086=1d;Q087=.;Q088=.;Q089=1d;Q090=-2s324;Q091=.;Q092=.;Q093=.;Q094=.;Q095=-2d;Q096=.;Q097=.;Q098=.;Q099=.;Q100=.')
),
exp as (
  select r.slug, split_part(e, '=', 1) as qid, split_part(e, '=', 2) as val
  from raw r, regexp_split_to_table(r.codes, ';') as e
),
parsed as (
  select e.slug, e.qid,
         (regexp_match(e.val, '^(-?[0-9])([sd])([0-9]*)$')) as m
  from exp e
)
update public.affinite_candidate_positions t
set position   = case when p.m is null then null else p.m[1]::smallint end,
    confiance  = case when p.m is null then 'inconnue'::public.affinite_confiance
                      when p.m[2] = 's' then 'sourcee'::public.affinite_confiance
                      else 'deduite'::public.affinite_confiance end,
    source_url = case when p.m is not null and p.m[2] = 's' then (select u.url from urls u where u.id = nullif(p.m[3], '')::int) end,
    note       = null
from parsed p
join public.candidates c on c.slug = p.slug
where t.candidate_id = c.id and t.question_id = p.qid;

-- 4. Résultats avec couverture
--    Seuils isolés dans « params » : couverture minimale (en % des affirmations
--    où la position du candidat est connue) et questions communes minimales.
create or replace function public.get_affinite_resultats()
returns table (
  candidate_id uuid,
  candidate_slug text,
  candidate_name text,
  party text,
  score numeric,
  nb_questions_communes integer,
  couverture numeric,
  info_insuffisante boolean
)
language sql
stable
security definer set search_path = public
as $$
  with params as (select 49.0::numeric as seuil_couverture, 5 as seuil_communes),
  cov as (
    select cp.candidate_id,
           round(100.0 * count(*) filter (where cp.position is not null and cp.confiance <> 'inconnue')
                 / nullif((select count(*) from public.affinite_questions), 0), 1) as couverture
    from public.affinite_candidate_positions cp
    group by cp.candidate_id
  ),
  pairs as (
    select
      cp.candidate_id,
      r.reponse,
      cp.position,
      q.poids,
      case cp.confiance when 'sourcee' then 1.0 when 'deduite' then 0.6 else 0.0 end as mult
    from public.affinite_responses r
    join public.affinite_questions q on q.id = r.question_id
    join public.affinite_candidate_positions cp on cp.question_id = r.question_id
    where r.user_id = auth.uid()
      and cp.position is not null
      and cp.confiance <> 'inconnue'
  ),
  agg as (
    select p.candidate_id,
           sum(p.poids * p.mult * (4 - abs(p.reponse - p.position))) as num,
           sum(p.poids) * 4 as den,
           count(*)::integer as n
    from pairs p
    group by p.candidate_id
  ),
  res as (
    select c.id, c.slug, c.full_name, c.party,
           coalesce(cov.couverture, 0) as couverture,
           coalesce(agg.n, 0) as n,
           agg.num, agg.den,
           (coalesce(cov.couverture, 0) >= pa.seuil_couverture and coalesce(agg.n, 0) >= pa.seuil_communes) as ok
    from public.candidates c
    cross join params pa
    left join cov on cov.candidate_id = c.id
    left join agg on agg.candidate_id = c.id
    -- candidats retirés ou éliminés de la primaire : hors classement
    where c.candidacy_status !~* '^(retir|élimin)'
  )
  select res.id, res.slug, res.full_name, res.party,
         case when res.ok then round(100.0 * res.num / nullif(res.den, 0), 1) end as score,
         res.n as nb_questions_communes,
         res.couverture,
         not res.ok as info_insuffisante
  from res
  order by (not res.ok), 5 desc nulls last, res.full_name;
$$;

revoke execute on function public.get_affinite_resultats() from public, anon;
grant execute on function public.get_affinite_resultats() to authenticated;

-- 5. Ancienne fonction : même signature, seulement les candidats documentés
create or replace function public.get_affinite_scores()
returns table (
  candidate_id uuid,
  candidate_slug text,
  candidate_name text,
  party text,
  score numeric,
  nb_questions_communes integer
)
language sql
stable
security definer set search_path = public
as $$
  select r.candidate_id, r.candidate_slug, r.candidate_name, r.party, r.score, r.nb_questions_communes
  from public.get_affinite_resultats() r
  where not r.info_insuffisante
  order by r.score desc nulls last;
$$;

grant execute on function public.get_affinite_scores() to authenticated;
