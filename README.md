# Pivot

Petite app macOS qui se déclare comme navigateur par défaut. À chaque lien ouvert, elle affiche une fenêtre près du curseur pour choisir le navigateur (Firefox, Chrome…).

- Clic sur un navigateur, ou touches `1` à `9`
- Navigateur par défaut : depuis les réglages, ou clic droit sur un navigateur dans la liste (✓ dans la liste). Un clic sur un lien l'ouvre alors directement ; ⌘ + clic affiche la liste. Sans navigateur par défaut, ou s'il est désinstallé, la liste s'affiche toujours. Si Pivot n'était pas lancé, ⌘ est souvent déjà relâchée quand le lien arrive : gardez Pivot ouvert à l'ouverture de session.
- `Échap` ou clic ailleurs : annule
- Plusieurs liens ouverts à la suite : la fenêtre les propose un par un
- Pas d'icône dans le Dock
- Réglages (navigateur par défaut, ouverture à l'ouverture de session, affichage de l'icône de la barre des menus) : depuis l'icône de la barre des menus (« Réglages… », ⌘,) ou en ouvrant Pivot à la main, même quand l'icône est masquée
- Au premier lancement, Pivot demande le navigateur par défaut, rappelle l'astuce ⌘ + clic, propose l'ouverture à l'ouverture de session, puis propose de devenir le navigateur du Mac
- Seuls les vrais navigateurs sont listés (ceux qui ouvrent aussi les fichiers locaux) : les routeurs de liens comme Hammerspoon sont masqués
- Icône dans la barre des menus : réglages, ouverture à l'ouverture de session, masquage de l'icône, et « Faire de Pivot le navigateur du Mac » s'il ne l'est pas encore

## Installation

```sh
make install
```

Ça compile, installe l'app dans `~/Applications`, puis la lance. Elle propose alors de devenir le navigateur par défaut et macOS demande confirmation. Pour revenir en arrière : **Réglages Système → Bureau et Dock → Navigateur web par défaut**, puis `make uninstall`.

## Développement

- `make app` : construit `build/Pivot.app`
- `make test` : lance les tests
- `open -a build/Pivot.app https://example.com` : teste la fenêtre sans changer le navigateur par défaut. Cette copie est alors connue de macOS, qui peut lui envoyer les liens à la place de celle installée : `make clean` la désenregistre.
- `LSMinimumSystemVersion` dans `Info.plist` et `platforms` dans `Package.swift` donnent la même version minimale de macOS : les changer ensemble.

Pré-requis : macOS 13+ et les outils de ligne de commande Xcode (Swift).

## Mac App Store

L'app tourne dans le bac à sable (`Pivot.entitlements`), y compris en local avec `make app`.

1. Sur developer.apple.com : créer l'identifiant `com.tgrange.pivot`, les certificats « Apple Distribution » et « Mac Installer Distribution », puis un profil « Mac App Store Connect » enregistré ici sous `Pivot.provisionprofile` (ignoré par git).
2. Mettre `TEAM_ID`, `API_KEY` et `API_ISSUER` dans `local.mk` (ignoré par git). `make appstore` produit `build/Pivot.pkg` (binaire universel, signé).
3. `make upload` l'envoie sur App Store Connect (clé d'API dans `~/.appstoreconnect/private_keys/`). Augmenter `CFBundleVersion` dans `Info.plist` à chaque envoi.
