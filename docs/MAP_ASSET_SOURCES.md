# Fontes de terreno e modelos do mapa

## Terreno: Terrain3D

- Projeto: https://github.com/TokisanGames/Terrain3D
- Release estável consultada: v1.1.0 (2026-10-30)
- Licença do addon: MIT
- Compatibilidade declarada: Godot 4.5–4.8+
- Renderizadores documentados: Forward+, Mobile e Compatibility/OpenGLES3.
- Android: ainda tratado como plataforma experimental; seguir os limites de regiões e formatos de textura recomendados pela documentação.

O release 1.1.0 corrige shader errors do renderer Compatibility em relação a releases anteriores e melhora suporte mobile. Mesmo assim, o projeto atual não informa a versão exata do Godot, então não baixar/copiar binários de GDExtension às cegas. Confirmar a versão do editor e testar primeiro a demo oficial antes de ativar no jogo.

Links:
- Releases: https://github.com/TokisanGames/Terrain3D/releases
- Plataformas: https://terrain3d.readthedocs.io/en/1.1/docs/platforms.html
- Instalação: https://terrain3d.readthedocs.io/en/1.1/docs/installation.html

## Vegetação: Quaternius Stylized Nature MegaKit

- Página oficial: https://quaternius.com/packs/stylizednaturemegakit
- Licença declarada: CC0 1.0
- Conteúdo anunciado: 116 modelos, incluindo árvores, plantas, flores, rochas, grama e arbustos.
- Formatos: FBX, OBJ, Blend e glTF.
- A página informa uma versão gratuita parcial e versões pagas/source com implementação Godot e shaders próprios.

É uma opção rápida e juridicamente simples para preencher a arena, mas o estilo é estilizado (não fotogrametria realista). Não misturar assets estilizados com modelos fotorealistas sem definir uma direção artística coerente.

## Alternativa fotorealista: Poly Haven

- Página: https://polyhaven.com/
- Licença: CC0 nos assets publicados sob essa licença.
- Priorizar modelos GLB/ glTF com texturas PBR 1K ou 2K e LODs quando disponíveis.
- Usar modelos de árvores, rochas, troncos e terreno; reduzir resolução e polígonos para Android.

## Estado integrado no projeto

O mapa atual continua usando malhas e materiais nativos gerados por GDScript. Nenhum GLB externo nem o binário Terrain3D foi embutido nesta etapa. A integração de arquivos reais depende de baixar os pacotes oficiais e validar importação, escala, materiais, colisões e desempenho no Godot alvo.
