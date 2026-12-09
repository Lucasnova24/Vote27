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
• Connexion par e-mail, Google, Apple, ou accès invité sans compte.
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
**URL de support / marketing** : `https://[DOMAINE]` · **URL de confidentialité** : `https://[DOMAINE]/confidentialite.html`

## Notes pour les relecteurs (App Review / Play Console « Accès à l'appli »)

À coller dans « Notes pour la review » (Apple) et « Instructions d'accès » (Google) :

```
Un compte est nécessaire. Compte de démonstration (e-mail / mot de passe) :
  Identifiant : [À RENSEIGNER — compte créé dans Supabase]
  Mot de passe : [À RENSEIGNER]
Il donne accès à toutes les fonctionnalités (vote du jour, quiz, affinités, débats, agenda).

Connexion possible aussi par e-mail / mot de passe, Google ou Sign in with Apple.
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
