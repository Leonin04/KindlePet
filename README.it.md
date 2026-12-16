<div align="center">

# KindlePet

**Un animale virtuale Tamagotchi e-ink per KOReader (Bianco e Nero + Colori automatici) — alimentato dalla tua lettura quotidiana.**

[Español](README.es.md) • [English](README.md) • [Français](README.fr.md) • **Italiano** • [Português](README.pt.md)

<img src="docs/screenshots/pet_screen.png" alt="Schermata principale KindlePet" width="320" />

</div>

---

## Cos'è KindlePet?

**KindlePet** trasforma il tuo Kindle, Kobo o qualsiasi e-reader con KOReader in un compagno virtuale e-ink. Leggi un po' ogni giorno per guadagnare cibo per il tuo animale, tienilo pulito, gioca con lui e guardalo crescere da uovo ad adulto — senza interrompere la lettura.

### Caratteristiche principali

- **Leggere ti premia con cibo e sfide extra:** Imposta il tuo obiettivo quotidiano (predefinito **30 min/giorno**). Quando lo raggiungi leggendo, appare un piccolo avviso sorridente in basso a sinistra con **1–3 cibi casuali** (più premi extra ogni **3 giorni di serie**) e si sblocca una **sfida extra giornaliera** (15, 20 o 25 min) sotto la barra principale.
- **10 animali adottabili casuali:** Schiudi un uovo per scoprire **Cane, Gatto, Gallina, Rana, Axolotl, Scoiattolo, Drago, Gufo, Serpente o Criceto** — ciascuno con 3 fasi (**Cucciolo → Giovane → Adulto**) e icona del progresso evolutivo in alto a sinistra.
- **Modalità Colori automatica & Bianco e Nero:** Nitido sugli schermi monocromi e automaticamente in colori pastello su dispositivi e-ink a colori (Kobo Clara Colour, Kindle Colorsoft, ecc.), regolabile in **Impostazioni generali**.
- **Interfaccia touch con percentuali esatte:** Sotto il tuo animale ci sono 3 cerchi grandi con le **percentuali esatte** per le azioni rapide: tocca l'**animale** per accarezzarlo, **forchetta e coltello** per la dispensa, **saponetta** per pulire e **faccina felice** per il menu giochi.
- **Dispensa visiva (8 oggetti):** Icone PNG per **Mela, Onigiri, Hamburger, Ramen, Gelato, Torta, Tè verde** e la rara **Caramella dorata** (recupera una serie di lettura persa senza modificare fame o umore).
- **2 Minigiochi + Tempi di attesa:** Tocca il cerchio **Faccina felice** per aprire **Bicchieri** (1 h), **Sasso, Carta, Forbici** con sole icone (1 h) e **Accarezza** (30 min). Il riavvio manuale di un animale vivo ha un'attesa di 24 ore.
- **5 Lingue:** Disponibile in **Italiano, Español, English, Français e Português**.
- **Integrazione Bookshelf e SimpleUI:** Compatibile nativamente con [`AndyHazz/bookshelf.koplugin`](https://github.com/AndyHazz/bookshelf.koplugin) e [`simpleui.koplugin`](https://github.com/doctorhetfield-cmd/simpleui.koplugin).
- **Aggiornamenti sicuri:** Tutti i dati restano nella cartella `settings/` di KOReader e non vanno mai persi aggiornando il plugin.

---

## Screenshot

<div align="center">

| Schermata principale e indicatori | Dispensa visiva |
| :---: | :---: |
| <img src="docs/screenshots/pet_screen.png" alt="Schermata principale" width="280" /> | <img src="docs/screenshots/food_pantry.png" alt="Dispensa" width="280" /> |

| Minigioco dei bicchieri e avviso obiettivo |
| :---: |
| <img src="docs/screenshots/minigame_and_popup.png" alt="Minigioco e popup" width="580" /> |

| Modalità Colori, menu giochi e Sasso-Carta-Forbici |
| :---: |
| <img src="docs/screenshots/color_and_rps.png" alt="Modalità colori e Sasso Carta Forbici" width="580" /> |

| Animali e widget Bookshelf |
| :---: |
| <img src="docs/screenshots/animals_and_bookshelf.png" alt="Animali e Bookshelf" width="580" /> |

</div>

---

## Installazione

### Opzione 1: KOReader App Store (Consigliata)

1. Apri **Strumenti → App Store → Plugin** in KOReader.
2. Cerca **KindlePet** *(se non compare ancora, tocca **⚙️ → Force full refresh**)*.
3. Tocca **Installa** e riavvia KOReader.

### Opzione 2: Installazione manuale via USB

1. Scarica l'ultimo `kindlepet.koplugin.zip` dalle [Releases](https://github.com/Leonin04/KindlePet/releases).
2. Estrai la cartella `kindlepet.koplugin`.
3. Copiala nella cartella `plugins/` di KOReader:
   - **Kindle:** `/mnt/us/koreader/plugins/kindlepet.koplugin`
   - **Kobo:** `.adds/koreader/plugins/kindlepet.koplugin`
   - **Android:** `/sdcard/koreader/plugins/kindlepet.koplugin`
   - **PocketBook:** `applications/koreader/plugins/kindlepet.koplugin`
   - **Linux / macOS:** `~/.config/koreader/plugins/kindlepet.koplugin`
4. Riavvia KOReader.

---

## Come aprire e giocare

- **Menu:** Menu in alto → **Strumenti** → **KindlePet**.
- **Gesto rapido:** In **Impostazioni → Taps e gesti** assegna **KindlePet** (*Generale*) a un angolo o scorrimento.
- **Guida in-app:** In KindlePet tocca l'ingranaggio (⚙️) → **Istruzioni / Come giocare**.

### Controlli e ritmo quotidiano

| Azione | Come fare | Effetto |
| :--- | :--- | :--- |
| **Schiudi uovo** | Tocca **Schiudi e dai un nome** (o l'uovo) | Scegli un nome e adotta 1 di 10 animali casuali |
| **Accarezza** | Tocca direttamente l'animale | Aumenta l'umore (30 min di attesa) |
| **Dai da mangiare** | Tocca il cerchio **Forchetta e coltello** | Apre la dispensa con i cibi guadagnati leggendo |
| **Pulisci** | Tocca il cerchio **Saponetta** | Pulisce lo sporco e ripristina l'igiene |
| **Gioca e coccole** | Tocca il cerchio **Faccina felice** | Menu *Bicchieri* (1 h), *Sasso, Carta, Forbici* (1 h) e *Accarezza* (30 min) |
| **Evoluzione** | Tocca la **freccia in alto a sinistra** | Mostra giorni e minuti di lettura mancanti al prossimo stadio |

- **Ritmo di lettura:** Con **1–2 cure al giorno** il tuo compagno cresce felice; trascurandolo **~2–3 giorni** si ammala e dopo **~5–6 giorni** passa nella **Cronologia** (orologio in alto a destra).

---

## Integrazione con Bookshelf e SimpleUI

- **Bookshelf (`AndyHazz/bookshelf.koplugin`):** Attiva **⚙️ Impostazioni → Mostra su scaffale Bookshelf** (o aggiungi il gruppo **KindlePet** dall'editor). Puoi scegliere stile *Tamagotchi* o *Solo compagno* e se mostrare il nome.
- **SimpleUI (`doctorhetfield-cmd/simpleui.koplugin`):** Attiva **⚙️ Impostazioni → Mostra su SimpleUI** per aggiungere una **tessera compatta da 1/3** nella schermata iniziale (sprite a sinistra, nome e icona di stato a destra). Toccala per aprire KindlePet.

---

## Contribuire e sviluppo locale

Consulta [CONTRIBUTING.md](CONTRIBUTING.md) per l'architettura, la creazione di sprite, i test locali e la preparazione delle release.
