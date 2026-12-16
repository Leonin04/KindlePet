<div align="center">

# KindlePet

**Tu mascota virtual estilo Tamagotchi para KOReader (Blanco y Negro + Color automático), conectada con tu lectura diaria.**

**Español** • [English](README.md) • [Français](README.fr.md) • [Italiano](README.it.md) • [Português](README.pt.md)

<img src="docs/screenshots/pet_screen.png" alt="Pantalla principal de KindlePet" width="320" />

</div>

---

## ¿Qué es KindlePet?

**KindlePet** convierte tu Kindle (o cualquier dispositivo con KOReader) en una mascota virtual e-ink. Lee un rato cada día para conseguir comida para tu compañero, mantenlo limpio, juega con él y míralo crecer desde un huevo hasta convertirse en adulto, sin interrumpir nunca tu lectura.

### Características principales

- **Leer te da comida y reto extra:** Configura tu objetivo diario (por defecto **30 min/día**). Al cumplirlo mientras lees, aparece un aviso discreto abajo a la izquierda con **tu mascota sonriendo**, te regala **1–3 comidas al azar** (más premio cada **3 días de racha**) y desbloquea un **reto extra diario aleatorio** (15, 20 o 25 min) debajo de la barra principal.
- **10 animales adorables al azar:** Al incubar nace un **Perro, Gato, Gallina, Rana, Ajolote, Ardilla, Dragón, Búho, Serpiente o Hámster**, con 3 etapas (**Bebé → Joven → Adulto**), animaciones suaves e **icono de progreso de evolución** arriba a la izquierda.
- **Modo Color automático + Blanco y Negro:** En pantallas monocromo se ve en B/N de alto contraste y en lectores a color (Kobo Clara Colour, Kindle Colorsoft, etc.) activa automáticamente una paleta pastel e-ink, configurable en **Ajustes generales**.
- **Interfaz táctil y porcentajes exactos:** Debajo de tu mascota (cuando ya ha nacido) salen 3 circulitos grandes con su **porcentaje exacto** que sirven de accesos directos: toca la **mascota** para acariciarla, **tenedor y cuchillo** para comer, **jabón** para limpiar y **carita feliz** para jugar.
- **Despensa visual (8 ítems):** Ilustraciones PNG para **Manzana, Onigiri, Hamburguesa, Ramen, Helado, Pastel, Té verde** y el especial **Caramelo dorado** (recupera una racha perdida sin tocar hambre ni ánimo); los agotados a `x0` salen grises.
- **2 Minijuegos + Cooldowns:** Al tocar la **Carita feliz** se abre un menú visual con **Vasitos** (1 h), **Piedra, Papel, Tijera** solo con iconos (1 h) y **Acariciar** (30 min). Además, el reinicio manual tiene espera de 24 h mientras tu mascota vive.
- **5 Idiomas:** Disponible en **Español, English, Français, Italiano y Português** (detección automática o manual en Ajustes generales).
- **Integración con Bookshelf y SimpleUI:** Compatible con [`AndyHazz/bookshelf.koplugin`](https://github.com/AndyHazz/bookshelf.koplugin) y [`simpleui.koplugin`](https://github.com/doctorhetfield-cmd/simpleui.koplugin) para mostrar tu mascota directamente al abrir el lector.
- **Actualizaciones seguras:** Tu partida, mascota, racha e historial se guardan en la carpeta `settings/` de KOReader, así que nunca los pierdes al actualizar.

---

## Capturas

<div align="center">

| Pantalla principal y círculos táctiles | Despensa visual de comidas |
| :---: | :---: |
| <img src="docs/screenshots/pet_screen.png" alt="Pantalla principal" width="280" /> | <img src="docs/screenshots/food_pantry.png" alt="Despensa de comida" width="280" /> |

| Minijuego de los vasitos y pop-up al cumplir meta leyendo |
| :---: |
| <img src="docs/screenshots/minigame_and_popup.png" alt="Minijuego y popup de lectura" width="580" /> |

| Modo Color, Menú de juegos y Piedra, Papel, Tijera |
| :---: |
| <img src="docs/screenshots/color_and_rps.png" alt="Modo color, menú de juegos y piedra papel tijera" width="580" /> |

| Animales adoptables y widget en Bookshelf |
| :---: |
| <img src="docs/screenshots/animals_and_bookshelf.png" alt="Animales e integración con Bookshelf" width="580" /> |

</div>

---

## Instalación

### Opción 1: Desde KOReader App Store (Recomendado)

Si tienes instalado [`appstore.koplugin`](https://github.com/omer-faruq/appstore.koplugin) en tu dispositivo:

1. Abre **Herramientas → App Store → Plugins** en KOReader.
2. Busca **KindlePet** *(si todavía no sale, pulsa **⚙️ → Force full refresh**)*.
3. Pulsa **Instalar** y reinicia KOReader.

Las futuras actualizaciones aparecerán directamente en **App Store → Actualizaciones** conservando tu mascota intacta.

### Opción 2: Instalación manual por USB

1. Descarga el último `kindlepet.koplugin.zip` desde [Releases](https://github.com/Leonin04/KindlePet/releases).
2. Descomprímelo para obtener la carpeta `kindlepet.koplugin`.
3. Copia la carpeta completa `kindlepet.koplugin` dentro de `plugins/` en tu dispositivo:
   - **Kindle:** `/mnt/us/koreader/plugins/kindlepet.koplugin`
   - **Kobo:** `.adds/koreader/plugins/kindlepet.koplugin`
   - **Android:** `/sdcard/koreader/plugins/kindlepet.koplugin`
   - **PocketBook:** `applications/koreader/plugins/kindlepet.koplugin`
   - **Escritorio Linux / macOS:** `~/.config/koreader/plugins/kindlepet.koplugin`
4. Reinicia KOReader.

---

## Cómo abrir y jugar

- **Menú principal:** Menú superior → **Herramientas** (llave inglesa) → **KindlePet**.
- **Gesto rápido (recomendado):** En **Configuración → Gestos y pulsaciones** asigna **KindlePet** (*General*) a una esquina o deslizamiento para abrir tu mascota en cualquier momento.
- **Guía dentro de la app:** Pulsa la tuerca (⚙️) → **Instrucciones / Cómo jugar** para tener todas las reglas siempre a mano.

### Controles y ritmo diario

| Acción | Cómo hacerlo | Efecto |
| :--- | :--- | :--- |
| **Incubar huevo** | Pulsa **Incubar y nombrar** (o toca el huevo) | Le pones nombre y nace uno de los 10 animales al azar |
| **Acariciar** | Toca directamente a tu mascota | Sube el ánimo (espera de 30 min) |
| **Comer** | Toca el círculo de **Tenedor y cuchillo** | Abre la despensa con tarjetas para darle comida ganada leyendo |
| **Limpiar** | Toca el círculo de la **Pastilla de jabón** | Recoge suciedades y restaura la higiene |
| **Jugar y cariño** | Toca el círculo de la **Carita feliz** | Abre menú con *Vasitos* (1 h), *Piedra, Papel, Tijera* (1 h) y *Acariciar* (30 min) |
| **Evolución** | Toca la **flecha arriba a la izquierda** | Muestra los días y minutos de lectura que faltan para evolucionar |

- **Ritmo lector diario:** Con **1 o 2 cuidados al día** tu compañero crece sano y contento. Si lo descuidas **~2–3 días** enferma; si pasa **~5–6 días** sin ningún cuidado, se despide y pasa al **Historial** (icono de reloj arriba a la derecha), conservando tu despensa para un huevo nuevo.

---

## Integración con Bookshelf (`AndyHazz/bookshelf.koplugin`)

Si también usas **Bookshelf**, KindlePet trae su propio módulo de repisa integrado:

1. **Con un toque:** Abre **KindlePet → ⚙️ Ajustes → Mostrar en repisa de Bookshelf**.
2. **O añádelo manualmente:** En el editor de diseño de Bookshelf (`+` o pulsación larga en una repisa), abre el grupo **KindlePet** y colócalo donde quieras (funciona tanto en vista de **portadas** como apoyado en vista de **lomos**).
3. **Personalizar:** Mantén pulsado el icono en Bookshelf → **Module settings…** para elegir entre carcasa **Tamagotchi** o **Solo mascota**, y mostrar u ocultar su nombre.

---

## Integración con SimpleUI (`doctorhetfield-cmd/simpleui.koplugin`)

Si usas **SimpleUI**, KindlePet incluye una **tarjeta compacta de 1/3 de ancho** para tu pantalla de inicio (sprite a la izquierda; nombre e icono de estado a la derecha):

1. **Con un toque:** Abre **KindlePet → ⚙️ Ajustes → Mostrar en SimpleUI**.
2. **O añádela manualmente:** En la configuración de módulos de SimpleUI (**Extras → KindlePet**), actívala y muévela a la fila que prefieras.
3. **Acceso directo:** Toca la tarjeta para abrir KindlePet y al cerrar volverá a SimpleUI actualizando el estado de tu mascota al instante.

---

## Contribuir

¿Quieres añadir animales, idiomas, comidas o módulos? Consulta [CONTRIBUTING.md](CONTRIBUTING.md) para ver la arquitectura y cómo probar todo en local.

## Pruebas locales y desarrollo

<details>
<summary>Ejecutar en PC Linux sin pasarlo al Kindle</summary>

- **KOReader real en escritorio Linux** (descarga el AppImage oficial en `.local-koreader/` y abre en proporción de Kindle 11 de 6"):
  ```bash
  bash tools/install_koreader_linux.sh
  ```
- **Simulador rápido en Python/Tkinter:**
  ```bash
  python3 tools/simulator.py
  ```
- **Regenerar sprites o empaquetar release:**
  ```bash
  python3 tools/generate_sprites.py
  bash tools/package_release.sh
  ```

</details>
