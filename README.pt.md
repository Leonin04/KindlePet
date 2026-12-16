<div align="center">

# KindlePet

**Um mascote virtual estilo Tamagotchi e-ink para KOReader (Preto e Branco + Cores automáticas) — movido pela sua leitura diária.**

[Español](README.es.md) • [English](README.md) • [Français](README.fr.md) • [Italiano](README.it.md) • **Português**

<img src="docs/screenshots/pet_screen.png" alt="Ecrã principal do KindlePet" width="320" />

</div>

---

## O que é o KindlePet?

O **KindlePet** transforma o seu Kindle, Kobo ou qualquer leitor com KOReader num companheiro virtual e-ink. Leia um pouco todos os dias para ganhar comida para o seu mascote, mantenha-o limpo, brinque com ele e veja-o crescer de um ovo até adulto — sem interromper a leitura.

### Funcionalidades principais

- **Ler dá comida e desafios extra:** Defina uma meta diária (por defeito **30 min/dia**). Ao atingi-la enquanto lê, aparece discretamente um pequeno aviso no canto inferior esquerdo com o **mascote a sorrir**, oferecendo **1–3 comidas aleatórias** (mais bónus a cada **3 dias de série**) e desbloqueando um **desafio extra diário aleatório** (15, 20 ou 25 min) por baixo da barra principal.
- **10 animais adoráveis ao acaso:** Choque o ovo para descobrir um **Cão, Gato, Galinha, Rã, Axolote, Esquilo, Dragão, Coruja, Cobra ou Hamster** — cada um com 3 fases (**Bebé → Jovem → Adulto**) e ícone de progresso de evolução no canto superior esquerdo.
- **Modo de Cores automático + Preto e Branco:** Nítido em ecrãs monocromáticos e com paleta pastel suave automática em leitores a cores (Kobo Clara Colour, Kindle Colorsoft, etc.), configurável em **Definições gerais**.
- **Interface tátil com percentagens exatas:** Por baixo do mascote existem 3 círculos grandes com as **percentagens exatas** e ações rápidas: toque no **mascote** para dar carinho, **garfo e faca** para abrir a despensa, **sabonete** para limpar e **cara sorridente** para jogar.
- **Despensa visual (8 itens):** Ilustrações PNG para **Maçã, Onigiri, Hambúrguer, Ramen, Gelado, Bolo, Chá verde** e o especial **Doce dourado** (recupera uma série de leitura perdida sem alterar fome nem ânimo).
- **2 Minijogos + Esperas:** Toque na **Cara sorridente** para abrir **Copos** (1 h), **Pedra, Papel, Tesoura** apenas com ícones (1 h) e **Carinho** (30 min). O reinício manual de um mascote vivo tem espera de 24 h.
- **5 Idiomas:** Tradução completa em **Português, Español, English, Français e Italiano**.
- **Integração Bookshelf e SimpleUI:** Compatível nativamente com [`AndyHazz/bookshelf.koplugin`](https://github.com/AndyHazz/bookshelf.koplugin) e [`simpleui.koplugin`](https://github.com/doctorhetfield-cmd/simpleui.koplugin).
- **Atualizações seguras:** Os seus dados ficam na pasta `settings/` do KOReader e nunca se perdem ao atualizar.

---

## Capturas de ecrã

<div align="center">

| Ecrã principal e medidores | Despensa visual |
| :---: | :---: |
| <img src="docs/screenshots/pet_screen.png" alt="Ecrã principal" width="280" /> | <img src="docs/screenshots/food_pantry.png" alt="Despensa" width="280" /> |

| Minijogo dos copos e aviso de meta |
| :---: |
| <img src="docs/screenshots/minigame_and_popup.png" alt="Minijogo e popup" width="580" /> |

| Modo Cores, menu de jogos e Pedra-Papel-Tesoura |
| :---: |
| <img src="docs/screenshots/color_and_rps.png" alt="Modo cores e Pedra Papel Tesoura" width="580" /> |

| Animais e widget Bookshelf |
| :---: |
| <img src="docs/screenshots/animals_and_bookshelf.png" alt="Animais e Bookshelf" width="580" /> |

</div>

---

## Instalação

### Opção 1: KOReader App Store (Recomendado)

1. Abra **Ferramentas → App Store → Plugins** no KOReader.
2. Procure **KindlePet** *(se ainda não aparecer, toque em **⚙️ → Force full refresh**)*.
3. Toque em **Instalar** e reinicie o KOReader.

### Opção 2: Instalação manual por USB

1. Transfira o último `kindlepet.koplugin.zip` em [Releases](https://github.com/Leonin04/KindlePet/releases).
2. Extraia a pasta `kindlepet.koplugin`.
3. Copie-a para a pasta `plugins/` do KOReader:
   - **Kindle:** `/mnt/us/koreader/plugins/kindlepet.koplugin`
   - **Kobo:** `.adds/koreader/plugins/kindlepet.koplugin`
   - **Android:** `/sdcard/koreader/plugins/kindlepet.koplugin`
   - **PocketBook:** `applications/koreader/plugins/kindlepet.koplugin`
   - **Linux / macOS:** `~/.config/koreader/plugins/kindlepet.koplugin`
4. Reinicie o KOReader.

---

## Como abrir e jogar

- **Menu:** Menu superior → **Ferramentas** → **KindlePet**.
- **Gesto rápido:** Em **Definições → Gestos e toques** associe **KindlePet** (*Geral*) a um canto ou deslize.
- **Guia na aplicação:** No KindlePet toque na engrenagem (⚙️) → **Instruções / Como jogar**.

### Controlos e ritmo diário

| Ação | Como fazer | Efeito |
| :--- | :--- | :--- |
| **Chocar ovo** | Toque em **Chocar e dar nome** (ou no ovo) | Dá um nome e nasce 1 de 10 animais ao acaso |
| **Fazer carinho** | Toque diretamente no mascote | Aumenta o ânimo (30 min de espera) |
| **Alimentar** | Toque no círculo **Garfo e faca** | Abre a despensa com comidas ganhas a ler |
| **Limpar** | Toque no círculo **Sabonete** | Limpa a sujidade e restaura a higiene |
| **Jogar e carinho** | Toque no círculo **Cara sorridente** | Menu *Copos* (1 h), *Pedra, Papel, Tesoura* (1 h) e *Carinho* (30 min) |
| **Evolução** | Toque na **seta no canto superior esquerdo** | Mostra os dias e minutos de leitura em falta para evoluir |

- **Ritmo de leitura:** **1–2 cuidados por dia** mantêm o mascote feliz; sem cuidados durante **~2–3 dias** adoece e após **~5–6 dias** passa para o **Histórico** (relógio no topo direito).

---

## Integração com Bookshelf e SimpleUI

- **Bookshelf (`AndyHazz/bookshelf.koplugin`):** Ative **⚙️ Definições → Mostrar na estante do Bookshelf** (ou adicione o grupo **KindlePet** no editor). Suporta estilo *Tamagotchi* ou *Só mascote*.
- **SimpleUI (`doctorhetfield-cmd/simpleui.koplugin`):** Ative **⚙️ Definições → Mostrar no SimpleUI** para colocar um **cartão compacto de 1/3** no ecrã inicial (sprite à esquerda, nome e ícone de estado à direita). Toque para abrir o KindlePet.

---

## Contribuir e testes locais

Consulte [CONTRIBUTING.md](CONTRIBUTING.md) para detalhes de arquitetura, geração de sprites e testes locais.
