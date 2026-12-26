# FPS Arena — Godot 4

Projeto FPS 3D em evolução, inspirado em jogos táticos de arena.

## Como abrir
1. Instale o Godot 4.
2. Baixe ou clone este repositório.
3. No Godot, escolha **Importar** e selecione a pasta que contém `project.godot`.
4. Pressione **F6** ou **F5** para executar.

## Lobby e personalização
- Lobby inicial com visual tático escuro.
- Prévia 3D do operador em plataforma iluminada e rotação lenta.
- Quatro skins selecionáveis.
- Seleção de M4A1, AK-47 e pistola no menu.
- Skin e arma selecionadas ficam guardadas para integração com o gameplay.
- Botão Jogar abre a arena de combate.
- Loja demonstrativa; compras reais ainda não estão habilitadas.

## O que já está implementado
- Arena 3D básica.
- Jogador em primeira pessoa com câmera.
- Movimentação e pulo.
- Disparo por raycast.
- Alvos de treino destrutíveis.
- Três soldados inimigos construídos com malhas 3D nativas.
- IA inicial: os soldados detectam, perseguem e atacam o jogador.
- Vida do jogador e dos inimigos.

## Controles atuais
- **WASD** ou setas: movimentar.
- **Mouse**: olhar.
- **Clique esquerdo**: atirar.
- **Espaço**: pular.
- **Esc**: liberar o mouse.

## Controles no Android (toque)
- **Lado esquerdo**: arraste o dedo para movimentar (joystick virtual).
- **Lado direito**: arraste para olhar ao redor.
- **Toque rápido no lado direito**: atirar.
- **Toque na faixa inferior direita**: pular.

## Próximas etapas
- Melhorias na interface de toque e feedback visual para Android.
- Modelos 3D e animações mais detalhados.
- Armas, recarga, sons e efeitos.
- Obstáculos, cobertura e mapas.
- Rodadas, equipes e multiplayer.

## Desenvolvimento assistido por IA
A skill local em `.github/skills/godot-fps-development/SKILL.md` descreve padrões e prioridades para agentes que trabalhem neste projeto.
