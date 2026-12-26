# FRONTLINE ARENA — Godot 4

FPS tático em desenvolvimento, com foco em Android e PC. O projeto está em fase de protótipo jogável; não é um produto final nem multiplayer.

## Abrir o projeto
1. Baixe o ZIP deste repositório.
2. Extraia o arquivo.
3. No Godot 4, importe a pasta que contém `project.godot`.
4. Execute com F5.

## O que foi adicionado nesta etapa
- Arena industrial procedural com perímetro, corredores, contêineres, coberturas, tambores, sinalização e iluminação.
- Ambiente 3D com céu procedural, neblina leve, iluminação direcional e correção de cor.
- Rifle de primeira pessoa construído em malhas 3D, com recuo visual, clarão de disparo por luz e efeito visual de boca de fogo.
- Feedback de disparo aprimorado com recuo rápido da arma e clarão emissivo de curta duração, pensado para manter poucos efeitos no Android.
- Recarga pela tecla R.
- HUD tático com mira, vida, pontuação e munição.
- Botões de toque para disparar, recarregar e pular no Android.
- Controles de movimentação e câmera por toque mantidos.
- Skill de desenvolvimento do projeto em `.github/skills/godot-fps-development/SKILL.md`.

## Conteúdo existente
- Lobby com quatro skins selecionáveis e seleção demonstrativa de armas.
- Jogador em primeira pessoa, movimento, pulo e disparo por raycast.
- Alvos destrutíveis e três inimigos com IA simples de detectar, perseguir e atacar.
- Vida do jogador e dos inimigos.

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
- Botão DISPARAR: atirar.
- Botão RECARREGAR: recarregar.
- Botão PULAR: pular.

## Limitações conhecidas
- Modelos de personagens e rifle ainda são provisórios e construídos com primitivas.
- Não há animações completas de mãos, recarga ou locomoção.
- Não há áudio final de armas, passos ou ambiente.
- IA ainda não usa navegação e pode não contornar toda a cobertura.
- A loja e as skins do lobby são demonstrativas.
- Não há multiplayer, matchmaking, contas ou servidores.
- Ainda precisa ser aberto e testado no Godot após as últimas alterações; não há build Android validada nesta etapa.

## Próximas prioridades
1. Testar e corrigir a cena no Godot 4 Android.
2. Substituir os modelos provisórios por assets 3D CC0 de qualidade e registrar as licenças.
3. Implementar animações de arma, mãos, recarga, corrida e impacto.
4. Adicionar áudio, partículas e feedback de dano.
5. Melhorar navegação e comportamento dos inimigos.
6. Criar modos, rodadas e multiplayer somente depois de estabilizar a base single-player.

## Licenças
O código deste repositório é independente dos assets externos. Nenhum pacote externo foi incorporado nesta etapa. Assets futuros devem ter a origem e a licença registradas antes de serem adicionados.
