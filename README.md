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
- Terreno rural 3D com relevo e colisão, textura PBR 2K no solo, estrada de terra e vegetação instanciada mais densa.
- Árvores, arbustos, celeiro e abrigo de feno usam modelos GLB completos com materiais/texturas embutidos, licenciados CC0.
- Quatro modelos civis GLB estão disponíveis para prototipagem; a qualidade, orientação e animações ainda precisam de revisão visual e otimização.
- A arma de primeira pessoa ainda não atingiu o padrão visual desejado e permanece em revisão.
- Áudio importado: disparo, recarga e variações de passos; áudio ambiente ainda pendente.
- Lobby e seleção visual usam os modelos 3D importados, mas ainda precisam de refinamento visual e de animações de braços em primeira pessoa.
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
1. Validar a importação de todos os GLB e a inicialização da cena no Godot 4.8.
2. Ajustar escala, posicionamento, colisões e desempenho dos modelos no Android.
3. Criar braços/mãos em primeira pessoa e sincronizar idle, caminhada, disparo e recarga.
4. Adicionar som ambiente de campo/floresta e efeitos de interface.
5. Melhorar o mapa com mais detalhes naturais, rochas, troncos, cercas e pontos de cobertura.
6. Refinar lobby, skins, loja e, em etapa separada, desenvolver multiplayer.

O jogo continua em desenvolvimento. A validação automática de importação e scripts não substitui o teste visual no aparelho Android; não há multiplayer nem build Android final.

## Pipeline de produção 3D realista

- Ferramenta selecionada para props estáticos: [Stable Fast 3D (SF3D)](https://github.com/Stability-AI/stable-fast-3d), com saída GLB texturizada. A licença Community permite uso comercial dentro dos limites e obrigações definidos pela Stability AI; consulte [licença](https://github.com/Stability-AI/stable-fast-3d/blob/main/LICENSE.md).
- Gerador local: `SF3D_REPO=/caminho/stable-fast-3d bash tools/run_sf3d.sh imagem.png` (requer ambiente Python/PyTorch e acesso autorizado ao modelo no Hugging Face).
- Hunyuan3D-2.1 foi excluído do pipeline comercial por sua licença não comercial.
- Personagens articulados serão obtidos de fontes rigadas com licença compatível; SF3D é para objetos estáticos, não substitui rig humano nem animações.
- Detalhes, requisitos e limites: [docs/REALISTIC_ASSET_PIPELINE.md](docs/REALISTIC_ASSET_PIPELINE.md).
- A geração exige GPU local/externa; GitHub Actions apenas valida a importação e renderiza capturas. Nenhum novo asset gerado foi integrado ainda.
