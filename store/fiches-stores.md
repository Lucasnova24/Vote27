# Fiches des stores (FR)

Ton volontairement neutre : l'app est indépendante, non officielle, sans consigne de vote.

## Nom
**Mon Petit Vote 2027** (19 caractères ; limite 30)

## Google Play

**Description courte** (≤ 80 caractères)
```
Quiz, affinités et débats pour préparer la présidentielle 2027, en toute neutralité.
```

**Description longue** (≤ 4 000 caractères)
```
Mon Petit Vote 2027 est une application civique indépendante et non officielle pour s'informer sur l'élection présidentielle de 2027 et se situer, à son rythme.

CE QUE TU PEUX FAIRE
• Mes affinités : réponds à des questions thème par thème et compare tes positions à celles des candidats déclarés ou pressentis. Chaque position s'appuie sur une source consultable. Tes réponses restent privées.
• Quiz quotidien : teste tes connaissances sur les institutions, le mode de scrutin et l'actualité politique, avec des explications.
• Vote du jour : réponds à une question du jour et découvre les résultats agrégés de la communauté.
• Débats et agenda : consulte les événements à venir et fais ton pronostic sur les débats.
• Progression : gagne des points, monte de niveau, débloque des badges et compare-toi au classement ou à tes ligues d'amis.

NEUTRALITÉ ET TRANSPARENCE
• L'application ne donne aucune consigne de vote et ne soutient aucun candidat ni parti.
• Les votes, quiz et pronostics de l'application n'ont aucune valeur de sondage officiel.
• Les candidats affichés sont réels (déclarés ou pressentis).

TES DONNÉES
• Connexion par e-mail, Google ou Apple.
• Pas de publicité, pas de suivi publicitaire.
• Tu peux supprimer ton compte et toutes tes données à tout moment depuis Profil > Supprimer mon compte.

Mon Petit Vote 2027 n'est affilié à aucun parti, candidat ou organisme officiel.
```

## App Store

**Sous-titre** (≤ 30) : `Quiz, affinités, débats 2027`

**Texte promotionnel** (≤ 170) :
```
Prépare la présidentielle 2027 : quiz quotidien, affinités avec les candidats, débats et agenda. Indépendant, neutre, sans publicité.
```

**Description** : reprendre la description longue Google Play (≤ 4 000 caractères).

**Mots-clés** (≤ 100 caractères, séparés par des virgules, sans espaces) :
```
présidentielle,2027,élection,vote,candidats,quiz,débat,politique,civique,programmes,affinités,agenda
```

**Catégorie** : Actualités (principale) ; Éducation (secondaire) — Google Play : Actualités et magazines.
**Classification** : à renseigner via le questionnaire. Pas de contenu sensible hors thème politique ; prévoir 12+ / 17+ selon les réponses (contenu « politique » non sensible en soi).
**URL de support / marketing** : `https://monpetitvote.fr` · **URL de confidentialité** : `https://monpetitvote.fr/confidentialite.html`

## Notes pour les relecteurs (App Review / Play Console « Accès à l'appli »)

À coller dans « Notes pour la review » (Apple) et « Instructions d'accès » (Google) :

```
Un compte est nécessaire. Compte de démonstration (e-mail / mot de passe) :
  Identifiant : [À RENSEIGNER — compte créé dans Supabase]
  Mot de passe : [À RENSEIGNER]
Il donne accès à toutes les fonctionnalités (vote du jour, quiz, affinités, débats, agenda).

Connexion aussi possible par Google ou Sign in with Apple.
Suppression de compte : onglet Profil > « Supprimer mon compte » (confirmation puis suppression
définitive immédiate des données).

L'application est indépendante et non officielle ; elle ne donne aucune consigne de vote et
n'a aucune valeur de sondage officiel. Aucune publicité, aucun achat intégré.
Fonctions natives : retours haptiques, partage natif, connexion Apple native, zones sûres.
```

