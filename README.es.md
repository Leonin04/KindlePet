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

- **Leer te da comida y reto extra:** Elige tu objetivo diario al nacer el huevo (por defecto **30 min/día**, bloqueado durante la vida de esa mascota hasta el siguiente huevo). Al cumplirlo mientras lees, aparece un aviso discreto abajo a la izquierda con **tu mascota sonriendo**, te regala **1–3 comidas al azar** (más premio cada **3 días de racha**) y desbloquea un **reto extra diario aleatorio** (15, 20 o 25 min) debajo de la barra principal.
- **Misión de incubación de 15 minutos:** En lugar de nacer con un botón, lee **15 minutos** para incubar tu huevo. Al completar la misión y abrir KindlePet, podrás ponerle nombre, elegir su meta diaria y verla eclosionar.
- **16 animales adorables:** Descubre un **Perro, Gato, Gallina, Rana, Ajolote, Ardilla, Dragón, Búho, Serpiente, Hámster, Gamba, Langosta, Pony, Conejo, León o Reno**, cada uno con 3 etapas (**Bebé → Joven → Adulto**) y animaciones suaves en e-ink.
- **Cupones de adopción:** Consigue un **Cupón de adopción** garantizado cada **7 días de racha**, al completar una vida entera con **Cuidado perfecto** (sin enfermar nunca) o con un **2% de probabilidad** al completar tu meta diaria, con ventana explicativa al ganarlo. Al nacer un huevo, podrás gastar 1 cupón para elegir cualquiera de las 16 especies en un selector visual paginado (`▲`/`▼`) en lugar de que sea al azar.
- **Evolución visual y Modo Vacaciones de 2 días:** Toca la flecha arriba a la izquierda para ver la **silueta** de la siguiente etapa con barras de días y minutos de lectura. ¿Vas a estar sin usar el eBook? Toca el icono de la **isla con sombrilla** para congelar hambre, higiene, ánimo y el **envejecimiento natural** durante **48 horas**.
- **Modo Color automático + Blanco y Negro:** En pantallas monocromo se ve en B/N de alto contraste y en lectores a color (Kobo Clara Colour, Kindle Colorsoft, etc.) activa automáticamente una paleta pastel e-ink, configurable en **Ajustes generales**.
- **Interfaz táctil unificada y porcentajes exactos:** Debajo de tu mascota (cuando ya ha nacido) salen 3 circulitos grandes con su **porcentaje exacto** y accesos directos: toca la **mascota** para acariciarla (con saludos según la hora del día), el **icono de estado** arriba a la derecha del recuadro (estrellita, calavera o hambre) para ver debajo qué significa, **tenedor y cuchillo** para abrir la **Despensa paginada**, **jabón** para limpiar y **carita feliz** para jugar.
- **Despensa visual paginada (8 ítems):** Ilustraciones PNG para **Manzana, Onigiri, Hamburguesa, Ramen, Helado, Pastel, Té verde** y el especial **Caramelo dorado** (recupera una racha perdida sin tocar hambre ni ánimo) en páginas de 2×2 tarjetas; los agotados a `x0` salen grises.
- **Álbum de Mascotas e Historial de acciones:** Toca el icono del **libro** arriba para ver la lista paginada de todas tus mascotas (pulsa cualquiera para abrir su **ficha visual** con días vividos, minutos leídos juntos, estado y **sellos estilo pasaporte** a la derecha de cada fila: **corona** si completó su vida feliz, **calavera** por descuido y **flecha circular** si se reinició manualmente) y el **reloj** para repasar el historial paginado de acciones.
- **Ciclo de vida natural y Despedida:** Cada mascota adulta completa su ciclo vital de forma tranquila entre los **21 y 24 días activos** (pausados en **Modo Vacaciones**), mostrando un **mensaje de despedida**, otorgando el **sello de corona** en el Álbum, un **bonus de 3 comidas** en la despensa para el siguiente huevo y premio de **Cuidado perfecto** (**+1 Cupón de adopción** si nunca enfermó).
- **2 Minijuegos + Cooldowns:** Al tocar la **Carita feliz** se abre un menú visual con **Vasitos** (1 h), **Piedra, Papel, Tijera** solo con iconos (1 h) y **Acariciar** (30 min). Además, el reinicio manual tiene espera de 24 h mientras tu mascota vive.
- **5 Idiomas:** Disponible en **Español, English, Français, Italiano y Português** (detección automática o manual en Ajustes generales con iconos).
- **Integración con Bookshelf, SimpleUI y ZenOS:** Compatible con [`AndyHazz/bookshelf.koplugin`](https://github.com/AndyHazz/bookshelf.koplugin), [`simpleui.koplugin`](https://github.com/doctorhetfield-cmd/simpleui.koplugin) y la barra inferior de [`xZenLabs/zen-os`](https://github.com/xZenLabs/zen-os) (sprite y nombre en vivo). Todos los toggles están reunidos en **Ajustes → Widgets**.
- **Actualizaciones seguras:** Tu partida, mascota, cupones, racha e historial se guardan en la carpeta `settings/` de KOReader, así que nunca los pierdes al actualizar.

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

| 16 animales adoptables y widgets en Bookshelf / SimpleUI |
| :---: |
| <img src="docs/screenshots/animals_and_bookshelf.png" alt="16 animales e integración con Bookshelf, SimpleUI y ZenOS" width="580" /> |

| Novedades v1.5: 4 nuevas especies, sellos de pasaporte, menú Widgets (ZenOS) y badges pulsables |
| :---: |
| <img src="docs/screenshots/v15_features.png" alt="Novedades v1.5: 4 nuevas especies, sellos de pasaporte, menú Widgets con ZenOS y badges pulsables" width="580" /> |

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
| **Incubar huevo** | Lee **15 minutos** | Completa la misión del huevo para ponerle nombre, elegir su meta diaria y que nazca 1 de los 16 animales (o usa un Cupón para elegirlo) |
| **Acariciar** | Toca directamente a tu mascota | Sube el ánimo (espera de 30 min) |
| **Comer** | Toca el círculo de **Tenedor y cuchillo** | Abre la despensa paginada para darle comida ganada leyendo |
| **Limpiar** | Toca el círculo de la **Pastilla de jabón** | Recoge suciedades y restaura la higiene |
| **Jugar y cariño** | Toca el círculo de la **Carita feliz** | Abre menú con *Vasitos* (1 h), *Piedra, Papel, Tijera* (1 h) y *Acariciar* (30 min) |
| **Evolución** | Toca la **flecha arriba a la izquierda** | Muestra la silueta de la siguiente fase, días y minutos de lectura restantes |
| **Modo Vacaciones** | Toca la **isla con sombrilla** arriba | Congela hambre, higiene, ánimo y envejecimiento durante 2 días (48 h) |
| **Álbum e Historial** | Toca el **libro** o el **reloj** arriba | Consulta las fichas de todas tus mascotas o el historial de acciones |

- **Ritmo lector diario:** Con **1 o 2 cuidados al día** tu compañero crece sano y contento (y puedes usar el **Modo Vacaciones de 48 h** si te tomas un descanso). Si lo descuidas **~2–3 días** enferma; si pasa **~5–6 días** sin ningún cuidado, se despide y queda guardado en el **Álbum de Mascotas** con sello de **calavera** (y si lo reinicias manualmente, con sello de **flecha circular**). Las mascotas bien cuidadas completan tranquilamente su vida natural entre los **21 y 24 días activos**, con **mensaje de despedida**, **sello de corona**, **bonus de 3 comidas** y **+1 Cupón de adopción** por **Cuidado perfecto** (sin enfermar nunca), conservando tu despensa y cupones para un huevo nuevo.

---

## Integración con Bookshelf (`AndyHazz/bookshelf.koplugin`)

Si también usas **Bookshelf**, KindlePet trae su propio módulo de repisa integrado:

1. **Con un toque:** Abre **KindlePet → ⚙️ Ajustes → Widgets → Mostrar en repisa de Bookshelf**.
2. **O añádelo manualmente:** En el editor de diseño de Bookshelf (`+` o pulsación larga en una repisa), abre el grupo **KindlePet** y colócalo donde quieras (funciona tanto en vista de **portadas** como apoyado en vista de **lomos**).
3. **Personalizar:** Mantén pulsado el icono en Bookshelf → **Module settings…** para elegir entre carcasa **Tamagotchi** o **Solo mascota**, y mostrar u ocultar su nombre.

---

## Integración con SimpleUI (`doctorhetfield-cmd/simpleui.koplugin`)

Si usas **SimpleUI**, KindlePet incluye una **tarjeta compacta de 1/3 de ancho** para tu pantalla de inicio (sprite a la izquierda; nombre e icono de estado a la derecha):

1. **Con un toque:** Abre **KindlePet → ⚙️ Ajustes → Widgets → Mostrar en SimpleUI**.
2. **O añádela manualmente:** En la configuración de módulos de SimpleUI (**Extras → KindlePet**), actívala y muévela a la fila que prefieras.
3. **Acceso directo:** Toca la tarjeta para abrir KindlePet y al cerrar volverá a SimpleUI actualizando el estado de tu mascota al instante.

---

## Integración con ZenOS (`xZenLabs/zen-os`)

Si usas **ZenOS**, KindlePet añade un botón nativo en la **barra inferior (navbar)** con el **sprite actual de tu mascota** y su **nombre** (o *Huevo*):

1. **Con un toque:** Abre **KindlePet → ⚙️ Ajustes → Widgets → Mostrar en ZenOS**.
2. **Acceso directo:** Toca el botón de tu mascota en la barra inferior de ZenOS para abrir KindlePet (el sprite y el nombre se actualizan automáticamente al cambiar su estado; respeta el límite de 7 botones de ZenOS).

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
