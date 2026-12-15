<div align="center">

# KindlePet

**A classic e-ink Tamagotchi virtual pet for KOReader (B/W & auto Color) — powered by your daily reading.**

[Español](README.es.md) • **English** • [Français](README.fr.md)

<img src="docs/screenshots/pet_screen.png" alt="KindlePet main screen" width="320" />

</div>

---

## What is KindlePet?

**KindlePet** turns your Kindle (or any KOReader device) into a cozy e-ink Tamagotchi companion. Read a little bit every day to earn snacks for your pet, keep them clean, play quick minigames, and watch them grow from an egg into an adorable adult animal — without ever interrupting your reading flow.

### Features at a glance

- **Reading rewards food automatically:** Set a daily reading goal (default: **30 min/day**). When you reach it while reading, a small smiling pet popup appears gently at the bottom-left and grants **1–3 random foods** (plus bonus treats on **3-day streaks** and extra reading sessions).
- **6 random adoptable animals:** Hatch an egg to discover a **Dog, Cat, Chicken, Frog, Axolotl, or Squirrel** — each with 3 growth stages (**Baby → Young → Adult**) and gentle e-ink animations.
- **Automatic Color & B/W modes:** Looks razor-sharp on monochrome e-ink displays and automatically switches to soft pastel color sprites on color e-readers (Kobo Clara Colour, Kindle Colorsoft, etc.), with manual override in **General settings**.
- **Clean, touch-first e-ink interface:** Big circular meters with **exact percentages** sit below your hatched pet and double as quick actions — tap the **pet** to pet them, **fork & knife** to open your food pantry, **soap** to clean up, and **smiley face** for the visual play menu.
- **Visual Food Pantry (8 items):** Monochrome or color PNG icons for **Apple, Onigiri, Burger, Ramen, Ice Cream, Cake, Green Tea**, and the rare **Golden Candy** (restores a lost reading streak without altering stats), with out-of-stock foods dimmed.
- **2 Minigames + Cooldowns:** Tap the **Smiley** circle for a sprite-based menu with **Find Your Pet** (3 cups, 1h cooldown), **Rock, Paper, Scissors** (icon buttons, 1h cooldown), and **Pet** (30-min cooldown). Actions on cooldown turn gray with remaining minutes shown.
- **3 Languages:** Full **English, Spanish, and French** localization (auto-detected from KOReader or selectable in General settings).
- **Bookshelf integration:** Works natively with [`AndyHazz/bookshelf.koplugin`](https://github.com/AndyHazz/bookshelf.koplugin) so your live Tamagotchi sits right on your bookshelf and opens on tap.
- **Safe updates:** Your pet, inventory, streak, and history live in KOReader's `settings/` folder, completely safe when updating to newer versions.

---

## Screenshots

<div align="center">

| Main Screen & Circular Meters | Visual Food Pantry |
| :---: | :---: |
| <img src="docs/screenshots/pet_screen.png" alt="Main screen" width="280" /> | <img src="docs/screenshots/food_pantry.png" alt="Food pantry" width="280" /> |

| Shell Minigame & Reading Goal Popup |
| :---: |
| <img src="docs/screenshots/minigame_and_popup.png" alt="Minigame and reading popup" width="580" /> |

| Color Mode, Play Menu & Rock-Paper-Scissors |
| :---: |
| <img src="docs/screenshots/color_and_rps.png" alt="Color mode, mood menu and RPS minigame" width="580" /> |

| 6 Cute Animals & Bookshelf Widget |
| :---: |
| <img src="docs/screenshots/animals_and_bookshelf.png" alt="Animals and Bookshelf integration" width="580" /> |

</div>

---

## Installation

### Option 1: KOReader App Store (Recommended)

If you use the [`appstore.koplugin`](https://github.com/omer-faruq/appstore.koplugin) plugin on your device:

1. Open **Tools → App Store → Plugins** in KOReader.
2. Search for **KindlePet** *(if you don't see it yet, tap **⚙️ → Force full refresh**)*.
3. Tap **Install** and restart KOReader.

Future updates will show up right inside **App Store → Updates** without losing your pet.

### Option 2: Manual Installation

1. Download the latest `kindlepet.koplugin.zip` from [Releases](https://github.com/Leonin04/KindlePet/releases).
2. Extract it so you have the `kindlepet.koplugin` folder.
3. Copy the entire `kindlepet.koplugin` folder into your KOReader `plugins/` directory:
   - **Kindle:** `/mnt/us/koreader/plugins/kindlepet.koplugin`
   - **Kobo:** `.adds/koreader/plugins/kindlepet.koplugin`
   - **Android:** `/sdcard/koreader/plugins/kindlepet.koplugin`
   - **PocketBook:** `applications/koreader/plugins/kindlepet.koplugin`
   - **Linux / macOS Desktop:** `~/.config/koreader/plugins/kindlepet.koplugin`
4. Restart KOReader.

---

## How to Open & Play

- **Menu:** Top menu → **Tools** (wrench icon) → **KindlePet**.
- **Gesture (recommended):** Go to **Settings → Taps and gestures → Gesture manager** and assign **KindlePet** (*General*) to any corner tap or swipe to check on your pet anytime.
- **In-app guide:** Inside KindlePet, tap the gear icon (⚙️) → **Instructions / How to play** for a full quick reference.

### Controls & Care Pace

| Action | How | Effect |
| :--- | :--- | :--- |
| **Hatch egg** | Tap **Hatch & Name** (or tap the egg) | Names your companion and hatches 1 of 6 random animals |
| **Pet** | Tap your pet directly | Boosts mood (30-min cooldown) |
| **Feed** | Tap the **Fork & Knife** circle | Opens the pantry; feeds your pet snacks earned by reading |
| **Clean** | Tap the **Soap** circle | Cleans floor messes and restores hygiene |
| **Play & Care** | Tap the **Smiley** circle | Opens sprite menu for *Shell Game* (1h), *Rock, Paper, Scissors* (1h), and *Pet* (30 min) |

- **Daily reader pace:** 1–2 quick check-ins a day keep your companion happy and growing. Neglecting them for **~2–3 days** makes them sick/sad; after **~5–6 days** with zero care, they pass on and are remembered in **History** (top-right clock icon), keeping your pantry for a fresh egg.

---

## Bookshelf Integration (`AndyHazz/bookshelf.koplugin`)

If you also use **Bookshelf**, KindlePet includes a native shelf widget:

1. **One-tap setup:** Open **KindlePet → ⚙️ Settings → Show on Bookshelf shelf**.
2. **Or add manually:** In Bookshelf's layout editor (`+` or long-press on a shelf), open the **KindlePet** group and add the card to any shelf (works in both **Covers** and **Spines** views!).
3. **Customize:** Long-press the Tamagotchi on your shelf → **Module settings…** to switch between **Tamagotchi** shell or **Pet only**, or toggle the name label.

---

## Local Testing & Development

<details>
<summary>Run locally on Linux PC without transferring to a Kindle</summary>

- **Real KOReader on Linux desktop** (downloads official KOReader `x86_64` AppImage into `.local-koreader/` and launches at Kindle 11 6" aspect ratio):
  ```bash
  bash tools/install_koreader_linux.sh
  ```
- **Quick Python/Tkinter simulator** (with time-skip and reading test buttons):
  ```bash
  python3 tools/simulator.py
  ```
- **Rebuild sprites / release archive:**
  ```bash
  python3 tools/generate_sprites.py
  bash tools/package_release.sh
  ```

</details>
