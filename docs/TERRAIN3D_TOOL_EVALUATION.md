# Ferramenta de terreno — avaliação

## Ferramenta avaliada

**Terrain3D — Tokisan Games**  
Repositório: https://github.com/TokisanGames/Terrain3D  
Licença declarada: MIT.  
Versão avaliada: **v1.1.0-stable**.

O Terrain3D é um addon de terreno editável para Godot, com escultura, pintura de materiais, níveis de detalhe e instanciamento de vegetação. É uma boa ferramenta para construir mapas naturais maiores com relevo real.

## Compatibilidade confirmada para este projeto

O usuário confirmou que utiliza **Godot 4.8**. O release oficial Terrain3D v1.1.0 declara suporte a Godot 4.5–4.8+ e inclui melhorias para Compatibility e plataformas móveis.

O projeto usa `gl_compatibility` e tem como alvo Android. A documentação oficial ainda classifica Android/mobile como experimental e alerta para limitações de desempenho, texture arrays e formatos de textura. Portanto, compatibilidade com a versão do editor está confirmada, mas funcionamento no aparelho Android ainda precisa de teste real.

## Decisão de integração

- Godot 4.8: compatível com Terrain3D v1.1.0.
- Renderer Compatibility: listado como suportado.
- Android: experimental; não prometer desempenho nem funcionamento sem teste no dispositivo.
- Não ativar nem substituir o mapa funcional antes de testar a extensão nativa no aparelho.
- O pacote oficial de release tem cerca de 45,7 MB. O binário precisa incluir a plataforma/arquitetura correta; não basta copiar apenas os scripts do addon.

## Implementação atual preservada

Enquanto a extensão não for validada no Android, `scripts/arena_builder.gd` continua usando recursos nativos do Godot:
- malha de terreno subdividida com relevo procedural;
- normais geradas para iluminação;
- colisão de terreno;
- cores por vértice para variação natural;
- vegetação instanciada para reduzir draw calls;
- posicionamento de árvores, pedras, fardos e marcadores ajustado à altura do terreno.

## Próximo procedimento

1. Baixar o pacote oficial v1.1.0-stable.
2. Conferir se contém binário GDExtension para Android arm64 e a versão correta do Godot.
3. Integrar o addon sem remover o terreno atual.
4. Criar uma cena de teste separada e abrir no Godot 4.8 no aparelho.
5. Só depois de validar, decidir se o mapa principal migra para Terrain3D.

Se o pacote não trouxer binário Android adequado, manter o mapa atual e usar Terrain3D apenas no desktop/editor ou procurar uma alternativa sem extensão nativa.

## Referências oficiais

- Release v1.1.0: https://github.com/TokisanGames/Terrain3D/releases/tag/v1.1.0-stable
- Plataformas: https://terrain3d.readthedocs.io/en/1.1/docs/platforms.html
- Instalação: https://terrain3d.readthedocs.io/en/1.1/docs/installation.html
