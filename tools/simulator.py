#!/usr/bin/env python3
"""Local interactive desktop simulator for KindlePet (runs without a Kindle)."""

import argparse
import datetime as dt
import json
import math
import random
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

from PIL import Image

REPO_ROOT = Path(__file__).resolve().parent.parent
SPRITES_DIR = REPO_ROOT / "kindlepet.koplugin" / "assets" / "sprites"
SIM_SAVE_PATH = Path("/tmp/kindlepet_sim_state.json")

SPECIES_ORDER = ["dog", "cat", "chicken", "frog", "axolotl", "squirrel", "dragon", "owl", "snake", "hamster", "shrimp", "lobster", "pony", "rabbit", "lion", "reindeer"]
STAGE_ORDER = ["egg", "baby", "young", "adult"]
FOOD_ORDER = ["apple", "onigiri", "burger", "ramen", "icecream", "cake", "tea"]

FOODS: Dict[str, Dict[str, Any]] = {
    "apple": {"id": "apple", "es": "Manzana", "en": "Apple", "hunger": 22, "happiness": 5, "hygiene": 0, "weight": 35},
    "onigiri": {"id": "onigiri", "es": "Onigiri", "en": "Onigiri", "hunger": 30, "happiness": 5, "hygiene": 0, "weight": 30},
    "burger": {"id": "burger", "es": "Hamburguesa", "en": "Burger", "hunger": 40, "happiness": 15, "hygiene": 0, "weight": 18},
    "ramen": {"id": "ramen", "es": "Ramen", "en": "Ramen", "hunger": 45, "happiness": 12, "hygiene": 0, "weight": 20},
    "icecream": {"id": "icecream", "es": "Helado", "en": "Ice Cream", "hunger": 18, "happiness": 32, "hygiene": 0, "weight": 12},
    "cake": {"id": "cake", "es": "Pastel", "en": "Cake", "hunger": 25, "happiness": 30, "hygiene": 0, "weight": 10},
    "tea": {"id": "tea", "es": "Té verde", "en": "Green Tea", "hunger": 35, "happiness": 25, "hygiene": 10, "weight": 5},
}

SPECIES_LABELS = {
    "dog": {"es": "Perro", "en": "Dog"},
    "cat": {"es": "Gato", "en": "Cat"},
    "chicken": {"es": "Gallina", "en": "Chicken"},
    "frog": {"es": "Rana", "en": "Frog"},
    "axolotl": {"es": "Ajolote", "en": "Axolotl"},
    "squirrel": {"es": "Ardilla", "en": "Squirrel"},
    "dragon": {"es": "Dragón", "en": "Dragon"},
    "owl": {"es": "Búho", "en": "Owl"},
    "snake": {"es": "Serpiente", "en": "Snake"},
    "hamster": {"es": "Hámster", "en": "Hamster"},
    "shrimp": {"es": "Gamba", "en": "Shrimp"},
    "lobster": {"es": "Langosta", "en": "Lobster"},
    "pony": {"es": "Pony", "en": "Pony"},
    "rabbit": {"es": "Conejo", "en": "Rabbit"},
    "lion": {"es": "León", "en": "Lion"},
    "reindeer": {"es": "Reno", "en": "Reindeer"},
}

STAGE_LABELS = {
    "egg": {"es": "Huevo", "en": "Egg"},
    "baby": {"es": "Bebé", "en": "Baby"},
    "young": {"es": "Joven", "en": "Young"},
    "adult": {"es": "Adulto", "en": "Adult"},
    "dead": {"es": "Fallecido", "en": "Departed"},
}

IDLE_SEQUENCES = {
    "egg": [("egg", 2000), ("egg_wiggle", 450)],
    "happy": [("happy", 2200), ("happy_blink", 400), ("happy", 1800), ("happy_talk", 650)],
    "sad": [("sad", 2400), ("sad_blink", 500)],
}

ACTION_SEQUENCES = {
    "eat": [("eat", 500), ("eat2", 500), ("eat", 500), ("eat2", 550), ("happy_talk", 600)],
    "joy": [("happy_blink", 400), ("happy_talk", 550), ("happy_blink", 400), ("happy_talk", 550)],
}


def clamp(val: float, lo: float, hi: float) -> float:
    return max(lo, min(hi, val))


def new_default_state(now: Optional[float] = None) -> Dict[str, Any]:
    now = now or time.time()
    return {
        "settings": {
            "daily_goal_minutes": 30,
            "language": "es",
            "animations_enabled": True,
        },
        "pet": {
            "name": "Mochi",
            "stage": "egg",
            "species": None,
            "alive": True,
            "born_at": now,
            "hatched_at": None,
            "died_at": None,
            "last_update_at": now,
            "hunger": 85.0,
            "hygiene": 90.0,
            "happiness": 85.0,
            "poops": 0,
            "poop_accum_hours": 0.0,
            "neglect_hours": 0.0,
            "is_sick": False,
            "ever_sick": False,
            "last_pet_at": 0.0,
            "games_played_date": "",
            "games_rewarded_today": 0,
            "reading_minutes_with_pet": 0,
        },
        "inventory": {"apple": 2, "onigiri": 1, "burger": 0, "ramen": 0, "icecream": 0, "cake": 0, "tea": 0},
        "reading": {
            "today_seconds": 0,
            "today_date": dt.date.today().isoformat(),
            "goal_claimed_date": "",
            "last_goal_date": "",
            "streak_days": 0,
            "extra_claimed_date": "",
            "extra_milestones_claimed": 0,
            "last_credited_date": "",
            "last_credited_minutes": 0,
        },
        "memorial": [],
    }


def get_base_mood(pet: Dict[str, Any]) -> str:
    if pet["is_sick"] or pet["hunger"] < 25 or pet["hygiene"] < 25 or pet["happiness"] < 25:
        return "sad"
    return "happy"


