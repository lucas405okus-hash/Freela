# Ferramenta de terreno — avaliação

## Ferramenta avaliada

**Terrain3D — Tokisan Games**  
Repositório: https://github.com/TokisanGames/Terrain3D  
Licença declarada: MIT.  
Versão avaliada: **v1.1.0-stable**.

O Terrain3D é um addon de terreno editável para Godot, com escultura, pintura de materiais, níveis de detalhe e instanciamento de vegetação. É adequado para criar mapas naturais maiores com relevo real.

## Compatibilidade confirmada

O usuário confirmou que utiliza **Godot 4.8**. O release oficial v1.1.0 declara suporte a Godot 4.5–4.8+.

O projeto usa `gl_compatibility` e tem como alvo Android:
- Compatibility / OpenGL ES 3 é listado como renderer suportado.
- A documentação oficial informa que os pacotes de release incluem binários Android arm32 e arm64.
- Android continua classificado como experimental; alguns aparelhos podem apresentar limitações com texture arrays.
- Para Android, a documentação recomenda limitar `max_regions` a 64–256 (128 como opção com maior cobertura reportada), usar texturas PNG/TGA e ativar importação ETC2/ASTC.

Conclusão: a versão do Godot, o renderer e a arquitetura Android têm suporte declarado no projeto oficial. Ainda é necessário testar no aparelho real antes de trocar o mapa principal.

## Decisão de integração

- Godot 4.8: compatível com Terrain3D v1.1.0.
- Renderer Compatibility: suportado.
- Android arm64: binários incluídos no pacote oficial; funcionamento em cada dispositivo continua experimental.
- O pacote oficial tem cerca de 45,7 MB.
- Não remover o terreno atual nem ativar o addon na cena principal antes do teste isolado.

## Implementação atual preservada

Enquanto a extensão não for validada no Android, `scripts/arena_builder.gd` continua usando recursos nativos do Godot:
- malha de terreno subdividida com relevo procedural;
- normais geradas para iluminação;
- colisão de terreno;
- cores por vértice para variação natural;
- vegetação instanciada para reduzir draw calls;
- posicionamento de árvores, pedras, fardos e marcadores ajustado à altura do terreno.

## Próximo procedimento

1. Obter o pacote binário oficial v1.1.0-stable (não o código-fonte).
2. Integrar as pastas `addons` e `demo` sem apagar os arquivos atuais.
3. Ativar Terrain3D em uma cópia/cena de teste separada.
4. Abrir a demo e verificar o carregamento do binário Android arm64 no Godot 4.8.
5. Só depois de validar, decidir se o mapa principal migra para Terrain3D.

No Android, configurar o material com `max_regions` conservador (começar em 128), importar texturas PNG/TGA e testar ETC2/ASTC. Se houver erro de GDExtension ou artefatos gráficos, desativar o addon e manter o mapa nativo.

## Referências oficiais

- Release v1.1.0: https://github.com/TokisanGames/Terrain3D/releases/tag/v1.1.0-stable
- Plataformas e binários Android: https://terrain3d.readthedocs.io/en/1.1/docs/platforms.html
- Instalação: https://terrain3d.readthedocs.io/en/1.1/docs/installation.html