> Le bouton « Continuer sans compte » a été retiré de l'app : crée un compte de démonstration dans Supabase
> et saisis ses identifiants directement dans App Store Connect (ne les commite pas).

## Points de vigilance de review

- **Apple 4.8** : Google proposé ⇒ « Se connecter avec Apple » obligatoire (présent).
- **Apple 5.1.1(v) / Google** : suppression de compte dans l'app + URL web de suppression (présentes).
- **Apple 4.2** : fonctions natives ajoutées (haptique, partage, SIWA natif) pour ne pas être un simple site empaqueté.
- **Contenu politique** : rester factuel, sources visibles, mention « non officielle » (déjà dans Profil et Connexion). Vérifier les exigences éventuelles des stores sur les apps relatives aux élections avant soumission, en particulier pour un compte Apple individuel.

## Réponse type à Apple 2.1 « Information Needed » (nouvelle soumission)

Apple peut demander (Centre de résolution) : vidéo sur appareil réel, description, accès, services externes, différences
régionales, matériel tiers, achats intégrés. À coller dans la réponse **et** dans le champ « Notes » (Informations pour la
vérification de l'app). Remplacer les crochets ; ne pas commiter les identifiants de démo.

**Vidéo** (iPhone physique, dernier iOS, une seule prise, depuis l'écran d'accueil) : lancement de l'app → création de compte
e-mail → déconnexion/reconnexion + Sign in with Apple → parcours des écrans (Accueil, vote du jour, quiz, affinités,
agenda/débats, classement/ligues) → signalement d'un contenu → Profil > « Supprimer mon compte ».

```
Hello,

Thank you for your message. Here is the requested information.

1. SCREEN RECORDING
Recorded on a physical iPhone running the latest iOS, from app launch: account registration, login, Sign in with Apple, main features, content reporting, and account deletion (Profile > "Supprimer mon compte"). Link / attachment: [LIEN OU PIÈCE JOINTE]

2. PURPOSE AND TARGET AUDIENCE
"Mon Petit Vote 2027" is an independent, non-official civic app helping French citizens prepare for the 2027 French presidential election. Users answer topic-by-topic questions and compare their views with those of declared or presumed candidates (each position links to a public source), take a daily quiz on institutions and voting, answer a daily poll, follow debates and events, and earn points/badges. The app gives no voting recommendation and has no value as an official poll. Target audience: French-speaking adults interested in the election. No ads, no tracking, no in-app purchases.

3. ACCESS TO MAIN FEATURES
An account is required. Demo account:
  Email: [E-MAIL DU COMPTE DE DÉMO]
  Password: [MOT DE PASSE]
Log in with these credentials; all features are then available from the bottom tab bar (Home, daily poll, quiz, "Mes affinités", agenda/debates, Profile). Sign-in with Apple and Google is also available. Account deletion: Profile > "Supprimer mon compte" (confirmation, then immediate permanent deletion of the account and data). Users can report leagues and usernames with the "Signaler" button; reports are reviewed by us in our back office.

4. EXTERNAL SERVICES
- Supabase (authentication, PostgreSQL database, edge functions)
- Sign in with Apple and Google sign-in (authentication)
- Apple Push Notification service (optional notifications)
- Vercel (hosting of the website and legal pages)
No payment processor and no AI service.

5. REGIONAL DIFFERENCES
The app is in French and focused on the French election. Features and content are identical in all regions.

6. REGULATED INDUSTRY / THIRD-PARTY MATERIAL
The app is not part of a regulated industry. Candidate positions are factual summaries with links to public sources; no protected third-party material is used. The app states that it is independent and unofficial.

7. IN-APP PURCHASE
None. The app is free and has no in-app purchases.

Privacy policy: https://monpetitvote.fr/confidentialite.html
Terms: https://monpetitvote.fr/cgu.html

Best regards
```

Rappel 2.3.3 : les captures de la fiche doivent montrer l'app en usage (pas seulement connexion/splash).
