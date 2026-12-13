# KindlePet (Plugin para KOReader)

Mascota virtual estilo Tamagotchi en blanco y negro diseñada específicamente para la pantalla e-ink de tu Kindle dentro de **KOReader**, conectada directamente con tus hábitos de lectura diarios.

---

## Instalación en Kindle

### Opción A: Desde KOReader App Store (`omer-faruq/appstore.koplugin`)
Si tienes instalado el plugin **App Store** en KOReader:
1. Publica el repositorio en GitHub con el **topic** `koreader-plugin` y crea un **Release** (al subir un tag `v*`, GitHub Actions genera y adjunta automáticamente `kindlepet.koplugin.zip`).
2. En tu Kindle abre **Herramientas → App Store → Search / Plugins** y busca **KindlePet**.
3. Pulsa **Instalar** y reinicia KOReader (desde la misma tienda también recibirás actualizaciones futuras).

### Opción B: Instalación manual por USB
1. Conecta tu Kindle al ordenador por USB (o usa transferencia inalámbrica).
2. Copia la carpeta completa `kindlepet.koplugin` dentro de la carpeta de plugins de KOReader:
   - Ruta habitual en Kindle: `/mnt/us/koreader/plugins/kindlepet.koplugin`
3. Reinicia KOReader.

> Para empaquetar localmente el `.zip` compatible con AppStore:
> ```bash
> bash tools/package_release.sh
> ```
> Genera `dist/kindlepet.koplugin.zip` con la carpeta raíz `kindlepet.koplugin/`.

## Integración con Bookshelf (`AndyHazz/bookshelf.koplugin`)

KindlePet incluye un micro-módulo oficial en `kindlepet.koplugin/bookshelf_modules/kindlepet.lua` para mostrar tu Tamagotchi vivo directamente en **Bookshelf** (con tu animal actual, huevo o indicador de estado, y abriendo KindlePet al tocarlo):

- **Activar con 1 toque (recomendado):** Abre **KindlePet → Ajustes → Mostrar en repisa de Bookshelf** para colocarlo automáticamente en tu repisa principal.
- **Colocar o mover manualmente:** En Bookshelf abre el editor de diseño (**+** o pulsación larga en una tarjeta/repisa), busca el grupo **KindlePet** y añade la tarjeta **KindlePet** a cualquiera de tus repisas (funciona tanto en vista de **portadas** como apoyado en la repisa en vista de **lomos**) o en el panel superior.
- **Personalizar icono en repisa:** Mantén pulsado el icono de KindlePet en Bookshelf → **Module settings…** para alternar entre estilo **Tamagotchi** (carcasa clásica con pantalla LCD) o **Solo mascota**, y mostrar u ocultar el nombre.

## Cómo abrir KindlePet

- **Menú principal:** Abre el menú superior → **Herramientas** (ícono llave inglesa) → **KindlePet**.
- **Gesto rápido (recomendado):** Ve a **Configuración → Gestos y pulsaciones** y asigna la acción **KindlePet** (categoría *General*) a una esquina o deslizamiento para abrir tu mascota al instante desde cualquier libro.

---

## Mecánicas del juego

### Lectura y recompensas de comida
- **Objetivo diario configurable** (por defecto **30 min/día**, ajustable de 5 a 240 min en Ajustes).
- **Lectura híbrida automática:** Lee tus minutos diarios desde las estadísticas nativas de KOReader (`statistics.sqlite3`) y, si estuvieran desactivadas, usa un contador interno de sesión como respaldo.
- Al alcanzar el objetivo diario recibes un **aviso discreto** sin interrumpir tu lectura y ganas **entre 1 y 3 comidas al azar** (Manzana, Onigiri, Ramen, Pastel o Té verde).
- **Bonus de racha:** Cada **3 días consecutivos** cumpliendo tu objetivo recibes una comida especial extra (Té verde o Pastel).
- **Lectura extra:** Por cada bloque adicional completo igual a tu objetivo diario (hasta 3 extras por día), recibes 1 comida adicional.

