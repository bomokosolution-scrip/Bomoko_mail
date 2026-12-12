# Bomoko Mail

Application Flutter personnelle (non publiée) qui liste les comptes email
synchronisés sur le téléphone (via `AccountManager` d'Android), package
`com.bomoko.mail`.

## Fonctionnement
- Au lancement, l'app demande la permission `GET_ACCOUNTS`.
- Elle liste ensuite les comptes dont le nom contient `@`, et affiche au
  maximum les 5 derniers de la liste renvoyée par le système.
- ⚠️ Android ne fournit pas de date d'ajout des comptes : ce n'est donc pas
  un vrai historique chronologique des "5 derniers connectés", mais les 5
  derniers éléments de la liste système (généralement stable).
- Fonctionne uniquement sur Android. iOS ne permet pas cet accès (sandboxing
  système, aucune API publique équivalente).

## Build
Le build se fait via GitHub Actions (`.github/workflows/build.yml`), à
chaque push sur `main` ou manuellement (Actions → Build APK → Run workflow).
L'APK généré est signé en debug (suffisant pour un usage personnel, à
installer en sideload).
