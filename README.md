# 🕯️ Lamparina no Sertão

Demo 2 de um jogo de plataforma 2D side-scroll, feito na **Godot Engine 4.7**.

Numa noite escura no sertão, o jogador atravessa a fase com a luz de uma lamparina que se apaga aos poucos, enfrentando criaturas do folclore brasileiro e usando armas improvisadas.

**Autor:** Diego Silva

## ▶️ Jogar no navegador

👉 https://dieguinhu.itch.io/jogo-demo-2

## 🎮 Controles

| Ação | Teclas |
|---|---|
| Andar | A / D ou setas |
| Pular | W, Espaço ou seta para cima |
| Atacar | X, Z ou J |
| Trocar de arma | Q ou teclas 1 a 4 |

## 🕹️ Como jogar

- Chegue ao final da fase (extremidade direita) para vencer.
- Você começa com **5 de vida**. Perde vida ao tocar em inimigos, cair em buracos ou ficar no escuro por muito tempo.
- A **luz da lamparina diminui com o tempo**. Pegue **óleo** para recarregá-la. Sem nenhuma luz por 6 segundos, você perde 1 de vida.
- **Rapadura** recupera 1 de vida. Derrotar inimigos dá pontos e pode soltar itens.

### Armas

| # | Arma | Descrição |
|---|---|---|
| 1 | Lamparina | Golpe curto, dano 1, uso ilimitado (arma inicial) |
| 2 | Peixeira | Alcance maior, dano 2, uso ilimitado |
| 3 | Baladeira | Lança pedras em linha reta, dano 1, 10 pedras por coleta |
| 4 | Garrafa de querosene | Arremessada em arco, explode em área, dano 2, 3 garrafas por coleta |

### Inimigos

| Inimigo | Característica | Pontos |
|---|---|---|
| Cabra | Patrulha o chão, vida 2 | 50 |
| Caipora | Vermelha, rápida e frágil (vida 1) | 80 |
| Mula sem cabeça | Grande, lenta e resistente (vida 4), causa 2 de dano | 150 |

## 🧩 Requisitos técnicos aplicados

- **Cenário:** `TileMapLayer` com `TileSet` próprio, colisão de física e **AutoTile (Terrains)**. As plataformas são geradas de forma procedural a cada partida.
- **Jogador:** `CharacterBody2D` movido por `velocity`, com animações de andar, pular e atacar, além de **Hitbox** e **Hurtbox**.
- **Inimigos:** cena externa (`inimigo.tscn`), animada, que se move, causa e sofre dano.
- **Itens:** animados, com bônus de pontos, vida, luz ou armas.
- **Câmera:** `Camera2D` que segue o jogador dentro dos limites da fase.
- **Interface:** `CanvasLayer` com vida, pontos, barra de luz e espaços de arma com munição.
- **Instanciação:** as cenas `Inimigo`, `Coletavel` e `Projetil` são transformadas em classe (`class_name`) e instanciadas várias vezes.
- **Iluminação:** `CanvasModulate` escurece a fase e `PointLight2D` cria a luz do jogador, dos itens e das explosões.

## 📁 Estrutura do projeto

Todos os arquivos ficam na raiz do repositório:

| Arquivo | Função |
|---|---|
| `project.godot` | Configuração do projeto |
| `main.tscn` / `main.gd` | Fase, geração do cenário, inimigos e itens |
| `jogador.tscn` / `jogador.gd` | Personagem, ataques, luz e inventário de armas |
| `inimigo.tscn` / `inimigo.gd` | Inimigos e suas variantes |
| `coletavel.tscn` / `coletavel.gd` | Itens e armas coletáveis |
| `projetil.tscn` / `projetil.gd` | Pedra da baladeira e garrafa de querosene |
| `armas.gd` | Catálogo de armas e ícones desenhados por código |
| `hud.tscn` / `hud.gd` | Interface do jogador |
| `fim.tscn` / `fim.gd` | Tela de Game Over / vitória, com nome e créditos |
| `ceu.gd` | Céu com lua e estrelas |
| `estado.gd`, `sprites.gd` | Dados compartilhados e criação de animações |
| `tileset.tres`, `*.png` | TileSet e sprites |

## 🛠️ Como abrir e rodar

1. Instale a **Godot 4.7** ou mais nova (versão padrão, não precisa da .NET): https://godotengine.org/download
2. Baixe ou clone este repositório.
3. Abra a Godot, clique em **Importar** e escolha o arquivo `project.godot`.
4. Aperte **F5** para jogar.

## 📚 Contexto

Projeto da disciplina de desenvolvimento de jogos, Demo 2: demonstração de uma fase de jogo de plataforma 2D desenhada com tilemap, com vida, pontuação, inimigos móveis, tela de Game Over e elemento instanciado múltiplas vezes.
