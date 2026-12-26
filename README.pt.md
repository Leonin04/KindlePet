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

- **Ler dá comida e desafios extra:** Escolha a sua meta diária quando o ovo choca (por defeito **30 min/dia**, bloqueada durante a vida desse mascote até ao próximo ovo). Ao atingi-la enquanto lê, aparece discretamente um pequeno aviso no canto inferior esquerdo com o **mascote a sorrir**, oferecendo **1–3 comidas aleatórias** (mais bónus a cada **3 dias de série**) e desbloqueando um **desafio extra diário aleatório** (15, 20 ou 25 min) por baixo da barra principal.
- **Missão de incubação de 15 minutos:** Leia **15 minutos** para chocar o ovo! Ao concluir a missão e abrir o KindlePet, escolhe o nome, define a meta diária e vê o nascimento.
- **16 animais adoráveis:** Descubra um **Cão, Gato, Galinha, Rã, Axolote, Esquilo, Dragão, Coruja, Cobra, Hamster, Camarão, Lagosta, Pónei, Coelho, Leão ou Rena** — cada um com 3 fases (**Bebé → Jovem → Adulto**).
- **Cupões de adoção:** Ganhe um **Cupão de adoção** garantido aos **7 dias de série**, por **Cuidado perfeito** (vida natural completa sem nunca adoecer) ou com **2% de probabilidade** diária, com janela explicativa dedicada. Ao nascer um ovo, use 1 cupão para escolher qualquer uma das 16 espécies num seletor visual paginado (`▲`/`▼`).
- **Evolução visual e Modo Férias (48 h):** Toque na seta no topo esquerdo para ver a **silhueta** da próxima fase com barras de progresso. Vai estar fora? Toque na **ilha com guarda-sol** no topo para congelar fome, higiene, ânimo e **envelhecimento natural** durante **2 dias (48 h)**.
- **Modo de Cores automático + Preto e Branco:** Nítido em ecrãs monocromáticos e com paleta pastel suave automática em leitores a cores (Kobo Clara Colour, Kindle Colorsoft, etc.), configurável em **Definições gerais**.
- **Interface tátil unificada com percentagens exatas:** Por baixo do mascote existem 3 círculos grandes com as **percentagens exatas**: toque no **mascote** para dar carinho (com saudações dinâmicas), no **ícone de estado** no canto superior direito do quadro (estrelinha, caveira ou fome) para ver o significado logo abaixo, **garfo e faca** para a **despensa paginada**, **sabonete** para limpar e **cara sorridente** para jogar.
- **Despensa visual paginada (8 itens):** Ilustrações PNG para **Maçã, Onigiri, Hambúrguer, Ramen, Gelado, Bolo, Chá verde** e o especial **Doce dourado** (recupera uma série perdida) em páginas 2×2.
- **Álbum de Mascotes e Histórico:** Toque no **livro** no topo para ver todos os seus mascotes com **ficha visual completa** e **carimbos estilo passaporte** à direita de cada linha (**coroa** por vida plena feliz, **caveira** por descuido e **seta circular** por reinício manual), ou no **relógio** para consultar o histórico paginado de ações.
- **Ciclo de vida natural e Despedida:** Cada mascote adulto completa tranquilamente o seu ciclo de vida entre os **21 e 24 dias ativos** (em pausa no **Modo Férias**), apresentando uma **mensagem de despedida**, atribuindo o **carimbo de coroa** no Álbum, um **bónus de 3 comidas** na despensa e o prémio **Cuidado perfeito** (**+1 Cupão de adoção** se nunca adoeceu).
- **2 Minijogos + Esperas:** Toque na **Cara sorridente** para abrir **Copos** (1 h), **Pedra, Papel, Tesoura** apenas com ícones (1 h) e **Carinho** (30 min). O reinício manual de um mascote vivo tem espera de 24 h.
- **5 Idiomas:** Tradução completa em **Português, Español, English, Français e Italiano**.
- **Integração Bookshelf, SimpleUI e ZenOS:** Compatível nativamente com [`AndyHazz/bookshelf.koplugin`](https://github.com/AndyHazz/bookshelf.koplugin), [`simpleui.koplugin`](https://github.com/doctorhetfield-cmd/simpleui.koplugin) e a barra inferior do [`xZenLabs/zen-os`](https://github.com/xZenLabs/zen-os) (sprite e nome em tempo real), configuráveis em **Definições → Widgets**.
- **Atualizações seguras:** Os seus dados (mascote, cupões, despensa e álbum) ficam na pasta `settings/` do KOReader e nunca se perdem ao atualizar.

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

| 16 animais e widgets Bookshelf / SimpleUI |
| :---: |
| <img src="docs/screenshots/animals_and_bookshelf.png" alt="16 animais, Bookshelf, SimpleUI e ZenOS" width="580" /> |

| Novidades v1.5: 4 novas espécies, carimbos de passaporte, menu Widgets (ZenOS) e ícones clicáveis |
| :---: |
| <img src="docs/screenshots/v15_features.png" alt="Novidades v1.5: 4 novas espécies, carimbos de passaporte, menu Widgets com ZenOS e ícones clicáveis" width="580" /> |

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
| **Chocar ovo** | Leia **15 minutos** | Conclui a missão do ovo para dar nome, definir a meta diária e adotar 1 de 16 animais (ou escolher com 1 Cupão) |
| **Fazer carinho** | Toque diretamente no mascote | Aumenta o ânimo (30 min de espera) |
| **Alimentar** | Toque no círculo **Garfo e faca** | Abre a despensa paginada com comidas ganhas a ler |
| **Limpar** | Toque no círculo **Sabonete** | Limpa a sujidade e restaura a higiene |
| **Jogar e carinho** | Toque no círculo **Cara sorridente** | Menu *Copos* (1 h), *Pedra, Papel, Tesoura* (1 h) e *Carinho* (30 min) |
| **Evolução** | Toque na **seta no canto superior esquerdo** | Silhueta da fase seguinte e dias/minutos em falta |
| **Modo Férias** | Toque na **ilha com guarda-sol** no topo | Congela fome, higiene, ânimo e envelhecimento durante 48 horas |
| **Álbum e Histórico** | Toque no **livro** ou no **relógio** no topo | Fichas dos seus mascotes ou histórico de ações |

- **Ritmo de leitura:** **1–2 cuidados por dia** (ou o **Modo Férias de 48 h**) mantêm o mascote feliz; sem cuidados durante **~2–3 dias** adoece e após **~5–6 dias** fica guardado no **Álbum** com **carimbo de caveira** (ou **seta circular** se reiniciado manualmente). Mascotes bem cuidados completam tranquilamente a vida natural entre os **21 e 24 dias ativos** com **mensagem de despedida**, **carimbo de coroa**, **bónus de 3 comidas** e **+1 Cupão de adoção** por **Cuidado perfeito** (nunca adoeceu), mantendo a despensa e cupões.

---

## Integração com Bookshelf, SimpleUI e ZenOS

- **Bookshelf (`AndyHazz/bookshelf.koplugin`):** Ative **⚙️ Definições → Widgets → Mostrar na estante do Bookshelf** (ou adicione o grupo **KindlePet** no editor). Suporta estilo *Tamagotchi* ou *Só mascote*.
- **SimpleUI (`doctorhetfield-cmd/simpleui.koplugin`):** Ative **⚙️ Definições → Widgets → Mostrar no SimpleUI** para colocar um **cartão compacto de 1/3** no ecrã inicial (sprite à esquerda, nome e ícone de estado à direita). Toque para abrir o KindlePet.
- **ZenOS (`xZenLabs/zen-os`):** Ative **⚙️ Definições → Widgets → Mostrar no ZenOS** para adicionar um botão nativo na **barra inferior** com sprite e nome em tempo real (toque para abrir o KindlePet; respeita o limite de 7 botões).

---

## Contribuir e testes locais

Consulte [CONTRIBUTING.md](CONTRIBUTING.md) para detalhes de arquitetura, geração de sprites e testes locais.
