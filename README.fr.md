<div align="center">

# KindlePet

**Votre compagnon virtuel façon Tamagotchi pour KOReader (Noir et Blanc + Couleur automatique), lié à votre lecture quotidienne.**

[Español](README.es.md) • [English](README.md) • **Français** • [Italiano](README.it.md) • [Português](README.pt.md)

<img src="docs/screenshots/pet_screen.png" alt="Écran principal de KindlePet" width="320" />

</div>

---

## Qu'est-ce que KindlePet ?

**KindlePet** transforme votre Kindle, Kobo ou toute liseuse sous KOReader en un compagnon virtuel e-ink. Lisez un peu chaque jour pour gagner des friandises pour votre animal, gardez-le propre, jouez avec lui et regardez-le grandir d'un œuf jusqu'à l'âge adulte — sans jamais interrompre votre lecture.

### Fonctionnalités principales

- **Votre lecture rapporte de la nourriture et un défi bonus :** Choisissez votre objectif quotidien à l'éclosion de l'œuf (par défaut **30 min/jour**, verrouillé pour la vie de ce compagnon jusqu'au prochain œuf). Une fois atteint pendant votre lecture, une petite fenêtre souriante apparaît en bas à gauche et offre **1 à 3 aliments** (avec bonus tous les **3 jours de série**), tout en débloquant un **défi bonus aléatoire** (15, 20 ou 25 min) sous la barre principale.
- **Mission d'incubation de 15 minutes :** Lisez **15 minutes** pour faire éclore votre œuf ! Une fois la mission réussie, ouvrez KindlePet pour nommer votre compagnon, définir son objectif quotidien et assister à sa naissance.
- **16 animaux adorables :** Découvrez un **Chien, Chat, Poule, Grenouille, Axolotl, Écureuil, Dragon, Hibou, Serpent, Hamster, Crevette, Homard, Poney, Lapin, Lion ou Renne**, avec 3 stades d'évolution (**Bébé → Jeune → Adulte**).
- **Bons d'adoption :** Gagnez un **Bon d'adoption** garanti tous les **7 jours de série**, grâce au **Soin parfait** (vie naturelle complète sans jamais tomber malade) ou avec **2 % de chance** à chaque objectif quotidien, avec fenêtre explicative dédiée. À l'éclosion, utilisez 1 bon pour choisir librement l'espèce parmi les 16 disponibles dans un sélecteur paginé (`▲`/`▼`).
- **Évolution visuelle et Mode Vacances (48 h) :** Touchez la flèche en haut à gauche pour voir la **silhouette** du prochain stade et les barres de progression. Une pause lecture ? Touchez l'icône **île et parasol** pour figer faim, hygiène, humeur et **vieillissement naturel** pendant **2 jours (48 h)**.
- **Mode Couleur automatique + Noir et Blanc :** Net et contrasté sur liseuses monochromes, il bascule automatiquement vers une palette pastel douce sur les écrans couleur (Kobo Clara Colour, Kindle Colorsoft, etc.), avec choix manuel dans **Paramètres généraux**.
- **Interface tactile unifiée avec pourcentages exacts :** Sous votre compagnon déjà éclos s'affichent 3 cercles avec leur **pourcentage exact** : touchez le **compagnon** pour le caresser (avec messages selon l'heure), l'**icône de statut** en haut à droite du cadre (étoile, crâne ou faim) pour voir sa signification juste en dessous, la **fourchette et couteau** pour le **garde-manger paginé**, le **savon** pour nettoyer et le **visage souriant** pour jouer.
- **Garde-manger visuel paginé (8 aliments) :** Icônes PNG pour **Pomme, Onigiri, Burger, Ramen, Glace, Gâteau, Thé vert** et le rare **Bonbon doré** (restaure une série perdue) affichés en pages 2×2 ; les aliments à `x0` apparaissent grisés.
- **Album des compagnons et Historique :** Touchez le **livre** en haut pour consulter la liste paginée de vos compagnons et leurs **fiches détaillées** (avec **tampons style passeport** à droite de chaque ligne : **couronne** pour une vie pleine et heureuse, **crâne** en cas de négligence et **flèche circulaire** pour une réinitialisation manuelle), ou l'**horloge** pour l'historique paginé de vos actions.
- **Cycle de vie naturel et Adieux :** Chaque compagnon adulte achève paisiblement sa vie naturelle entre **21 et 24 jours actifs** (mis en pause pendant le **Mode Vacances**), avec une **fenêtre d'adieu**, le **tampon couronne** dans l'Album, un **bonus de 3 aliments** dans le garde-manger et la récompense **Soin parfait** (**+1 Bon d'adoption** s'il n'a jamais été malade).
- **2 Mini-jeux + Délais d'attente :** Touchez le cercle **Sourire** pour ouvrir le menu visuel : **Gobelets** (1 h), **Pierre, Feuille, Ciseaux** uniquement par icônes (1 h) et **Caresser** (30 min). La réinitialisation manuelle a également un délai de 24 h.
- **5 Langues :** Traduction complète en **Français, Español, English, Italiano et Português** (détection automatique depuis KOReader ou choix manuel dans Paramètres généraux).
- **Intégration Bookshelf, SimpleUI et ZenOS :** Compatible nativement avec [`AndyHazz/bookshelf.koplugin`](https://github.com/AndyHazz/bookshelf.koplugin), [`simpleui.koplugin`](https://github.com/doctorhetfield-cmd/simpleui.koplugin) et la barre inférieure de [`xZenLabs/zen-os`](https://github.com/xZenLabs/zen-os) (sprite et nom en direct), réglables dans **Paramètres → Widgets**.
- **Mises à jour sûres :** Votre sauvegarde (animal, bons, inventaire, série et historique) est stockée dans le dossier `settings/` de KOReader et reste intacte à chaque mise à jour.

---

## Captures d'écran

<div align="center">

| Écran principal et pourcentages exacts | Garde-manger visuel |
| :---: | :---: |
| <img src="docs/screenshots/pet_screen.png" alt="Écran principal" width="280" /> | <img src="docs/screenshots/food_pantry.png" alt="Garde-manger" width="280" /> |

| Mini-jeu des gobelets et alerte d'objectif en lecture |
| :---: |
| <img src="docs/screenshots/minigame_and_popup.png" alt="Gobelets et popup" width="580" /> |

| Mode Couleur, menu visuel et Pierre-Feuille-Ciseaux |
| :---: |
| <img src="docs/screenshots/color_and_rps.png" alt="Mode couleur et Pierre Feuille Ciseaux" width="580" /> |

| 16 animaux adoptables et widgets Bookshelf / SimpleUI |
| :---: |
| <img src="docs/screenshots/animals_and_bookshelf.png" alt="16 animaux et intégration Bookshelf, SimpleUI et ZenOS" width="580" /> |

| Nouveautés v1.5 : 4 nouvelles espèces, tampons passeport, menu Widgets (ZenOS) et badges cliquables |
| :---: |
| <img src="docs/screenshots/v15_features.png" alt="Nouveautés v1.5 : 4 nouvelles espèces, tampons passeport, menu Widgets avec ZenOS et badges cliquables" width="580" /> |

</div>

---

## Installation

### Option 1 : KOReader App Store (Recommandé)

Si vous utilisez [`appstore.koplugin`](https://github.com/omer-faruq/appstore.koplugin) sur votre appareil :

1. Ouvrez **Outils → App Store → Plugins** dans KOReader.
2. Recherchez **KindlePet** *(s'il n'apparaît pas encore, appuyez sur **⚙️ → Force full refresh**)*.
3. Touchez **Installer** et redémarrez KOReader.

Les mises à jour futures apparaîtront directement dans **App Store → Mises à jour** sans perdre votre compagnon.

### Option 2 : Installation manuelle (USB)

1. Téléchargez le dernier `kindlepet.koplugin.zip` depuis [Releases](https://github.com/Leonin04/KindlePet/releases).
2. Décompressez l'archive pour obtenir le dossier `kindlepet.koplugin`.
3. Copiez tout le dossier `kindlepet.koplugin` dans le répertoire `plugins/` de KOReader :
   - **Kindle :** `/mnt/us/koreader/plugins/kindlepet.koplugin`
   - **Kobo :** `.adds/koreader/plugins/kindlepet.koplugin`
   - **Android :** `/sdcard/koreader/plugins/kindlepet.koplugin`
   - **PocketBook :** `applications/koreader/plugins/kindlepet.koplugin`
   - **Linux / macOS Desktop :** `~/.config/koreader/plugins/kindlepet.koplugin`
4. Redémarrez KOReader.

---

## Comment ouvrir et jouer

- **Menu principal :** Menu supérieur → **Outils** → **KindlePet**.
- **Geste rapide (recommandé) :** Dans **Paramètres → Gestes et appuis**, associez **KindlePet** (*Général*) à un coin ou un glissement pour ouvrir votre compagnon à tout moment.
- **Guide intégré :** Dans KindlePet, touchez l'engrenage (⚙️) → **Instructions / Comment jouer** pour retrouver toutes les règles.

### Commandes et rythme quotidien

| Action | Comment faire | Effet |
| :--- | :--- | :--- |
| **Faire éclore l'œuf** | Lisez **15 minutes** | Valide la mission de l'œuf pour nommer, définir l'objectif quotidien et adopter 1 des 16 animaux (ou choisir avec un Bon) |
| **Caresser** | Touchez directement votre compagnon | Augmente l'humeur (attente de 30 min) |
| **Nourrir** | Touchez le cercle **Fourchette et couteau** | Ouvre le garde-manger paginé avec vos aliments gagnés en lisant |
| **Nettoyer** | Touchez le cercle **Savonnette** | Nettoie les saletés et restaure l'hygiène |
| **Jouer et caresses** | Touchez le cercle **Visage souriant** | Ouvre le menu : *Gobelets* (1 h), *Pierre, Feuille, Ciseaux* (1 h) et *Caresser* (30 min) |
| **Évolution** | Touchez la **flèche en haut à gauche** | Affiche la silhouette du stade suivant et la progression |
| **Mode Vacances** | Touchez l'**île avec parasol** en haut | Fige faim, hygiène, humeur et vieillissement pendant 48 heures |
| **Album et Journal** | Touchez le **livre** ou l'**horloge** en haut | Fiches de tous vos compagnons ou journal d'actions |

- **Rythme de lecture :** **1 à 2 soins par jour** suffisent (ou activez le **Mode Vacances 48 h** en cas de pause). Sans soins pendant **~2–3 jours**, il tombe malade ; après **~5–6 jours** sans soins, il reste mémorisé dans l'**Album** avec un **tampon crâne** (et un **tampon flèche circulaire** en cas de réinitialisation manuelle). Les compagnons bien choyés achèvent paisiblement leur vie naturelle entre **21 et 24 jours actifs** avec une **fenêtre d'adieu**, un **tampon couronne**, un **bonus de 3 aliments** et **+1 Bon d'adoption** pour **Soin parfait** (jamais malade), tout en conservant votre garde-manger et vos bons pour un nouvel œuf.

---

## Intégration avec Bookshelf (`AndyHazz/bookshelf.koplugin`)

Si vous utilisez **Bookshelf**, KindlePet inclut son propre module d'étagère :

1. **En un clic :** Ouvrez **KindlePet → ⚙️ Paramètres → Widgets → Afficher sur l'étagère Bookshelf**.
2. **Ou manuellement :** Dans l'éditeur de mise en page de Bookshelf (`+` ou appui long sur une étagère), ouvrez le groupe **KindlePet** et placez la tuile (compatible en vue **couvertures** et **dos de livres**).
3. **Personnaliser :** Appui long sur l'icône Tamagotchi → **Module settings…** pour choisir le style **Tamagotchi** ou **Compagnon seul**, et afficher ou masquer le nom.

---

## Intégration avec SimpleUI (`doctorhetfield-cmd/simpleui.koplugin`)

Si vous utilisez **SimpleUI**, KindlePet ajoute une **tuile compacte d'1/3 de largeur** sur l'écran d'accueil (sprite à gauche ; nom et icône d'état à droite) :

1. **En un clic :** Ouvrez **KindlePet → ⚙️ Paramètres → Widgets → Afficher dans SimpleUI**.
2. **Ou manuellement :** Activez **Extras → KindlePet** dans l'éditeur de modules de SimpleUI et placez-la sur la ligne souhaitée.
3. **Accès direct :** Touchez la tuile pour ouvrir KindlePet ; au retour, la tuile se met à jour automatiquement.

---

## Intégration avec ZenOS (`xZenLabs/zen-os`)

Si vous utilisez **ZenOS**, KindlePet ajoute un bouton natif dans la **barre inférieure** affichant le **sprite actuel de votre compagnon** et son **nom** (ou *Œuf*) :

1. **En un clic :** Ouvrez **KindlePet → ⚙️ Paramètres → Widgets → Afficher dans ZenOS**.
2. **Accès direct :** Touchez votre compagnon dans la barre inférieure de ZenOS pour ouvrir KindlePet (mise à jour automatique ; respecte la limite de 7 boutons de ZenOS).

---

## Contribuer

Envie d'ajouter des animaux, langues ou modules ? Consultez [CONTRIBUTING.md](CONTRIBUTING.md).

## Tests locaux et développement

<details>
<summary>Exécuter sur PC Linux sans transférer sur liseuse</summary>

- **Vrai KOReader sur bureau Linux** (télécharge l'AppImage officielle dans `.local-koreader/` au ratio Kindle 11 6") :
  ```bash
  bash tools/install_koreader_linux.sh
  ```
- **Simulateur Python/Tkinter :**
  ```bash
  python3 tools/simulator.py
  ```
- **Régénérer les sprites ou créer l'archive release :**
  ```bash
  python3 tools/generate_sprites.py
  bash tools/package_release.sh
  ```

</details>