def get_sprite_filename(pet: Dict[str, Any], frame_override: Optional[str] = None) -> str:
    if not pet["alive"]:
        return "dead.png"
    if pet["stage"] == "egg":
        return "egg_wiggle.png" if frame_override == "egg_wiggle" else "egg.png"
    valid_frames = {"happy", "happy_blink", "happy_talk", "sad", "sad_blink", "eat", "eat2"}
    frame = frame_override if frame_override in valid_frames else get_base_mood(pet)
    species = pet.get("species") or "cat"
    stage = pet.get("stage") or "baby"
    return f"{species}_{stage}_{frame}.png"


def get_status_badge(pet: Dict[str, Any]) -> Optional[str]:
    if not pet["alive"] or pet["stage"] == "egg":
        return None
    if pet["is_sick"]:
        return "badge_sick.png"
    if pet["hunger"] < 25:
        return "badge_hungry.png"
    if pet["happiness"] >= 85 and pet["hunger"] >= 75 and pet["hygiene"] >= 75:
        return "badge_sparkle.png"
    return None


def get_pet_age_days(pet: Dict[str, Any], now: float) -> int:
    ref = pet.get("hatched_at") or pet.get("born_at") or now
    end_ts = now if pet["alive"] else (pet.get("died_at") or now)
    return max(0, int((end_ts - ref) // 86400))


def recover_neglect(pet: Dict[str, Any]) -> None:
    if pet["hunger"] >= 60 and pet["hygiene"] >= 60 and pet["happiness"] >= 60:
        pet["neglect_hours"] = 0.0
        pet["is_sick"] = False
    elif pet["hunger"] >= 30 and pet["hygiene"] >= 30 and pet["happiness"] >= 30:
        pet["neglect_hours"] = max(0.0, pet["neglect_hours"] - 16.0)
        pet["is_sick"] = pet["neglect_hours"] >= 15.0


def tick_state(state: Dict[str, Any], now: float) -> Dict[str, Any]:
    pet = state["pet"]
    events = {"died": False, "evolved_to": None}
    if not pet["alive"] or pet["stage"] == "egg":
        pet["last_update_at"] = now
        return events

    remaining_hours = max(0.0, (now - pet["last_update_at"]) / 3600.0)
    remaining_hours = min(remaining_hours, 2160.0)
    sim_ts = pet["last_update_at"]

    while remaining_hours > 0:
        dt_h = min(1.0, remaining_hours)
        remaining_hours -= dt_h
        sim_ts += dt_h * 3600.0

        pet["hunger"] = clamp(pet["hunger"] - 2.5 * dt_h, 0.0, 100.0)
        pet["hygiene"] = clamp(pet["hygiene"] - (2.0 + pet["poops"] * 0.5) * dt_h, 0.0, 100.0)
        mood_pen = (0.5 if pet["hunger"] < 20 else 0.0) + (0.5 if pet["hygiene"] < 20 else 0.0)
        pet["happiness"] = clamp(pet["happiness"] - (2.0 + mood_pen) * dt_h, 0.0, 100.0)

        if pet["poops"] < 4:
            pet["poop_accum_hours"] += dt_h
            while pet["poop_accum_hours"] >= 11.0 and pet["poops"] < 4:
                pet["poops"] += 1
                pet["poop_accum_hours"] -= 11.0
        else:
            pet["poop_accum_hours"] = 0.0

        if pet["hunger"] <= 0 or (pet["hygiene"] <= 0 and pet["happiness"] <= 0):
            pet["neglect_hours"] += 1.0 * dt_h
        elif pet["hygiene"] <= 0 or pet["happiness"] <= 0:
            pet["neglect_hours"] += 0.4 * dt_h
        elif pet["hunger"] >= 40 and pet["hygiene"] >= 40 and pet["happiness"] >= 40:
            pet["neglect_hours"] = max(0.0, pet["neglect_hours"] - 1.5 * dt_h)

        if pet["neglect_hours"] >= 15.0:
            pet["is_sick"] = True
            pet["ever_sick"] = True
        else:
            pet["is_sick"] = False

        if pet["neglect_hours"] >= 90.0:
            pet["alive"] = False
            pet["is_sick"] = False
            pet["died_at"] = int(sim_ts)
            pet["last_update_at"] = now
            state["memorial"].insert(0, {
                "name": pet["name"],
                "stage": pet["stage"],
                "species": pet["species"],
                "age_days": get_pet_age_days(pet, now),
                "reading_minutes": pet["reading_minutes_with_pet"],
                "died_at": pet["died_at"],
            })
            state["memorial"] = state["memorial"][:30]
            events["died"] = True
            return events

    pet["last_update_at"] = now
    if not pet["is_sick"]:
        age_days = (now - (pet.get("hatched_at") or pet["born_at"])) / 86400.0
        if pet["stage"] == "baby" and ((age_days >= 2 and pet["reading_minutes_with_pet"] >= 30) or age_days >= 4):
            pet["stage"] = "young"
            events["evolved_to"] = "young"
        elif pet["stage"] == "young" and ((age_days >= 7 and pet["reading_minutes_with_pet"] >= 180) or age_days >= 10):
            pet["stage"] = "adult"
            events["evolved_to"] = "adult"
    return events


def roll_random_food() -> str:
    total_w = sum(FOODS[fid]["weight"] for fid in FOOD_ORDER)
    r = random.randint(1, total_w)
    acc = 0
    for fid in FOOD_ORDER:
        acc += FOODS[fid]["weight"]
        if r <= acc:
            return fid
    return "apple"


def sync_reading(state: Dict[str, Any], today_date: str, yesterday_date: str) -> Dict[str, Any]:
    reading = state["reading"]
    if reading["today_date"] != today_date:
        reading["today_date"] = today_date
        reading["today_seconds"] = 0
    today_min = reading["today_seconds"] // 60
    goal = state["settings"]["daily_goal_minutes"]

    if reading["last_credited_date"] != today_date:
        reading["last_credited_date"] = today_date
        reading["last_credited_minutes"] = 0
    if today_min > reading["last_credited_minutes"]:
        delta = today_min - reading["last_credited_minutes"]
        reading["last_credited_minutes"] = today_min
        if state["pet"]["alive"] and state["pet"]["stage"] != "egg":
            state["pet"]["reading_minutes_with_pet"] += delta

    info: Dict[str, Any] = {"foods_granted": [], "streak_bonus": None, "extra_foods": []}
    if today_min >= goal and reading["goal_claimed_date"] != today_date:
        reading["streak_days"] = reading["streak_days"] + 1 if reading["last_goal_date"] == yesterday_date else 1
        reading["goal_claimed_date"] = today_date
        reading["last_goal_date"] = today_date
        for _ in range(random.randint(1, 3)):
            fid = roll_random_food()
            state["inventory"][fid] += 1
            info["foods_granted"].append(fid)
        if reading["streak_days"] % 3 == 0:
            bonus = random.choice(["tea", "cake"])
            state["inventory"][bonus] += 1
            info["streak_bonus"] = bonus

    if reading["extra_claimed_date"] != today_date:
        reading["extra_claimed_date"] = today_date
        reading["extra_milestones_claimed"] = 0
    if reading["goal_claimed_date"] == today_date and goal > 0:
        extra_earned = min(3, max(0, (today_min // goal) - 1))
        while reading["extra_milestones_claimed"] < extra_earned:
            reading["extra_milestones_claimed"] += 1
            fid = roll_random_food()
            state["inventory"][fid] += 1
            info["extra_foods"].append(fid)

    return info


def hatch_egg(state: Dict[str, Any], name: str, now: float) -> str:
    pet = state["pet"]
    clean_name = name.strip()[:24] or "Mochi"
    pet["name"] = clean_name
    pet["stage"] = "baby"
    pet["species"] = random.choice(SPECIES_ORDER)
    pet["alive"] = True
    pet["hatched_at"] = now
    pet["last_update_at"] = now
    pet["hunger"] = 85.0
    pet["hygiene"] = 90.0
    pet["happiness"] = 85.0
    pet["poops"] = 0
    pet["poop_accum_hours"] = 0.0
    pet["neglect_hours"] = 0.0
    pet["is_sick"] = False
    pet["ever_sick"] = False
    return pet["species"]


def run_self_test() -> None:
    now = 1_700_000_000.0
    # 1. Verify all 120 PNG sprites exist and open via PIL
    expected = {
        "egg.png", "egg_wiggle.png", "dead.png", "poop.png",
        "badge_heart.png", "badge_sick.png", "badge_hungry.png", "badge_sparkle.png",
        "arrow_left.png", "arrow_right.png",
        "food_apple.png", "food_onigiri.png", "food_burger.png", "food_ramen.png", "food_icecream.png", "food_cake.png", "food_tea.png", "food_golden_candy.png",
        "food_apple_dim.png", "food_onigiri_dim.png", "food_burger_dim.png", "food_ramen_dim.png", "food_icecream_dim.png", "food_cake_dim.png", "food_tea_dim.png", "food_golden_candy_dim.png",
        "rps_rock.png", "rps_paper.png", "rps_scissors.png", "rps_unknown.png",
    }
    for sp in SPECIES_ORDER:
        for st in ("baby", "young", "adult"):
            for fr in ("happy", "happy_blink", "happy_talk", "eat", "eat2", "sad", "sad_blink"):
                expected.add(f"{sp}_{st}_{fr}.png")
    for kind in ("hunger", "hygiene", "happiness"):
        for level in range(11):
            expected.add(f"stat_{kind}_{level}.png")
    for fname in sorted(expected):
        p = SPRITES_DIR / fname
        assert p.exists(), f"Missing sprite {p}"
        with Image.open(p) as im:
            assert im.size[0] in (64, 128, 192, 240)

    # 2. Smoke test game engine lifecycle
    st_obj = new_default_state(now)
    sp = hatch_egg(st_obj, "Mochi", now)
    assert sp in SPECIES_ORDER
    assert get_sprite_filename(st_obj["pet"]) == f"{sp}_baby_happy.png"

    today_iso = dt.date.today().isoformat()
    yday_iso = (dt.date.today() - dt.timedelta(days=1)).isoformat()
    st_obj["reading"]["today_date"] = today_iso
    st_obj["reading"]["today_seconds"] = 30 * 60
    r_info = sync_reading(st_obj, today_iso, yday_iso)
    assert 1 <= len(r_info["foods_granted"]) <= 3

    tick_state(st_obj, now + 54 * 3600)
    assert st_obj["pet"]["is_sick"] is True and st_obj["pet"]["alive"] is True
    tick_state(st_obj, now + 130 * 3600)
    assert st_obj["pet"]["alive"] is False and len(st_obj["memorial"]) == 1
    print(f"SIMULATOR SELF-TEST PASSED: {len(expected)} sprites loaded, lifecycle verified.")


def launch_gui() -> None:
    import tkinter as tk
    from tkinter import messagebox, simpledialog
    from PIL import ImageTk

    class KindlePetSimulatorApp:
        def __init__(self, root: tk.Tk) -> None:
            self.root = root
            self.root.title("KindlePet — Simulador E-Ink Local")
            self.root.configure(bg="#EAEAEA")
            self.root.resizable(False, False)

            self.sim_now = time.time()
            self.state = self.load_state()
            self.photo_cache: Dict[Tuple[str, int], Any] = {}
            self.anim_after_id: Optional[str] = None
            self.anim_paused = False
            self.anim_index = 0
            self.action_queue: List[Tuple[str, int]] = []
            self.current_frame: Optional[str] = None
            self.caption_override: Optional[str] = None

            self.build_ui()
            self.refresh_ui()
            self.resume_animation()

        def load_state(self) -> Dict[str, Any]:
            if SIM_SAVE_PATH.exists():
                try:
                    data = json.loads(SIM_SAVE_PATH.read_text(encoding="utf-8"))
                    if isinstance(data, dict) and "pet" in data and "settings" in data:
                        self.sim_now = max(time.time(), float(data["pet"].get("last_update_at", time.time())))
                        return data
                except Exception:
                    pass
            return new_default_state(self.sim_now)

        def save_state(self) -> None:
            SIM_SAVE_PATH.write_text(json.dumps(self.state, indent=2), encoding="utf-8")

        def get_tk_image(self, filename: str, size: int) -> Any:
            key = (filename, size)
            if key not in self.photo_cache:
                img = Image.open(SPRITES_DIR / filename).resize((size, size), Image.NEAREST)
                self.photo_cache[key] = ImageTk.PhotoImage(img)
            return self.photo_cache[key]

        def lang(self) -> str:
            return self.state["settings"].get("language", "es")

        def build_ui(self) -> None:
            # Kindle portrait frame
            self.device_frame = tk.Frame(self.root, bg="#FFFFFF", bd=2, relief="solid", padx=18, pady=12)
            self.device_frame.pack(padx=14, pady=(12, 6))

            # Header
            hdr = tk.Frame(self.device_frame, bg="#FFFFFF", width=410)
            hdr.pack(fill="x")
            hdr_left = tk.Frame(hdr, bg="#FFFFFF")
            hdr_left.pack(side="left", anchor="w")
            self.lbl_name = tk.Label(hdr_left, text="Mochi", font=("DejaVu Sans", 16, "bold"), bg="#FFFFFF", fg="#000000")
            self.lbl_name.pack(anchor="w")
            self.lbl_sub = tk.Label(hdr_left, text="", font=("DejaVu Sans", 10), bg="#FFFFFF", fg="#333333")
            self.lbl_sub.pack(anchor="w")

            hdr_btns = tk.Frame(hdr, bg="#FFFFFF")
            hdr_btns.pack(side="right", anchor="e")
            self.btn_hist = tk.Button(hdr_btns, text="Historial", command=self.show_memorial, bg="#FFFFFF", fg="#000000", relief="solid", bd=1, padx=6)
            self.btn_hist.pack(side="left", padx=2)
            self.btn_settings = tk.Button(hdr_btns, text="Ajustes", command=self.show_settings, bg="#FFFFFF", fg="#000000", relief="solid", bd=1, padx=6)
            self.btn_settings.pack(side="left", padx=2)

            tk.Frame(self.device_frame, bg="#000000", height=2).pack(fill="x", pady=8)

            # Reading card
            read_card = tk.Frame(self.device_frame, bg="#FFFFFF", bd=1, relief="solid", padx=10, pady=8)
            read_card.pack(fill="x", pady=(0, 10))
            self.lbl_reading = tk.Label(read_card, text="", font=("DejaVu Sans", 10, "bold"), bg="#FFFFFF", fg="#000000", anchor="w")
            self.lbl_reading.pack(fill="x")
            self.read_canvas = tk.Canvas(read_card, width=386, height=10, bg="#FFFFFF", highlightthickness=1, highlightbackground="#000000")
            self.read_canvas.pack(fill="x", pady=(4, 0))

            # Pet stage viewport
            stage_box = tk.Frame(self.device_frame, bg="#FFFFFF", bd=2, relief="solid", padx=10, pady=8, width=410)
            stage_box.pack(fill="x", pady=(0, 10))
            badge_row = tk.Frame(stage_box, bg="#FFFFFF", height=32)
            badge_row.pack(fill="x")
            self.lbl_badge = tk.Label(badge_row, bg="#FFFFFF")
            self.lbl_badge.pack(side="right")

            self.lbl_sprite = tk.Label(stage_box, bg="#FFFFFF", width=200, height=200)
            self.lbl_sprite.pack(pady=4)

            self.poop_frame = tk.Frame(stage_box, bg="#FFFFFF", height=32)
            self.poop_frame.pack(pady=2)

            self.lbl_caption = tk.Label(stage_box, text="", font=("DejaVu Sans", 10), bg="#FFFFFF", fg="#000000", wraplength=380, justify="center")
            self.lbl_caption.pack(pady=(4, 2))

            # Stat circles (centered under pet)
            stats_box = tk.Frame(self.device_frame, bg="#FFFFFF")
            stats_box.pack(fill="x", pady=(4, 12))
            stats_inner = tk.Frame(stats_box, bg="#FFFFFF")
            stats_inner.pack(anchor="center")
            self.stat_icon_labels: Dict[str, tk.Label] = {}
            for key in ("hunger", "hygiene", "happiness"):
                lbl_icon = tk.Label(stats_inner, bg="#FFFFFF")
                lbl_icon.pack(side="left", padx=16)
                self.stat_icon_labels[key] = lbl_icon

            # Action buttons
            self.actions_frame = tk.Frame(self.device_frame, bg="#FFFFFF")
            self.actions_frame.pack(fill="x", pady=(2, 4))

            # Dev testing bar outside Kindle screen
            dev_bar = tk.LabelFrame(self.root, text="Simulador / Pruebas rápidas (fuera del Kindle)", bg="#EAEAEA", fg="#222222", padx=8, pady=6)
            dev_bar.pack(fill="x", padx=14, pady=(0, 12))

            r1 = tk.Frame(dev_bar, bg="#EAEAEA")
            r1.pack(fill="x", pady=2)
            tk.Button(r1, text="+15m lectura", command=lambda: self.dev_add_reading(15)).pack(side="left", padx=2)
            tk.Button(r1, text="+6h", command=lambda: self.dev_advance_hours(6)).pack(side="left", padx=2)
            tk.Button(r1, text="+24h", command=lambda: self.dev_advance_hours(24)).pack(side="left", padx=2)
            tk.Button(r1, text="+3 días", command=lambda: self.dev_advance_hours(72)).pack(side="left", padx=2)
            tk.Button(r1, text="Reset total", command=self.dev_hard_reset).pack(side="right", padx=2)

            r2 = tk.Frame(dev_bar, bg="#EAEAEA")
            r2.pack(fill="x", pady=2)
            tk.Button(r2, text="Animal ↻", command=self.dev_cycle_species).pack(side="left", padx=2)
            tk.Button(r2, text="Etapa ↻", command=self.dev_cycle_stage).pack(side="left", padx=2)
            tk.Button(r2, text="Anim: Comer", command=lambda: self.play_action_anim("eat")).pack(side="left", padx=2)
            tk.Button(r2, text="Anim: Alegría", command=lambda: self.play_action_anim("joy")).pack(side="left", padx=2)

        def default_caption(self) -> str:
            pet = self.state["pet"]
            lg = self.lang()
            if pet["stage"] == "egg":
                return "Un huevo misterioso... Toca 'Incubar' para descubrir qué animal sale." if lg == "es" else "A mysterious egg... Tap 'Hatch' to discover your animal."
            if not pet["alive"]:
                return f"{pet['name']} partió tras {get_pet_age_days(pet, self.sim_now)} días. Puedes incubar un huevo nuevo."
            if pet["is_sick"]:
                return f"¡{pet['name']} está enfermo/triste! Cuídalo pronto."
            if pet["hunger"] < 25:
                return f"{pet['name']} tiene hambre."
            if pet["poops"] >= 2 or pet["hygiene"] < 30:
                return f"¡Hay suciedad! Limpia a {pet['name']}."
            if pet["happiness"] < 25:
                return f"{pet['name']} está aburrido. Acarícialo o juega."
            return f"{pet['name']} está feliz y sano." if lg == "es" else f"{pet['name']} is happy and healthy."

        def draw_bar(self, canvas: tk.Canvas, pct: float) -> None:
            canvas.delete("all")
            w = int(canvas["width"])
            h = int(canvas["height"])
            fill_w = int(w * max(0.0, min(1.0, pct)))
            if fill_w > 0:
                canvas.create_rectangle(0, 0, fill_w, h, fill="#000000", outline="")

        def render_sprite(self, frame_override: Optional[str] = None) -> None:
            fname = get_sprite_filename(self.state["pet"], frame_override)
            self.lbl_sprite.configure(image=self.get_tk_image(fname, 196))
            self.current_frame = frame_override

        def refresh_ui(self) -> None:
            pet = self.state["pet"]
            lg = self.lang()
            self.lbl_name.configure(text=pet["name"])
            st_lbl = STAGE_LABELS["dead" if not pet["alive"] else pet["stage"]][lg]
            if pet["stage"] == "egg":
                sub = f"{st_lbl} • " + ("Listo para nacer" if lg == "es" else "Ready to hatch")
            else:
                sp_lbl = SPECIES_LABELS.get(pet["species"] or "cat", SPECIES_LABELS["cat"])[lg]
                days = get_pet_age_days(pet, self.sim_now)
                age_txt = ("Recién nacido" if lg == "es" else "Just hatched") if days == 0 else f"{days} d"
                sub = f"{sp_lbl} ({st_lbl}) • {age_txt}"
            self.lbl_sub.configure(text=sub)

            self.btn_hist.configure(text="Historial" if lg == "es" else "History")
            self.btn_settings.configure(text="Ajustes" if lg == "es" else "Settings")

            today_min = self.state["reading"]["today_seconds"] // 60
            goal = self.state["settings"]["daily_goal_minutes"]
            streak = self.state["reading"]["streak_days"]
            if today_min >= goal:
                r_txt = f"✓ Objetivo cumplido ({today_min}/{goal} min) • Racha: {streak} d" if lg == "es" else f"✓ Goal complete ({today_min}/{goal} min) • Streak: {streak} d"
            else:
                r_txt = f"Lectura hoy: {today_min} / {goal} min • Racha: {streak} d" if lg == "es" else f"Read today: {today_min} / {goal} min • Streak: {streak} d"
            self.lbl_reading.configure(text=r_txt)
            self.draw_bar(self.read_canvas, today_min / max(1, goal))

            badge = get_status_badge(pet)
            if badge:
                self.lbl_badge.configure(image=self.get_tk_image(badge, 30))
            else:
                self.lbl_badge.configure(image="")

            self.render_sprite(self.current_frame)

            for child in self.poop_frame.winfo_children():
                child.destroy()
            if pet["alive"] and pet["stage"] != "egg" and pet["poops"] > 0:
                poop_img = self.get_tk_image("poop.png", 28)
                for _ in range(pet["poops"]):
                    tk.Label(self.poop_frame, image=poop_img, bg="#FFFFFF").pack(side="left", padx=4)

            self.lbl_caption.configure(text=self.caption_override or self.default_caption())

            for k, lbl_icon in self.stat_icon_labels.items():
                clamped = max(0.0, min(100.0, float(pet[k])))
                level = 0 if clamped <= 0 else max(1, min(10, int((clamped + 5) // 10)))
                lbl_icon.configure(image=self.get_tk_image(f"stat_{k}_{level}.png", 76))

            for child in self.actions_frame.winfo_children():
                child.destroy()

            if pet["stage"] == "egg":
                tk.Button(
                    self.actions_frame,
                    text="Incubar y nombrar" if lg == "es" else "Hatch & Name",
                    command=self.do_hatch,
                    font=("DejaVu Sans", 11, "bold"),
                    bg="#FFFFFF", fg="#000000", bd=1, relief="solid", pady=8,
                ).pack(fill="x")
            elif not pet["alive"]:
                row = tk.Frame(self.actions_frame, bg="#FFFFFF")
                row.pack(fill="x")
                tk.Button(row, text="Nuevo huevo" if lg == "es" else "New Egg", command=self.do_new_egg, font=("DejaVu Sans", 11, "bold"), bg="#FFFFFF", fg="#000000", bd=1, relief="solid", pady=8).pack(side="left", expand=True, fill="x", padx=(0, 4))
                tk.Button(row, text="Ver historial" if lg == "es" else "View History", command=self.show_memorial, font=("DejaVu Sans", 11, "bold"), bg="#FFFFFF", fg="#000000", bd=1, relief="solid", pady=8).pack(side="left", expand=True, fill="x", padx=(4, 0))
            else:
                total_food = sum(self.state["inventory"].values())
                r1 = tk.Frame(self.actions_frame, bg="#FFFFFF")
                r1.pack(fill="x", pady=(0, 6))
                tk.Button(r1, text=(f"Comer ({total_food})" if lg == "es" else f"Feed ({total_food})"), command=self.show_feed_dialog, font=("DejaVu Sans", 11, "bold"), bg="#FFFFFF", fg="#000000", bd=1, relief="solid", pady=8).pack(side="left", expand=True, fill="x", padx=(0, 4))
                tk.Button(r1, text=("Limpiar" if lg == "es" else "Clean"), command=self.do_clean, font=("DejaVu Sans", 11, "bold"), bg="#FFFFFF", fg="#000000", bd=1, relief="solid", pady=8).pack(side="left", expand=True, fill="x", padx=(4, 0))

                r2 = tk.Frame(self.actions_frame, bg="#FFFFFF")
                r2.pack(fill="x")
                tk.Button(r2, text=("Acariciar" if lg == "es" else "Pet"), command=self.do_pet, font=("DejaVu Sans", 11, "bold"), bg="#FFFFFF", fg="#000000", bd=1, relief="solid", pady=8).pack(side="left", expand=True, fill="x", padx=(0, 4))
                tk.Button(r2, text=("Jugar" if lg == "es" else "Play"), command=self.show_minigame, font=("DejaVu Sans", 11, "bold"), bg="#FFFFFF", fg="#000000", bd=1, relief="solid", pady=8).pack(side="left", expand=True, fill="x", padx=(4, 0))

        def stop_animation(self) -> None:
            if self.anim_after_id is not None:
                self.root.after_cancel(self.anim_after_id)
                self.anim_after_id = None

        def pause_animation(self) -> None:
            self.anim_paused = True
            self.stop_animation()

        def resume_animation(self) -> None:
            self.anim_paused = False
            if self.state["settings"].get("animations_enabled", True) and self.state["pet"]["alive"]:
                self.schedule_next_tick()

        def play_action_anim(self, kind: str) -> None:
            if not self.state["settings"].get("animations_enabled", True) or not self.state["pet"]["alive"]:
                return
            if self.state["pet"]["stage"] == "egg":
                return
            self.action_queue = list(ACTION_SEQUENCES[kind])
            self.anim_paused = False
            self.schedule_next_tick()

        def schedule_next_tick(self) -> None:
            self.stop_animation()
            if self.anim_paused or not self.state["settings"].get("animations_enabled", True) or not self.state["pet"]["alive"]:
                return
            pet = self.state["pet"]
            if self.action_queue:
                frame, delay_ms = self.action_queue.pop(0)
                if not self.action_queue:
                    self.anim_index = 0
            else:
                seq = IDLE_SEQUENCES["egg"] if pet["stage"] == "egg" else IDLE_SEQUENCES[get_base_mood(pet)]
                if self.anim_index >= len(seq):
                    self.anim_index = 0
                frame, delay_ms = seq[self.anim_index]
                self.anim_index = (self.anim_index + 1) % len(seq)

            if frame != self.current_frame:
                self.render_sprite(frame)
            self.anim_after_id = self.root.after(delay_ms, self.schedule_next_tick)

        def do_hatch(self) -> None:
            self.pause_animation()
            name = simpledialog.askstring("Nombre", "Nombre de tu mascota:", initialvalue=self.state["pet"]["name"], parent=self.root)
            if name is not None:
                sp = hatch_egg(self.state, name, self.sim_now)
                sp_lbl = SPECIES_LABELS[sp][self.lang()]
                self.caption_override = f"¡Del huevo nació {self.state['pet']['name']} ({sp_lbl})!"
                self.current_frame = "happy_talk"
                self.save_state()
                self.refresh_ui()
                self.play_action_anim("joy")
            else:
                self.resume_animation()

        def do_new_egg(self) -> None:
            self.pause_animation()
            name = simpledialog.askstring("Nuevo huevo", "Nombre del nuevo huevo:", initialvalue="Mochi", parent=self.root)
            if name is not None:
                fresh = new_default_state(self.sim_now)["pet"]
                fresh["name"] = name.strip()[:24] or "Mochi"
                self.state["pet"] = fresh
                if sum(self.state["inventory"].values()) < 2:
                    self.state["inventory"]["apple"] += 2 - sum(self.state["inventory"].values())
                self.caption_override = f"Has preparado un nuevo huevo para {fresh['name']}."
                self.current_frame = "egg"
                self.save_state()
                self.refresh_ui()
            self.resume_animation()

        def do_clean(self) -> None:
            pet = self.state["pet"]
            if pet["poops"] == 0 and pet["hygiene"] >= 98:
                self.caption_override = f"{pet['name']} ya está completamente limpio."
                self.refresh_ui()
                return
            before = pet["hygiene"]
            pet["hygiene"] = clamp(pet["hygiene"] + 45 + pet["poops"] * 10, 0, 100)
            pet["poops"] = 0
            pet["poop_accum_hours"] = 0.0
            recover_neglect(pet)
            self.caption_override = f"¡Todo reluciente! (+{int(round(pet['hygiene'] - before))} Higiene)."
            self.save_state()
            self.refresh_ui()
            self.play_action_anim("joy")

        def do_pet(self) -> None:
            pet = self.state["pet"]
            elapsed = self.sim_now - pet["last_pet_at"]
            if elapsed < 1800:
                rem = max(1, math.ceil((1800 - elapsed) / 60))
                self.caption_override = f"Espera {rem} min para volver a acariciar."
                self.refresh_ui()
                return
            before = pet["happiness"]
            pet["last_pet_at"] = self.sim_now
            pet["happiness"] = clamp(pet["happiness"] + 12, 0, 100)
            recover_neglect(pet)
            self.caption_override = f"¡A {pet['name']} le encantó la caricia! (+{int(round(pet['happiness'] - before))} Ánimo)."
            self.save_state()
            self.refresh_ui()
            self.play_action_anim("joy")

        def show_feed_dialog(self) -> None:
            self.pause_animation()
            total = sum(self.state["inventory"].values())
            if total <= 0:
                messagebox.showinfo("Despensa vacía", "No te queda comida. Usa '+15m lectura' o lee para conseguir comida.", parent=self.root)
                self.resume_animation()
                return

            win = tk.Toplevel(self.root)
            win.title("Despensa")
            win.configure(bg="#FFFFFF", padx=14, pady=12)
            win.transient(self.root)
            win.grab_set()

            def close_win() -> None:
                win.destroy()
                self.resume_animation()

            win.protocol("WM_DELETE_WINDOW", close_win)
            tk.Label(win, text="Elige una comida:", font=("DejaVu Sans", 11, "bold"), bg="#FFFFFF").pack(pady=(0, 8))

            for fid in FOOD_ORDER:
                qty = self.state["inventory"][fid]
                if qty > 0:
                    f = FOODS[fid]
                    label = f"{f[self.lang()]} (x{qty})  +{f['hunger']} Hambre, +{f['happiness']} Ánimo"

                    def on_pick(chosen: str = fid) -> None:
                        win.destroy()
                        self.state["inventory"][chosen] -= 1
                        pet = self.state["pet"]
                        fd = FOODS[chosen]
                        pet["hunger"] = clamp(pet["hunger"] + fd["hunger"], 0, 100)
                        pet["happiness"] = clamp(pet["happiness"] + fd["happiness"], 0, 100)
                        pet["hygiene"] = clamp(pet["hygiene"] + fd["hygiene"], 0, 100)
                        pet["poop_accum_hours"] += 2.5
                        recover_neglect(pet)
                        self.caption_override = f"{pet['name']} comió {fd[self.lang()]} (+{fd['hunger']} Hambre, +{fd['happiness']} Ánimo)."
                        self.save_state()
                        self.refresh_ui()
                        self.play_action_anim("eat")

                    tk.Button(win, text=label, command=on_pick, bg="#FFFFFF", bd=1, relief="solid", pady=6, padx=10).pack(fill="x", pady=3)

            tk.Button(win, text="Cancelar", command=close_win, bg="#FFFFFF", bd=1, relief="solid", pady=5).pack(fill="x", pady=(8, 0))

        def show_minigame(self) -> None:
            self.pause_animation()
            win = tk.Toplevel(self.root)
            win.title("Jugar: ¿Adónde mirará?")
            win.configure(bg="#FFFFFF", padx=16, pady=12)
            win.transient(self.root)
            win.grab_set()

            state_g = {"round": 1, "wins": 0, "done": False}
            lbl_info = tk.Label(win, text="Ronda 1 / 3  •  Aciertos: 0", font=("DejaVu Sans", 10, "bold"), bg="#FFFFFF")
            lbl_info.pack(pady=4)

            stage_g = tk.Frame(win, bg="#FFFFFF")
            stage_g.pack(pady=8)
            lbl_arrow_l = tk.Label(stage_g, bg="#FFFFFF", width=48)
            lbl_arrow_l.pack(side="left", padx=6)
            lbl_pet = tk.Label(stage_g, image=self.get_tk_image(get_sprite_filename(self.state["pet"], "happy"), 110), bg="#FFFFFF")
            lbl_pet.pack(side="left")
            lbl_arrow_r = tk.Label(stage_g, bg="#FFFFFF", width=48)
            lbl_arrow_r.pack(side="left", padx=6)

            lbl_msg = tk.Label(win, text=f"Elige izquierda o derecha antes de que {self.state['pet']['name']} mire.", bg="#FFFFFF", wraplength=280)
            lbl_msg.pack(pady=6)

            btn_row = tk.Frame(win, bg="#FFFFFF")
            btn_row.pack(fill="x", pady=4)

            def close_game() -> None:
                win.destroy()
                if state_g["done"]:
                    self.play_action_anim("joy")
                else:
                    self.resume_animation()

            win.protocol("WM_DELETE_WINDOW", close_game)

            def play_turn(guess: str) -> None:
                if state_g["done"]:
                    return
                ans = random.choice(["left", "right"])
                hit = guess == ans
                if hit:
                    state_g["wins"] += 1
                lbl_arrow_l.configure(image=self.get_tk_image("arrow_left.png", 40) if ans == "left" else "")
                lbl_arrow_r.configure(image=self.get_tk_image("arrow_right.png", 40) if ans == "right" else "")
                dir_txt = "izquierda" if ans == "left" else "derecha"

                if state_g["round"] >= 3:
                    state_g["done"] = True
                    won = state_g["wins"] >= 2
                    gain = 22 if won else 10
                    pet = self.state["pet"]
                    pet["happiness"] = clamp(pet["happiness"] + gain, 0, 100)
                    pet["hunger"] = clamp(pet["hunger"] - 5, 0, 100)
                    recover_neglect(pet)
                    self.caption_override = f"{'¡Victoria!' if won else 'Buen intento.'} +{gain} Ánimo."
                    self.save_state()
                    self.refresh_ui()
                    lbl_info.configure(text=f"Ronda 3 / 3  •  Aciertos: {state_g['wins']}")
                    lbl_msg.configure(text=f"{'¡Ganaste!' if won else 'Fin del juego'} ({state_g['wins']}/3) • +{gain} Ánimo")
                    for w in btn_row.winfo_children():
                        w.destroy()
                    tk.Button(btn_row, text="Volver", command=close_game, bg="#FFFFFF", bd=1, relief="solid", pady=6).pack(fill="x")
                else:
                    state_g["round"] += 1
                    lbl_info.configure(text=f"Ronda {state_g['round']} / 3  •  Aciertos: {state_g['wins']}")
                    lbl_msg.configure(text=f"{'¡Acertaste!' if hit else '¡Ups!'} Miró a la {dir_txt}.")

            tk.Button(btn_row, text="◀ Izquierda", command=lambda: play_turn("left"), bg="#FFFFFF", bd=1, relief="solid", pady=6).pack(side="left", expand=True, fill="x", padx=3)
            tk.Button(btn_row, text="Derecha ▶", command=lambda: play_turn("right"), bg="#FFFFFF", bd=1, relief="solid", pady=6).pack(side="left", expand=True, fill="x", padx=3)

        def show_memorial(self) -> None:
            self.pause_animation()
            mem = self.state["memorial"]
            if not mem:
                messagebox.showinfo("Historial", "Todavía no hay mascotas en el historial.", parent=self.root)
            else:
                lines = []
                for e in mem:
                    sp = SPECIES_LABELS.get(e.get("species", "cat"), SPECIES_LABELS["cat"])[self.lang()]
                    st = STAGE_LABELS.get(e.get("stage", "baby"), STAGE_LABELS["baby"])[self.lang()]
                    d = dt.datetime.fromtimestamp(e.get("died_at", self.sim_now)).strftime("%Y-%m-%d")
                    lines.append(f"• {e['name']} ({sp} - {st}) — {e['age_days']} días, {e['reading_minutes']} min ({d})")
                messagebox.showinfo("Historial de mascotas", "\n".join(lines), parent=self.root)
            self.resume_animation()

        def show_settings(self) -> None:
            self.pause_animation()
            win = tk.Toplevel(self.root)
            win.title("Ajustes")
            win.configure(bg="#FFFFFF", padx=14, pady=12)
            win.transient(self.root)
            win.grab_set()

            def close_s() -> None:
                win.destroy()
                self.resume_animation()

            win.protocol("WM_DELETE_WINDOW", close_s)

            def toggle_anim() -> None:
                self.state["settings"]["animations_enabled"] = not self.state["settings"].get("animations_enabled", True)
                self.save_state()
                win.destroy()
                self.refresh_ui()
                self.show_settings()

            def toggle_lang() -> None:
                self.state["settings"]["language"] = "en" if self.lang() == "es" else "es"
                self.save_state()
                win.destroy()
                self.refresh_ui()
                self.show_settings()

            def change_goal() -> None:
                val = simpledialog.askinteger("Objetivo diario", "Minutos al día (5-240):", initialvalue=self.state["settings"]["daily_goal_minutes"], minvalue=5, maxvalue=240, parent=win)
                if val:
                    self.state["settings"]["daily_goal_minutes"] = val
                    self.save_state()
                    self.refresh_ui()

            anim_txt = "Activadas" if self.state["settings"].get("animations_enabled", True) else "Desactivadas"
            tk.Button(win, text=f"Objetivo diario: {self.state['settings']['daily_goal_minutes']} min", command=change_goal, bg="#FFFFFF", bd=1, relief="solid", pady=6).pack(fill="x", pady=3)
            tk.Button(win, text=f"Idioma: {self.lang().upper()}", command=toggle_lang, bg="#FFFFFF", bd=1, relief="solid", pady=6).pack(fill="x", pady=3)
            tk.Button(win, text=f"Animaciones e-ink: {anim_txt}", command=toggle_anim, bg="#FFFFFF", bd=1, relief="solid", pady=6).pack(fill="x", pady=3)
            tk.Button(win, text="Cerrar", command=close_s, bg="#FFFFFF", bd=1, relief="solid", pady=6).pack(fill="x", pady=(8, 0))

        # Dev testing toolbar actions
        def dev_add_reading(self, minutes: int) -> None:
            today = dt.date.fromtimestamp(self.sim_now).isoformat()
            yday = (dt.date.fromtimestamp(self.sim_now) - dt.timedelta(days=1)).isoformat()
            self.state["reading"]["today_seconds"] += minutes * 60
            info = sync_reading(self.state, today, yday)
            if info["foods_granted"]:
                names = ", ".join(FOODS[f][self.lang()] for f in info["foods_granted"])
                self.caption_override = f"¡Objetivo cumplido! Ganaste: {names}"
            elif info["extra_foods"]:
                names = ", ".join(FOODS[f][self.lang()] for f in info["extra_foods"])
                self.caption_override = f"¡Bonus lectura extra! +{names}"
            else:
                self.caption_override = f"+{minutes} min leídos hoy."
            self.save_state()
            self.refresh_ui()

        def dev_advance_hours(self, hours: int) -> None:
            self.sim_now += hours * 3600
            ev = tick_state(self.state, self.sim_now)
            if ev["died"]:
                self.caption_override = f"{self.state['pet']['name']} falleció por abandono (+{hours}h)."
            elif ev["evolved_to"]:
                self.caption_override = f"¡{self.state['pet']['name']} evolucionó a {ev['evolved_to']}!"
            else:
                self.caption_override = f"Avanzaron +{hours}h."
            self.save_state()
            self.refresh_ui()
            self.resume_animation()

        def dev_cycle_species(self) -> None:
            pet = self.state["pet"]
            if pet["stage"] == "egg":
                pet["stage"] = "baby"
                pet["hatched_at"] = self.sim_now
                pet["species"] = SPECIES_ORDER[0]
            else:
                cur = pet.get("species") or "dog"
                idx = (SPECIES_ORDER.index(cur) + 1) % len(SPECIES_ORDER)
                pet["species"] = SPECIES_ORDER[idx]
            pet["alive"] = True
            self.current_frame = None
            self.caption_override = f"Vista previa: {SPECIES_LABELS[pet['species']]['es']}"
            self.save_state()
            self.refresh_ui()
            self.resume_animation()

        def dev_cycle_stage(self) -> None:
            pet = self.state["pet"]
            cur = pet["stage"]
            idx = (STAGE_ORDER.index(cur) + 1) % len(STAGE_ORDER)
            nxt = STAGE_ORDER[idx]
            pet["stage"] = nxt
            pet["alive"] = True
            if nxt != "egg" and not pet.get("species"):
                pet["species"] = "cat"
            if nxt != "egg" and not pet.get("hatched_at"):
                pet["hatched_at"] = self.sim_now
            self.current_frame = None
            self.caption_override = f"Etapa: {STAGE_LABELS[nxt]['es']}"
            self.save_state()
            self.refresh_ui()
            self.resume_animation()

        def dev_hard_reset(self) -> None:
            self.sim_now = time.time()
            self.state = new_default_state(self.sim_now)
            self.current_frame = None
            self.caption_override = None
            self.save_state()
            self.refresh_ui()
            self.resume_animation()

    root = tk.Tk()
    KindlePetSimulatorApp(root)
    root.mainloop()


def main() -> None:
    parser = argparse.ArgumentParser(description="KindlePet local desktop simulator.")
    parser.add_argument("--self-test", action="store_true", help="Run headless verification checks and exit.")
    args = parser.parse_args()
    if args.self_test:
        run_self_test()
    else:
        launch_gui()


if __name__ == "__main__":
    main()
