# Bomoko Mail

Application Flutter personnelle (non publiée), package `com.bomoko.mail`.

## Fonctionnement réel
Depuis Android 8.0 (Oreo), le système **bloque la lecture directe** des
comptes Google/Exchange par une app tierce via `AccountManager.getAccounts()`,
même avec la permission `GET_ACCOUNTS` accordée (restriction de
confidentialité imposée par Android, pas contournable sans root).

L'app utilise donc la méthode officielle encore disponible : le
**sélecteur de comptes natif** (`AccountManager.newChooseAccountIntent`),
la même boîte de dialogue système utilisée par Gmail/Drive pour choisir un
compte. En appuyant sur « Choisir un compte », vous voyez tous les comptes
du téléphone et sélectionnez celui qui vous intéresse.

L'app mémorise localement (sur l'appareil, via SharedPreferences) les 5
derniers comptes que vous avez ainsi sélectionnés, le plus récent en tête.
Ce n'est pas une lecture automatique à l'installation, mais un historique
qui se construit au fil de vos sélections manuelles — c'est la seule
approche qui fonctionne sur Android moderne sans root.

Fonctionne uniquement sur Android (pas d'équivalent possible sur iOS).

## Build
Via GitHub Actions (`.github/workflows/build.yml`), à chaque push sur
`main` ou manuellement (Actions → Build APK → Run workflow). APK signé en
debug, à installer en sideload (usage personnel).
