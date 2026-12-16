# Contributing to KindlePet

Thank you for wanting to help improve **KindlePet**! This guide documents the plugin architecture, how to extend pets/foods/languages, and how to test changes locally before packaging a release.

---

## Project Architecture

```text
kindlepet.koplugin/
├── _meta.lua                        # Plugin metadata (id, fullname, version)
├── main.lua                         # KOReader plugin entry point, Dispatcher, reading poll, SimpleUI hook
├── bookshelf_modules/
│   └── kindlepet.lua                # Bookshelf card integration
├── assets/
│   ├── sprites/                     # Monochrome B/W PNG assets (generated)
│   └── sprites_color/               # Color PNG assets (generated)
└── kindlepet/
    ├── catalog.lua                  # Constants, species list, foods table, cooldowns, evolution rules
    ├── engine.lua                   # Pure game state logic (decay, rewards, evolution, reset cooldown)
    ├── storage.lua                  # Persistent JSON save under KOReader DataStorage settings/
    ├── reading_tracker.lua          # KOReader statistics.sqlite3 + session fallback timer
    ├── i18n.lua                     # Locale loader & resolution (auto + explicit locale cycling)
    ├── locales/
    │   ├── es.lua                   # Spanish
    │   ├── en.lua                   # English
    │   ├── fr.lua                   # French
    │   ├── it.lua                   # Italian
    │   └── pt.lua                   # Portuguese
    ├── ui_helpers.lua               # Shared UI geometry, sprite/text helpers, tap bounds check
    ├── pet_screen.lua               # Main fullscreen UI & e-ink animation loop
    ├── settings_dialogs.lua         # Settings submenus, rename/hatch input, instructions, memorial
    ├── feed_dialog.lua              # Visual 2-column food pantry dialog
    ├── mood_menu_dialog.lua         # Play & affection visual menu with cooldown display
    ├── minigame_dialog.lua          # 3-cup shell minigame
    ├── rps_dialog.lua               # Rock-Paper-Scissors minigame
    ├── goal_popup.lua               # Non-intrusive bottom-left reading goal achievement popup
    └── simpleui_module.lua          # Desktop module adapter for simpleui.koplugin

tools/
├── generate_sprites.py              # Deterministic B/W + Color PNG generator (PIL/Pillow)
├── simulator.py                     # Desktop Python/Tkinter simulator & self-test
├── install_koreader_linux.sh        # Launches local KOReader AppImage linked to repo plugin
└── package_release.sh               # Builds & verifies dist/kindlepet.koplugin.zip
```

---

## How to Extend KindlePet

### 1. Adding a Language
1. Copy `kindlepet.koplugin/kindlepet/locales/en.lua` to `kindlepet/locales/<code>.lua` and translate every key.
2. Add `lang_name_<code>` to **all** locale files so users can identify the language name in any UI language.
3. Add `"<code>"` to `I18n.SUPPORTED_LOCALES` and `<code> = "lang_name_<code>"` to `I18n.LOCALE_NAMES` in `kindlepet/i18n.lua`.
4. Whitelist `"<code>"` inside `Engine.normalizeState` in `kindlepet/engine.lua`.
5. Optionally add `README.<code>.md` and link it from all existing README headers.

### 2. Adding an Animal Species
1. Design `baby`, `young`, and `adult` 24×24 pixel-art base grids (`.`, `#`, `g`) + 7 animation patches (`happy`, `happy_blink`, `happy_talk`, `eat`, `eat2`, `sad`, `sad_blink`) inside `ANIMAL_SPECS` in `tools/generate_sprites.py`.
   - Keep outer `#` contours 4-connected and closed so Color Mode flood-fill (`_exterior_dot_mask`) fills the pet body cleanly without leaking to the white background.
2. Add a `(body_rgb, accent_rgb)` tuple to `SPECIES_COLOR_PALETTES` in `tools/generate_sprites.py`.
3. Run `python3 tools/generate_sprites.py` to regenerate both `assets/sprites/` and `assets/sprites_color/`.
4. Register the species key in:
   - `Catalog.SPECIES_ORDER` and `Catalog.VALID_SPECIES` in `kindlepet/catalog.lua`
   - `species_<key>` in every file under `kindlepet/locales/`
   - `SPECIES_ORDER` and `SPECIES_LABELS` in `tools/simulator.py`

### 3. Adding a Food Item
1. Add pixel-art icon rendering in `tools/generate_sprites.py` under `FOOD_IDS` and `render_food_png()` (note: also update `feed_dialog.lua` grid sizing if the food count exceeds 2×4 cards).
2. Add the food definition to `Catalog.FOOD_ORDER` and `Catalog.FOODS` in `kindlepet/catalog.lua`.
3. Add `food_<id>` to every locale file in `kindlepet/locales/` and optionally to `tools/simulator.py`.

---

## Testing & Packaging Checklist

Run all checks below before submitting a PR or cutting a release:

```bash
# 1. Regenerate PNG assets (only needed when modifying sprites)
python3 tools/generate_sprites.py

# 2. Syntax-check every Lua file with LuaJIT
for f in $(find kindlepet.koplugin -name '*.lua'); do
    luajit -e "assert(loadfile('$f'))" || exit 1
done

# 3. Run the Python simulator self-test
python3 tools/simulator.py --self-test

# 4. Run real KOReader locally on Linux (optional desktop visual QA)
bash tools/install_koreader_linux.sh

# 5. Build and verify the release archive
bash tools/package_release.sh
```
