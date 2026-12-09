# Dossier de publication — Mon Petit Vote 2027

| Fichier | Contenu |
|---|---|
| [`fiches-stores.md`](fiches-stores.md) | Descriptions courte/longue, mots-clés, notes pour les relecteurs (accès démo) |
| [`captures-ecran.md`](captures-ecran.md) | Checklist des captures et visuels, tailles exigées |
| [`ANDROID.md`](ANDROID.md) | Keystore, Play App Signing, build de l'AAB, checklist Play Console (compte organisation) |
| [`IOS.md`](IOS.md) | Build iOS sans Mac via Codemagic (`../codemagic.yaml`), Apple Developer, App Store Connect, review |
| [`../public/confidentialite.html`](../public/confidentialite.html), [`cgu.html`](../public/cgu.html), [`mentions-legales.html`](../public/mentions-legales.html) | Politique de confidentialité, CGU, mentions légales (HTML statique) |
| [`../public/suppression-compte.html`](../public/suppression-compte.html) | Page publique de demande de suppression de compte (HTML statique) |

Les deux pages HTML sont dans `public/` : elles sont servies telles quelles par le site web de l'app
(`https://<ton-domaine>/confidentialite.html` et `/suppression-compte.html`) et copiées dans `dist/`
au build. Ce sont ces URL qu'il faut saisir dans Play Console et App Store Connect.

## Pages légales (rédigées d'après MPV_CGU.docx et MPV_Mentions-legales_Politique-confidentialite.docx)

URL à saisir dans App Store Connect / Play Console : `/confidentialite.html` (politique de confidentialité),
`/suppression-compte.html`, plus `/cgu.html` et `/mentions-legales.html`.

⚠️ Champs encore surlignés en jaune (`<mark>`) à compléter, puis retirer le surlignage :
`grep -n "<mark>" public/*.html`
- SIREN, n° de TVA, téléphone (mentions légales) ;
- hébergeur du site (IONOS : forme sociale, adresse, téléphone) et adresse/région Supabase ;
- sous-traitants (hébergeur, service d'e-mails) et outil de mesure d'audience, ou suppression de la ligne ;
- phrase « voter ou utiliser la boussole sans compte, sans conservation nominative ».

Signalement de contenus : exécuter `supabase/reports.sql` (table `content_reports` + RPC `report_content`).
Les signalements se consultent dans le tableau de bord Supabase (Table editor → `content_reports`).

## Identifiant d'application

`com.novaparticipations.petitvote` est **confirmé** (`app.config.json`) et définitif une fois
publié sur Google Play / App Store. Pour le changer : modifier
`app.config.json` puis `npm run app:set-id`.
