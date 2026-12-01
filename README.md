# Cartas de Animais — Laboratório de Mecânicas e Balanceamento

![Status](https://img.shields.io/badge/status-pr%C3%A9--alpha%20(prot%C3%B3tipo)-orange)
![Engine](https://img.shields.io/badge/engine-GameMaker-1f6feb)
![Plataforma](https://img.shields.io/badge/plataforma-Windows-lightgrey)
![Modos](https://img.shields.io/badge/modos-CPU%20%7C%20online%20(IP)-success)

Protótipo jogável de um jogo de cartas por turnos com animais, terrenos e habitats, inspirado em jogos de cartas como *Inscryption*.

> [!IMPORTANT]
> **Este repositório é um laboratório, não o jogo final.**
>
> Nesta fase, o objetivo é **desenvolver e testar as mecânicas e o balanceamento**: regras, números, ritmo das partidas e a interação entre animais e terrenos, validados em partidas com amigos.
>
> Para iterar rápido, boa parte do código, da arte e dos textos deste protótipo foi feita **com auxílio de IA**. **Quase nada daqui vai estar no projeto final**: o jogo será **refeito do zero, sem IA**, com código, arte e design próprios.
>
> O que segue para a versão final são as **ideias**: regras que funcionaram, valores de balanceamento e o que os playtests ensinaram.

---

## Sumário

- [Sobre o jogo](#sobre-o-jogo)
- [Regras atuais](#regras-atuais)
- [Animais](#animais)
- [Terrenos](#terrenos)
- [Modos de jogo](#modos-de-jogo)
- [Como rodar](#como-rodar)
- [Controles](#controles)
- [Playtests e logs de balanceamento](#playtests-e-logs-de-balanceamento)
- [Estrutura do projeto](#estrutura-do-projeto)
- [Roadmap](#roadmap)
- [Créditos e licença](#créditos-e-licença)

---

## Sobre o jogo

Cada jogador tem um animal em campo e três espaços de apoio, onde aparecem ovos, pintinhos, insetos e filhotes. Cada animal tem **mais de uma ação**, e o jogador escolhe uma por turno. Os animais ficam muito mais fortes quando estão **no seu habitat**, o terreno que o próprio jogador monta do seu lado da mesa.

## Regras atuais

> As regras abaixo mudam com frequência: é exatamente isso que este protótipo testa.

| Regra | Como está hoje |
|---|---|
| **Vitória** | Derrotar **5 animais** do adversário. |
| **Baralho** | 18 cartas por jogador: **2 de cada animal** (12) + **6 peças de terreno** (3 da Fazenda, 3 do Pântano). |
| **Mão** | Começa com 3 cartas. Sem limite de mão (em teste). Mais de 6 cartas se empilham na tela. |
| **Compra** | **Obrigatória**: 1 carta por rodada, clicando no baralho, antes de agir. Sem animal na mão, compra até vir um. |
| **Início** | Rodada de posicionamento: os dois colocam um animal em campo e ninguém age. O animal do adversário só é revelado depois que você escolhe o seu. Em seguida, **cara ou coroa** define quem começa. |
| **Itens** | 1 item por turno (Balde de Leite ou montar terreno). Não gasta a ação. |
| **Terrenos** | Cada jogador tem **o seu slot de terreno** e só buffa os próprios animais. Juntar as 3 peças de um terreno na mão permite montá-lo. Ao trocar de terreno, as peças do antigo voltam para o meio do baralho. |

## Animais

### Fazenda (tema: **fartura**)

| Animal | Ações | No habitat |
|---|---|---|
| **Galinha** | **Bicada**: 1 de dano (+1 por pintinho). **Botar ovo**: com vida cheia, custa 1 HP; o ovo choca e vira pintinho. | Botar ovo não custa HP. |
| **Porco** | **Investida**: 1 de dano. **Rolar na lama**: +1 escudo (máx. 3). **Fuçar trufa**: 25/50/100% de chance com 1/2/3 escudos; acertou, causa 5 de dano. | Atacar dá +1 escudo (no máximo a cada 2 turnos). |
| **Vaca** | **Pastar**: +1 HP e fica alimentada. Alimentada, escolhe **uma**: **Chifrada** (2 de dano) **ou** **Dar leite** (gera um Balde de Leite). Depois precisa pastar de novo. | — |

### Pântano (tema: **exército**)

| Animal | Ações | No habitat |
|---|---|---|
| **Sapo** | **Linguada**: 1 de dano. **Coaxar**: chama uma mosca ou uma libélula. **Comer** (grátis): mosca +1 HP, libélula +1 de dano. Moscas e libélulas formam um enxame que ataca. | Mergulha no brejo depois de agir (não pode ser atacado). |
| **Cobra** | **Bote**: envenena (1 de dano por 2 turnos). **Esconder-se**: fica imune; o próximo Bote vira emboscada (+1 de dano). | Só pode se esconder no Pântano. |
| **Sanguessuga** | **Mordida**: o HP que tirar volta para ela (acima do máximo vira sobrevida; com 2 de sobrevida ela explode: 6 de dano). **Dar à luz**: gasta 1 de vida e cria um filhote, que funciona como bolsa de sangue. **Sugar filhotes**: com 3 filhotes, suga todos e explode. Com 3 filhotes e sobrevida, eles atacam (2 de dano cada). | A Mordida suga toda vez (fora dele, 1 vez a cada 2 turnos). |

## Terrenos

| Terreno | Peças | Buff fixo (para todos os animais do habitat) |
|---|---|---|
| **Fazenda** | Plantação, Celeiro, Chiqueiro | +1 HP no início de cada turno. Com a Fazenda, o Balde de Leite também dá +1 de dano no próximo ataque. |
| **Pântano** | Brejo, Árvores, Mata | +1 de dano nos ataques com 2 ou mais criaturas no apoio (força do bando). |

Cada animal também tem uma **passiva extra** que só funciona no próprio habitat (coluna "No habitat" das tabelas acima).

## Modos de jogo

- **Contra a CPU**: três dificuldades.
  - **Fácil**: ações quase aleatórias.
  - **Normal**: regras simples por animal.
  - **Difícil**: escolhe o animal certo para o confronto, mira melhor e usa terreno e leite na hora certa.
- **Online (1x1)**: um jogador hospeda a sala e o outro entra pelo IP (TCP, porta **6510**).
  - Na mesma rede, use o IPv4 que aparece no `ipconfig`.
  - Pela internet, use uma VPN como Radmin VPN, ZeroTier ou Tailscale.
  - Para testar sozinho, abra o jogo duas vezes e entre em `127.0.0.1`.

## Como rodar

1. Instale o [GameMaker](https://gamemaker.io/) (o projeto está na versão 2026.1 da IDE).
2. Clone o repositório:
   ```bash
   git clone https://github.com/Hayasem/card_animals_balancing.git
   ```
3. Abra o arquivo `prototipoCartas.yyp` no GameMaker.
4. Rode com **F5** (alvo: Windows).

O jogo foi feito para **1920x1080** e abre em tela cheia.

## Controles

| Ação | Controle |
|---|---|
| Jogar cartas, escolher ações e alvos | Mouse (clique esquerdo) |
| Cancelar a escolha de alvo | Clique direito |
| Olhar a mão de perto | Levar o mouse para a parte de baixo da tela |
| Abrir/fechar o diário (histórico do turno) | **Tab** ou a aba "DIÁRIO" |
| Tela cheia / janela | **F11** |
| Colar/copiar IP no menu online | **Ctrl+V** / **Ctrl+C** |

## Playtests e logs de balanceamento

Cada partida gera um log com todas as ações e uma "foto" do tabuleiro no começo de cada turno (HP, escudos, veneno, mão, baralho e animais perdidos):

```
%LOCALAPPDATA%\prototipoCartas\logs\partida_<data>_<hora>_<modo>.txt
```

Esses logs são a base das decisões de balanceamento. Por exemplo: o nerf da Sanguessuga (que travava partidas no espelho), o nerf do Porco e da Vaca na Fazenda e a troca de terreno mais dinâmica.

## Estrutura do projeto

```
objects/
  obj_menu          menu inicial, dificuldade, hospedar/entrar na sala
  obj_jogo          regras, turnos, IA, multiplayer, layout e interface
  obj_rede          conexão TCP (anfitrião/convidado)
  obj_carta         objeto pai das cartas (desenho, animações, abas de ação)
  obj_galinha ...   um objeto por animal (valores e ações)
  obj_carta_terreno peças de terreno
  obj_leite         item Balde de Leite
  obj_ovo, obj_pintinho, obj_inseto, obj_filhote   criaturas do apoio
sprites/            pixel art (mesa, feltro, cartas, ícones, terrenos)
rooms/rm_jogo       sala única (1920x1080)
```

## Roadmap

**Fase atual: mecânicas e balanceamento (pré-alpha)**

- [x] Partida completa contra a CPU, com 3 dificuldades
- [x] Multiplayer online por IP
- [x] 6 animais e 2 terrenos (Fazenda e Pântano)
- [x] Terrenos por jogador, montados com 3 peças
- [x] Logs de partida para análise de balanceamento
- [ ] 3º terreno e seus animais
- [ ] Fechar as regras principais (daqui em diante, ajustar só números)
- [ ] Tela de regras / tutorial

**Próxima fase: o jogo de verdade**

- [ ] Recomeçar do zero, **sem IA**: código, arte, sons e textos próprios, usando como base as regras e os números validados aqui.

## Créditos e licença

Ideia, game design e playtests: **Hayasem**, com a ajuda dos amigos que testaram as partidas.

Este é um protótipo de estudo. Não há licença de uso aberta: **todos os direitos reservados**.
