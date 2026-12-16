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

- **Votre lecture rapporte de la nourriture et un défi bonus :** Définissez un objectif quotidien (par défaut **30 min/jour**). Une fois atteint pendant votre lecture, une petite fenêtre souriante apparaît en bas à gauche et offre **1 à 3 aliments** (avec bonus tous les **3 jours de série**), tout en débloquant un **défi bonus aléatoire** (15, 20 ou 25 min) sous la barre principale.
- **10 animaux adorables au hasard :** Faites éclore l'œuf pour découvrir un **Chien, Chat, Poule, Grenouille, Axolotl, Écureuil, Dragon, Hibou, Serpent ou Hamster**, avec 3 stades d'évolution (**Bébé → Jeune → Adulte**) et une icône de progression en haut à gauche.
- **Mode Couleur automatique + Noir et Blanc :** Net et contrasté sur liseuses monochromes, il bascule automatiquement vers une palette pastel douce sur les écrans couleur (Kobo Clara Colour, Kindle Colorsoft, etc.), avec choix manuel dans **Paramètres généraux**.
- **Interface tactile épurée avec pourcentages exacts :** Sous votre compagnon déjà éclos s'affichent 3 cercles avec leur **pourcentage exact** qui servent de commandes directes : touchez le **compagnon** pour le caresser, la **fourchette et couteau** pour nourrir, le **savon** pour nettoyer et le **visage souriant** pour jouer.
- **Garde-manger visuel (8 aliments) :** Icônes PNG pour **Pomme, Onigiri, Burger, Ramen, Glace, Gâteau, Thé vert** et le rare **Bonbon doré** (restaure une série de lecture perdue sans modifier la faim ni l'humeur) ; les aliments à `x0` apparaissent grisés.
- **2 Mini-jeux + Délais d'attente :** Touchez le cercle **Sourire** pour ouvrir le menu visuel : **Gobelets** (1 h), **Pierre, Feuille, Ciseaux** uniquement par icônes (1 h) et **Caresser** (30 min). La réinitialisation manuelle a également un délai de 24 h.
- **5 Langues :** Traduction complète en **Français, Español, English, Italiano et Português** (détection automatique depuis KOReader ou choix manuel dans Paramètres généraux).
- **Intégration Bookshelf et SimpleUI :** Compatible nativement avec [`AndyHazz/bookshelf.koplugin`](https://github.com/AndyHazz/bookshelf.koplugin) et [`simpleui.koplugin`](https://github.com/doctorhetfield-cmd/simpleui.koplugin).
- **Mises à jour sûres :** Votre sauvegarde (animal, inventaire, série et historique) est stockée dans le dossier `settings/` de KOReader et reste intacte à chaque mise à jour.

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

| Animaux adoptables et widget Bookshelf |
| :---: |
| <img src="docs/screenshots/animals_and_bookshelf.png" alt="Animaux et intégration Bookshelf" width="580" /> |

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
| **Faire éclore l'œuf** | Touchez **Faire éclore et nommer** (ou l'œuf) | Choisissez un nom et adoptez 1 des 10 animaux au hasard |
| **Caresser** | Touchez directement votre compagnon | Augmente l'humeur (attente de 30 min) |
| **Nourrir** | Touchez le cercle **Fourchette et couteau** | Ouvre le garde-manger avec vos aliments gagnés en lisant |
| **Nettoyer** | Touchez le cercle **Savonnette** | Nettoie les saletés et restaure l'hygiène |
| **Jouer et caresses** | Touchez le cercle **Visage souriant** | Ouvre le menu : *Gobelets* (1 h), *Pierre, Feuille, Ciseaux* (1 h) et *Caresser* (30 min) |
| **Évolution** | Touchez l'**icône flèche en haut à gauche** | Affiche les jours et minutes de lecture restants pour le stade suivant |

- **Rythme de lecture :** **1 à 2 soins par jour** suffisent pour qu'il reste heureux. Sans soins pendant **~2–3 jours**, il tombe malade ; après **~5–6 jours** sans soins, il rejoint l'**Historique** (icône horloge en haut à droite) en gardant votre garde-manger pour un nouvel œuf.

---

## Intégration avec Bookshelf (`AndyHazz/bookshelf.koplugin`)

Si vous utilisez **Bookshelf**, KindlePet inclut son propre module d'étagère :

1. **En un clic :** Ouvrez **KindlePet → ⚙️ Paramètres → Afficher sur l'étagère Bookshelf**.
2. **Ou manuellement :** Dans l'éditeur de mise en page de Bookshelf (`+` ou appui long sur une étagère), ouvrez le groupe **KindlePet** et placez la tuile (compatible en vue **couvertures** et **dos de livres**).
3. **Personnaliser :** Appui long sur l'icône Tamagotchi → **Module settings…** pour choisir le style **Tamagotchi** ou **Compagnon seul**, et afficher ou masquer le nom.

---

## Intégration avec SimpleUI (`doctorhetfield-cmd/simpleui.koplugin`)

Si vous utilisez **SimpleUI**, KindlePet ajoute une **tuile compacte d'1/3 de largeur** sur l'écran d'accueil (sprite à gauche ; nom et icône d'état à droite) :

1. **En un clic :** Ouvrez **KindlePet → ⚙️ Paramètres → Afficher dans SimpleUI**.
2. **Ou manuellement :** Activez **Extras → KindlePet** dans l'éditeur de modules de SimpleUI et placez-la sur la ligne souhaitée.
3. **Accès direct :** Touchez la tuile pour ouvrir KindlePet ; au retour, la tuile se met à jour automatiquement.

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