### Cuidados, animaciones y estados
- **Hambre:** Alimenta a tu mascota desde la despensa con las comidas ganadas leyendo.
- **Higiene:** Con el paso de las horas aparecen suciedades en el suelo (hasta 4). Usa **Limpiar** para recogerlas y restaurar la higiene.
- **Ánimo:** Usa **Acariciar** (con espera de 30 min) o **Jugar** al minijuego de **los vasitos** (*"¿Dónde está?"*: sigue a tu mascota mientras se mezclan 3 vasos y elige dónde quedó, hasta 5 partidas premiadas al día).
- **Animaciones e-ink:** Tu mascota parpadea, mueve la boca, mastica al comer y el huevo se mueve suavemente usando refresco parcial rápido (activable/desactivable desde **Ajustes**).

### Animales, evolución y modo estricto
- Al incubar un huevo nace **un animal al azar** entre 5 especies: **Perro, Gato, Gallina, Rana o Ajolote**.
- Tu mascota evoluciona según los días de vida y el tiempo compartido leyendo:
  **Huevo → Bebé → Joven → Adulto**.
- **Ritmo lector diario (modo estricto):**
  - Requiere **1 o 2 cuidados al día**.
  - Si la descuidas **~2–3 días**, se pone **enferma/triste**.
  - Si pasa **~5–6 días** sin cuidados, **fallece** y pasa al **Historial** (pudiendo incubar un huevo nuevo conservando tu despensa).

---

## Probar en tu PC (sin pasarlo al Kindle)

Tienes **dos formas** de probar KindlePet directamente en tu ordenador Linux:

### 1. Simulador local instantáneo (Python + Tkinter)
No descarga nada ni requiere instalar KOReader. Incluye botones de prueba rápida (`+15m lectura`, `+6h`, `+24h`, `+3 días`, cambiar animal y etapa al instante):
```bash
python3 tools/simulator.py
```

### 2. KOReader real en escritorio Linux (ejecuta el código Lua real)
Descarga el AppImage oficial de KOReader para Linux `x86_64`, enlaza `kindlepet.koplugin` en `~/.config/koreader/plugins/` y abre KOReader centrado manteniendo la proporción y escala DPI exactas de un **Kindle 11 de 6"** (`1072:1448`) adaptadas a la altura de tu monitor:
```bash
bash tools/install_koreader_linux.sh
```
Dentro de KOReader ve a **Herramientas → KindlePet**.

---

## Regenerar sprites (opcional para desarrollo)

```bash
python3 tools/generate_sprites.py
```

---

## English Summary

**KindlePet** is a native e-ink Tamagotchi-style virtual pet plugin for **KOReader**.
Install it via **KOReader App Store** (`omer-faruq/appstore.koplugin`, using GitHub topic `koreader-plugin` and release asset `kindlepet.koplugin.zip` built by `bash tools/package_release.sh`) or copy `kindlepet.koplugin/` into `koreader/plugins/` and restart KOReader (or test locally on Linux with `python3 tools/simulator.py` or real KOReader desktop via `bash tools/install_koreader_linux.sh`). Open it from **Tools → KindlePet**, bind a gesture, or place the live **Bookshelf** micro-module (`AndyHazz/bookshelf.koplugin` via `kindlepet.koplugin/bookshelf_modules/kindlepet.lua`, or toggle **KindlePet → Settings → Show on Bookshelf shelf**) right on any shelf (covers or spines view) so tapping it launches your pet. Daily reading time is tracked automatically from `statistics.sqlite3` (with an internal session timer fallback); reaching your daily goal awards 1–3 random foods, plus 3-day streak and extra reading bonuses. Each hatched egg randomly reveals one of 5 cute animals (**Dog, Cat, Chicken, Frog, or Axolotl**) with gentle e-ink animations (blinking, talking, chewing, egg wiggle), evolves (`Egg → Baby → Young → Adult`), and follows a strict daily-reader care pace (~2–3 days neglect → sick/sad, ~5–6 days neglect → departed & archived in History).
