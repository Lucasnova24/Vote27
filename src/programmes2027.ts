// Programmes 2027 effectivement publiés (état au 8 décembre 2026). Ces fiches
// PRENNENT LE PAS sur programmes2022.ts pour les candidats listés ici (voir
// programmes.ts). Chaque résumé est tiré des sources citées dans la fiche ;
// la `note` dit précisément ce qui a été lu et ce qui ne l'a pas été.
// À compléter / remplacer au fur et à mesure (lecture du texte intégral).

import type { Programme } from './programmes2022'

export const PROGRAMMES_2027: Record<string, Programme> = {
  'Jean-Luc Mélenchon': {
    kind: '2027',
    programmeLabel: 'L’Avenir en commun, 5e édition (LFI), publié le 6 novembre 2026',
    note: 'Résumé établi à partir du dossier de presse officiel du 7 novembre 2026 et de l’analyse de LCP, pas du livre complet (1 069 mesures, dont 238 nouvelles et 118 modifiées ou précisées). Le financement n’est pas encore détaillé : LFI annonce un chiffrage début 2027.',
    themes: {
      Institutions: {
        resume: 'Passage à la 6e République par un référendum au titre de l’article 11, scrutin proportionnel, fin du 49.3 et débat obligatoire des pétitions de plus de 500 000 signatures.',
        mesures: [
          'Référendum (article 11 de la Constitution) pour engager le passage à la 6e République',
          'Élection de l’Assemblée nationale à la proportionnelle',
          'Suppression du 49.3 et des procédures de vote forcé',
          'Débat obligatoire à l’Assemblée des pétitions dépassant 500 000 signatures',
          'Référendum d’autodétermination en Nouvelle-Calédonie le 1er janvier 2028',
        ],
      },
      Économie: {
        resume: 'Rétablissement de l’ISF avec une dimension climatique, impôt sur le revenu à 14 tranches sans flat tax, plafonnement des héritages et de l’écart de salaires, achat de dette publique par la BCE.',
        mesures: [
          'Rétablir l’ISF avec une composante climatique ; maintien de la taxe Zucman',
          'Impôt sur le revenu à 14 tranches et suppression de la flat tax',
          'Plafonner les héritages à 12 millions d’euros',
          'Écart de rémunération limité de 1 à 20 dans les entreprises',
          'Révision des traités pour que la BCE achète de la dette publique sans passer par les banques privées',
          'Aides publiques conditionnées à des engagements écologiques et sociaux',
        ],
      },
      Écologie: {
        resume: 'Sortie progressive du nucléaire, –65 % de gaz à effet de serre d’ici 2033 et 100 % d’énergies renouvelables au plus tard en 2060.',
        mesures: [
          'Sortie progressive du nucléaire et maintien de la « règle verte »',
          'Réduire les émissions de gaz à effet de serre de 65 % d’ici 2033 (objectif 2030 en 2022)',
          '100 % d’énergies renouvelables au plus tard en 2060 (2050 en 2022)',
          'Régions réorganisées en écorégions fondées sur les bassins versants',
          'Interdiction des vols de nuit (23 h – 6 h) dans tous les aéroports français',
          'Filière française de bombardiers d’eau et de drones contre les feux de forêt',
          'Évaluation santé-environnement obligatoire des lois et des grands projets',
        ],
      },
      Europe: {
        resume: 'Moratoire sur les règles de libre circulation et de concurrence, « désobéissance » aux règles bloquantes de l’UE, sortie du commandement intégré de l’OTAN puis de l’organisation.',
        mesures: [
          'Moratoire sur la libre circulation des marchandises et des capitaux, la concurrence dans les services publics et les accords de libre-échange',
          'Appliquer le programme sans attendre, avec « désobéissance aux règles bloquantes »',
          'Sortie immédiate du commandement intégré de l’OTAN, puis de l’organisation par étapes',
          'Refus de la demande américaine de 5 % du PIB pour la défense ; protection du Groenland',
          'Renforcer l’ONU ; reconnaître la souveraineté palestinienne sur les territoires occupés depuis 1967',
          'Cadre diplomatique pour un cessez-le-feu et des négociations en Ukraine',
        ],
      },
      Social: {
        resume: 'SMIC à 1 700 € net immédiatement, retraite à 60 ans, hausse du point d’indice et des APL de 10 % et garantie d’autonomie au seuil de pauvreté.',
        mesures: [
          'SMIC porté immédiatement à 1 700 € net',
          'Point d’indice des fonctionnaires et APL augmentés de 10 %',
          'Garantie d’autonomie au seuil de pauvreté (1 337 €), étendue aux jeunes hors du foyer fiscal des parents',
          'Retraite à 60 ans avec 40 annuités ; fin des avantages fiscaux des retraites par capitalisation',
          'Remboursement de la psychothérapie pour les moins de 26 ans',
          'Statut de famille monoparentale avec tarifs réduits dans les transports et services publics',
        ],
      },
      Sécurité: {
        resume: 'Peu de mesures de sécurité détaillées dans les sources lues : renforcement de la sécurité civile et formation obligatoire des policiers contre les discriminations.',
        mesures: [
          'Augmenter les effectifs et les moyens de la sécurité civile',
          'Brevet obligatoire de formation à la lutte contre les discriminations pour les policiers',
          'Reconnaissance du massacre du 17 octobre 1961 comme crime d’État',
        ],
      },
    },
    autres: [
      'Numérique : autorité nationale d’autorisation de mise sur le marché des IA à haut risque, interdiction des IA simulant une relation affective',
    ],
    phares: [
      '1 069 mesures, dont 238 nouvelles : 5e édition de L’Avenir en commun',
      'SMIC à 1 700 € net immédiatement',
      'Retraite à 60 ans avec 40 annuités',
      'Passage à la 6e République par référendum',
      'Rétablissement de l’ISF avec composante climatique et impôt sur le revenu à 14 tranches',
      'Sortie progressive du nucléaire et 100 % renouvelables en 2060',
    ],
    pdfs: [
      {
        label: 'Dossier de presse du programme (7 nov. 2026)',
        url: 'https://drive.google.com/file/d/1EcOe2IN4x2VFqi1hsIzPBQ1UncXmtIPz/view',
      },
    ],
    sources: [
      { label: 'melenchon2027.fr – dossier de presse (PDF officiel)', url: 'https://melenchon2027.fr/wp-content/uploads/2026/11/DOSSIER-DE-PRESSE_0611_PROGRAMME_ST.pdf' },
      { label: 'melenchon2027.fr – L’Avenir en commun', url: 'https://melenchon2027.fr/programme/laec/' },
      { label: 'LCP – ce qui change dans le nouveau programme', url: 'https://lcp.fr/actualites/presidentielle-2027-ce-qui-change-dans-le-nouveau-programme-de-jean-luc-melenchon-444841' },
      { label: 'France 24', url: 'https://www.france24.com/fr/france/20261106-france-insoumise-jean-luc-melenchon-presente-programme-presidentielle-2027-fidele-volonte-rupture-lfi' },
    ],
  },

  'Dominique de Villepin': {
    kind: '2027',
    programmeLabel: '« Réussir à nouveau » (La France humaniste), 258 propositions, présenté le 20 novembre 2026',
    note: 'Résumé : sélection de mesures numérotées (4 parties, 25 chapitres, 258 propositions) tirées de la version web officielle et de l’analyse de LCP. Le PDF ci-dessous est une copie de cette version web (page d’accueil + 25 chapitres, générée le 8 décembre 2026), pas un document édité par la campagne.',
    themes: {
      Institutions: {
        resume: 'Référendums réguliers et référendum citoyen après débat d’un an, vote à 16 ans, vote obligatoire sans sanction avec reconnaissance du vote blanc, rétablissement de l’ENA.',
        mesures: [
          'Référendums réguliers précédés d’un an de débat (n°17) et référendum citoyen (n°74)',
          'Droit de vote à 16 ans, avec formation civique (n°75)',
          'Principe du vote obligatoire sans sanction, avec reconnaissance du vote blanc (n°76)',
          'Rétablir l’ENA (n°60)',
          'Quatre conseils réguliers en complément du Conseil des ministres (n°12)',
          'Renforcer l’autonomie fiscale des collectivités',
        ],
      },
      Économie: {
        resume: 'Trajectoire pluriannuelle fixée par loi organique pour passer sous 3 % de déficit en 2031, fin des privilèges fiscaux, 400 taxes ramenées à neuf et rétablissement de l’impôt sur la fortune.',
        mesures: [
          'Loi organique de trajectoire pluriannuelle : déficit sous 3 % du PIB en 2031 (n°1, n°2)',
          'Rétablir l’impôt sur la fortune sur un barème proche de celui de 2016 (n°10)',
          'Mettre fin à tous les privilèges fiscaux (n°47)',
          'Réduire le système fiscal de plus de 400 taxes à neuf (n°48)',
          'Supprimer les impôts de production (n°237)',
          'Créer un « Fonds France » regroupant les actifs de l’État (n°186)',
        ],
      },
      Écologie: {
        resume: 'Prix du carbone, neutralité carbone inscrite comme objectif, électricité abondante et décarbonée, pesticides divisés par deux d’ici 2030.',
        mesures: [
          'Prix du carbone en France, et mondial si possible (n°4)',
          'Neutralité carbone comme objectif (n°5)',
          'Électricité abondante, abordable, souveraine et bas carbone (n°6)',
          'Pesticides divisés par deux d’ici 2030 et restauration des haies (n°219)',
          'Rendre le « zéro artificialisation nette » réellement opposable (n°221)',
          '1,5 Md€ par an de plus pour la transformation agricole (n°222)',
          'Refuges de fraîcheur à moins de 20 minutes des habitants en cas de canicule (n°217)',
        ],
      },
      Europe: {
        resume: 'Pacte de souveraineté européenne, réforme de l’OTAN, DARPA européenne et préférence européenne dans les marchés publics.',
        mesures: [
          'Pacte de souveraineté européenne (n°87)',
          'Réformer l’OTAN (n°88)',
          'DARPA européenne (n°89)',
          'Élargir et relever progressivement le mécanisme d’ajustement carbone aux frontières (n°90)',
          '« Buy European Act » pour la commande publique (n°91)',
          'Traité universel de sécurité de l’IA soumis à l’ONU (n°93)',
        ],
      },
      Social: {
        resume: 'Retraites sans réforme imposée (débat jusqu’en avril 2028 puis référendum), plafonnement du reste à charge en santé, logement et garantie d’emploi ou de formation pour les jeunes.',
        mesures: [
          'Retraites : commission, conférence sociale, convention citoyenne et débat parlementaire jusqu’en avril 2028, puis référendum',
          'Plafonner le reste à charge annuel en santé selon les revenus (n°126)',
          'Banque publique du logement (n°110) et garantie universelle des loyers (n°111)',
          '30 000 places d’hébergement d’urgence (n°133)',
          'Revalorisation d’au moins 10 % des carrières enseignantes (n°189)',
          'Garantie d’un emploi ou d’une formation pour chaque jeune (n°148)',
          'Plan de soutien aux 11 millions d’aidants et loi-cadre contre la pauvreté',
        ],
      },
      Sécurité: {
        resume: 'Justice plus rapide, aucune peine non exécutée, spécialisation des centres de rétention et livre blanc de l’immigration débouchant sur une loi de programmation.',
        mesures: [
          'Aucune peine non exécutée (n°28) et capacité des tribunaux multipliée (n°18)',
          'Secrétariat d’État à la police judiciaire (n°26)',
          'Agence de renseignement antistupéfiants sur le modèle de la DEA (n°67)',
          '15 000 places pour primo-délinquants (n°72) et 5 000 places en EPIDE (n°71)',
          'Spécialiser la moitié des centres de rétention administrative (n°54)',
          'Enregistrement biométrique obligatoire des étrangers sans titre de séjour (n°55)',
          'Livre blanc de l’immigration puis loi de programmation pluriannuelle',
        ],
      },
    },
    autres: [],
    phares: [
      '258 propositions en 4 parties et 25 chapitres',
      'Déficit sous 3 % du PIB en 2031 par loi organique (mesure n°1)',
      'Référendum sur les retraites après débat jusqu’en avril 2028',
      'Droit de vote à 16 ans et vote obligatoire sans sanction',
      'Rétablir l’ENA et l’impôt sur la fortune',
    ],
    pdfs: [
      {
        label: 'Réussir à nouveau, version web complète (145 p.)',
        url: 'https://drive.google.com/file/d/12dUjZryhF0HITqGSZ9Su3dt8JOH09_2D/view',
      },
    ],
    sources: [
      { label: 'La France humaniste – Réussir à nouveau (version web officielle)', url: 'https://lafrancehumaniste.fr/programme/reussir-a-nouveau/' },
      { label: 'villepin.fr', url: 'https://villepin.fr/#projet' },
      { label: 'LCP – que retenir des 258 propositions', url: 'https://lcp.fr/actualites/presidentielle-2027-que-retenir-des-258-propositions-du-programme-de-dominique-de' },
    ],
  },

  'Marine Tondelier': {
    kind: '2027',
    programmeLabel: 'Projet 2027 des Écologistes, porté par Marine Tondelier',
    note: 'Aperçu partiel : le projet compte environ 292 mesures et seules 5 par thème ont pu être lues (via votons-2027.fr, qui renvoie au projet officiel). Le site des Écologistes n’était pas accessible et aucun PDF n’a été retrouvé : voir la version en ligne.',
    themes: {
      Institutions: {
        resume: 'Proportionnelle intégrale sans prime majoritaire, loi anti-concentration des médias et loi intégrale contre les violences sexistes et sexuelles.',
        mesures: [
          'Proportionnelle intégrale aux législatives, sans prime majoritaire',
          'Loi anti-concentration des médias sur le modèle norvégien',
          'Loi intégrale contre les violences sexistes et sexuelles, dotée de 3 milliards d’euros',
          'Hausse de 250 € de l’allocation aux adultes handicapés',
          'Limitation des contrôles d’identité aléatoires',
        ],
      },
      Économie: {
        resume: 'SMIC à 2 000 € brut dès 2027, rétablissement de l’impôt sur la grande fortune, encadrement des loyers et des prix d’un panier de biens essentiels.',
        mesures: [
          'Salaire minimum à 2 000 € brut par mois dès 2027',
          'Rétablir l’impôt sur la grande fortune',
          'Généraliser et pérenniser l’encadrement des loyers',
          'Encadrer les prix d’un panier de biens essentiels',
          'Prêt long terme à taux zéro pour les PME et ETI qui réduisent leurs émissions',
        ],
      },
      Écologie: {
        resume: 'Plan d’adaptation climatique doté de 7 Md€ par an d’ici 2032, moratoire sur les mégabassines et 25 % d’agriculture bio en 2032.',
        mesures: [
          '7 Md€ par an d’ici 2032 pour le Plan national d’adaptation au changement climatique',
          'Moratoire sur les projets de mégabassines',
          'Vitesse maximale à 110 km/h sur autoroute pour les véhicules thermiques',
          '21 % d’agriculture biologique en 2030, 25 % en 2032',
          'Doublement des voies cyclables continues en 3 ans (120 000 km en 2032)',
        ],
      },
      Europe: {
        resume: 'Soutien politique et militaire à l’Ukraine, arrêt des importations d’énergie et d’engrais russes, budget de l’UE porté à 2 % du PIB européen en 2035.',
        mesures: [
          'Soutien politique et militaire à l’Ukraine, fondé sur son intégrité territoriale',
          'Arrêt immédiat des importations de gaz, d’uranium et d’engrais russes et biélorusses',
          'Relancer avec le Royaume-Uni une initiative de désarmement nucléaire multilatéral',
          'Budget de l’UE à 2 % du PIB européen en 2035 puis 5 % en 2050',
        ],
      },
      Social: {
        resume: 'Fin de vie, 2 000 centres de santé d’ici 2030, interdiction des PFAS, classes de 19 élèves en 2032 et hausse de 15 % des salaires enseignants en 5 ans.',
        mesures: [
          '2 000 nouveaux centres de santé d’ici 2030',
          'Interdiction des PFAS et des perturbateurs endocriniens',
          'Droit à mourir dans la dignité, par deux lois sur la fin de vie',
          'Interdiction des produits ultra-transformés dans les cantines',
          'Classes limitées à 19 élèves en 2032 (12 en éducation prioritaire)',
          'Hausse de 15 % des salaires des enseignants en 5 ans',
          'Extension de la protection sociale aux jeunes adultes dès 18 ans',
        ],
      },
      Sécurité: {
        resume: 'Police nationale de proximité, moyens supplémentaires pour la justice (9 000 magistrats sur dix ans) et légalisation encadrée du cannabis.',
        mesures: [
          'Création d’une police nationale de proximité',
          '9 000 postes de magistrats, 10 000 de greffiers et 7 000 d’attachés de justice sur dix ans',
          'Numerus clausus pour limiter la surpopulation carcérale',
          'Légalisation et encadrement du cannabis',
        ],
      },
    },
    autres: [
      'Immigration : application du droit du sol indépendamment de la situation des parents, respect impartial du droit d’asile, fin des refoulements illégaux aux frontières',
    ],
    phares: [
      'SMIC à 2 000 € brut dès 2027',
      'Rétablir l’impôt sur la grande fortune',
      '7 Md€ par an pour l’adaptation au changement climatique',
      'Proportionnelle intégrale aux législatives',
    ],
    pdfs: [],
    sources: [
      { label: 'Les Écologistes – projet 2027 (version en ligne)', url: 'https://lesecologistes.fr/pages/6ImK65GKUnvibm33WGkjkj/projet-2027' },
      { label: 'votons-2027.fr – programme de Marine Tondelier', url: 'https://votons-2027.fr/candidats/tondelier/programme' },
    ],
  },
}
