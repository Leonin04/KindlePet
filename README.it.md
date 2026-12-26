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

- **Leggere ti premia con cibo e sfide extra:** Scegli il tuo obiettivo quotidiano alla schiusa dell'uovo (predefinito **30 min/giorno**, bloccato per tutta la vita di quell'animale fino al prossimo uovo). Quando lo raggiungi leggendo, appare un piccolo avviso sorridente in basso a sinistra con **1–3 cibi casuali** (più premi extra ogni **3 giorni di serie**) e si sblocca una **sfida extra giornaliera** (15, 20 o 25 min) sotto la barra principale.
- **Missione uovo da 15 minuti:** Leggi **15 minuti** per schiudere l'uovo! Completata la missione, aprendo KindlePet scegli il nome, imposti l'obiettivo giornaliero e lo vedi nascere.
- **16 animali adottabili:** Scopri **Cane, Gatto, Gallina, Rana, Axolotl, Scoiattolo, Drago, Gufo, Serpente, Criceto, Gambero, Aragosta, Pony, Coniglio, Leone o Renna** — ciascuno con 3 fasi (**Cucciolo → Giovane → Adulto**).
- **Buoni adozione:** Ottieni un **Buono adozione** garantito ogni **7 giorni di serie**, con la **Cura perfetta** (vita naturale completa senza mai ammalarsi) o con il **2% di probabilità** giornaliera, con finestra dedicata. Alla schiusa puoi usare 1 buono per scegliere qualsiasi delle 16 specie da un selettore visivo paginato (`▲`/`▼`).
- **Evoluzione visiva e Modalità Vacanza (48 h):** Tocca la freccia in alto a sinistra per la **silhouette** dello stadio successivo con barre di progresso. Fai una pausa? Tocca l'icona **isola con ombrellone** per congelare fame, igiene, umore e **invecchiamento naturale** per **2 giorni (48 h)**.
- **Modalità Colori automatica & Bianco e Nero:** Nitido sugli schermi monocromi e automaticamente in colori pastello su dispositivi e-ink a colori (Kobo Clara Colour, Kindle Colorsoft, ecc.), regolabile in **Impostazioni generali**.
- **Interfaccia touch unificata con percentuali esatte:** Sotto il tuo animale ci sono 3 cerchi grandi con le **percentuali esatte**: tocca l'**animale** per accarezzarlo (con saluti dinamici), l'**icona di stato** in alto a destra del riquadro (stellina, teschio o fame) per leggerne il significato sotto, **forchetta e coltello** per la **dispensa paginata**, **saponetta** per pulire e **faccina felice** per il menu giochi.
- **Dispensa visiva paginata (8 oggetti):** Icone PNG per **Mela, Onigiri, Hamburger, Ramen, Gelato, Torta, Tè verde** e la rara **Caramella dorata** (recupera una serie persa) in pagine 2×2.
- **Album degli Animali e Cronologia:** Tocca il **libro** in alto per l'elenco paginato di tutti i tuoi animali con **scheda dettagliata** e **timbri stile passaporto** a destra di ogni riga (**corona** per una vita piena e felice, **teschio** per trascuratezza e **freccia circolare** per riavvio manuale) o l'**orologio** per le azioni recenti.
- **Ciclo di vita naturale e Addio:** Ogni animale adulto completa serenamente la sua vita naturale tra i **21 e 24 giorni attivi** (in pausa durante la **Modalità Vacanza**), mostrando un **messaggio d'addio**, assegnando il **timbro corona** nell'Album, un **bonus di 3 cibi** in dispensa e il premio **Cura perfetta** (**+1 Buono adozione** se non si è mai ammalato).
- **2 Minigiochi + Tempi di attesa:** Tocca il cerchio **Faccina felice** per aprire **Bicchieri** (1 h), **Sasso, Carta, Forbici** con sole icone (1 h) e **Accarezza** (30 min). Il riavvio manuale di un animale vivo ha un'attesa di 24 ore.
- **5 Lingue:** Disponibile in **Italiano, Español, English, Français e Português**.
- **Integrazione Bookshelf, SimpleUI e ZenOS:** Compatibile nativamente con [`AndyHazz/bookshelf.koplugin`](https://github.com/AndyHazz/bookshelf.koplugin), [`simpleui.koplugin`](https://github.com/doctorhetfield-cmd/simpleui.koplugin) e la barra inferiore di [`xZenLabs/zen-os`](https://github.com/xZenLabs/zen-os) (sprite e nome dal vivo), gestibili in **Impostazioni → Widget**.
- **Aggiornamenti sicuri:** Tutti i dati (animale, buoni, dispensa e album) restano nella cartella `settings/` di KOReader e non vanno mai persi aggiornando il plugin.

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

| 16 animali e widget Bookshelf / SimpleUI |
| :---: |
| <img src="docs/screenshots/animals_and_bookshelf.png" alt="16 animali, Bookshelf, SimpleUI e ZenOS" width="580" /> |

| Novità v1.5: 4 nuove specie, timbri passaporto, menu Widget (ZenOS) e icone cliccabili |
| :---: |
| <img src="docs/screenshots/v15_features.png" alt="Novità v1.5: 4 nuove specie, timbri passaporto, menu Widget con ZenOS e icone cliccabili" width="580" /> |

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
| **Schiudi uovo** | Leggi **15 minuti** | Completa la missione dell'uovo per dare un nome, scegliere l'obiettivo giornaliero e adottare 1 di 16 animali (o scegliere con un Buono) |
| **Accarezza** | Tocca direttamente l'animale | Aumenta l'umore (30 min di attesa) |
| **Dai da mangiare** | Tocca il cerchio **Forchetta e coltello** | Apre la dispensa paginata con i cibi guadagnati leggendo |
| **Pulisci** | Tocca il cerchio **Saponetta** | Pulisce lo sporco e ripristina l'igiene |
| **Gioca e coccole** | Tocca il cerchio **Faccina felice** | Menu *Bicchieri* (1 h), *Sasso, Carta, Forbici* (1 h) e *Accarezza* (30 min) |
| **Evoluzione** | Tocca la **freccia in alto a sinistra** | Silhouette dello stadio successivo con giorni e minuti mancanti |
| **Vacanza (48 h)** | Tocca l'**isola con ombrellone** in alto | Congela fame, igiene, umore e invecchiamento per 2 giorni |
| **Album e Cronologia** | Tocca il **libro** o l'**orologio** in alto | Schede dei tuoi animali o cronologia delle azioni |

- **Ritmo di lettura:** Con **1–2 cure al giorno** (o la **Modalità Vacanza 48 h**) il tuo compagno cresce felice; trascurandolo **~2–3 giorni** si ammala e dopo **~5–6 giorni** resta nell'**Album** con **timbro teschio** (o **freccia circolare** se riavviato manualmente). Gli animali ben curati completano serenamente la vita naturale a **21–24 giorni attivi** con **messaggio d'addio**, **timbro corona**, **bonus di 3 cibi** e **+1 Buono adozione** per **Cura perfetta** (mai ammalato), conservando dispensa e buoni.

---

## Integrazione con Bookshelf, SimpleUI e ZenOS

- **Bookshelf (`AndyHazz/bookshelf.koplugin`):** Attiva **⚙️ Impostazioni → Widget → Mostra su scaffale Bookshelf** (o aggiungi il gruppo **KindlePet** dall'editor). Puoi scegliere stile *Tamagotchi* o *Solo compagno* e se mostrare il nome.
- **SimpleUI (`doctorhetfield-cmd/simpleui.koplugin`):** Attiva **⚙️ Impostazioni → Widget → Mostra su SimpleUI** per aggiungere una **tessera compatta da 1/3** nella schermata iniziale (sprite a sinistra, nome e icona di stato a destra). Toccala per aprire KindlePet.
- **ZenOS (`xZenLabs/zen-os`):** Attiva **⚙️ Impostazioni → Widget → Mostra su ZenOS** per aggiungere un pulsante nativo nella **barra inferiore** con sprite e nome dal vivo (toccalo per aprire KindlePet; rispetta il limite di 7 pulsanti).

---

## Contribuire e sviluppo locale

Consulta [CONTRIBUTING.md](CONTRIBUTING.md) per l'architettura, la creazione di sprite, i test locali e la preparazione delle release.
