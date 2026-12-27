# FPS Arena — Godot 4

Jogo de tiro competitivo em primeira pessoa, em desenvolvimento para Android e PC. A direção visual é de pessoas comuns em partidas de habilidade, sem estética militar, guerra ou grandes cidades.

## Direção do jogo
- FPS competitivo com partidas entre jogadores.
- Personagens civis, roupas casuais e personalização visual.
- Mapas variados em ambientes abertos: campo, fazenda, floresta, ilha e construções isoladas.
- Combate e armas fazem parte do gameplay, mas sem soldados, uniformes militares ou cenário de guerra.
- Lobby, skins e loja fazem parte da experiência planejada.

## Abrir o projeto
1. Baixe e extraia o ZIP.
2. No Godot 4, importe a pasta que contém `project.godot`.
3. Execute com F5.

## Estado atual
- Base FPS em primeira pessoa com movimentação, pulo, mira e disparo.
- Controles de toque para Android.
- HUD com vida, pontuação, munição e botões.
- Mapa rural procedural em evolução: terreno 3D subdividido com relevo suave e colisão, variação de cor por vértice, grama e arbustos instanciados, estrada de terra sinuosa, árvores, pedras, abrigo de fazenda, cercas e fardos de feno.
- Inimigos de teste com visual civil provisório; o gerador Ara 3D está preparado para criar um modelo humano rigado.
- O gerador Ara 3D usa o preset The Adventurer e animações de idle, walk, run e jump. O arquivo GLB é produzido como artifact do GitHub Actions, não é automaticamente instalado na cena.
- Lobby, skins e loja ainda são demonstrativos.
- Ainda não existe multiplayer, matchmaking, contas ou servidores.

## Controles
### PC
- WASD ou setas: mover.
- Mouse: olhar.
- Clique esquerdo: disparar.
- R: recarregar.
- Espaço: pular.
- Esc: liberar o mouse.

### Android
- Arrastar no lado esquerdo: mover.
- Arrastar no lado direito: olhar.
- Botões na tela: disparar, recarregar e pular.

## Limitações e próximos passos
1. Testar o terreno e os scripts no Godot 4 no Android; ajustar desempenho e colisões.
2. Gerar e integrar modelos civis 3D com roupas casuais e animações.
3. Criar braços/mãos em primeira pessoa e animações de arma e recarga.
4. Adicionar áudio de passos, disparos, recarga, ambiente e interface.
5. Integrar modelos GLB/GLTF licenciados (vegetação e rochas) e validar o Terrain3D v1.1.0 na versão exata do Godot/Android.
6. Desenvolver lobby, skins, loja e depois multiplayer.

O jogo ainda é um protótipo. As alterações recentes precisam ser verificadas no Godot; não há build Android validada nesta etapa.
