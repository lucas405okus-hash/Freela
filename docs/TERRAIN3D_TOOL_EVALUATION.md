# Ferramenta de terreno — avaliação

## Ferramenta avaliada

**Terrain3D — Tokisan Games**  
Repositório: https://github.com/TokisanGames/Terrain3D  
Licença declarada: MIT.

O Terrain3D é um addon de terreno editável para Godot 4, com sculpting, pintura de até 32 texturas, níveis de detalhe e instanciamento de vegetação. É uma opção adequada para a etapa de autoria de mapas maiores.

## Por que o binário do addon não foi embutido ainda

O projeto atual usa o renderizador `gl_compatibility` e tem como alvo Android. O Terrain3D é uma GDExtension em C++, portanto precisa de binários compilados para a versão exata do Godot e para cada plataforma. O release estável v1.1.0 declara suporte a Godot 4.5–4.8+, inclui correções para Compatibility e lista Android/mobile como experimental. A documentação lista Compatibility/OpenGLES3 entre os renderizadores suportados, mas alerta que dispositivos móveis podem ter limitações com texture arrays e formatos de textura.

O arquivo `project.godot` deste projeto não fixa a versão exata do editor. Embutir um binário sem essa confirmação poderia impedir o projeto de abrir no celular. Por isso, não declarar o addon como instalado nem substituir a cena funcional por uma dependência ainda não validada.

## Implementação atual

Enquanto essa compatibilidade não é confirmada, `scripts/arena_builder.gd` usa recursos nativos do Godot:
- malha de terreno subdividida com relevo procedural;
- normais geradas para iluminação;
- colisão de terreno;
- cores por vértice para variação natural;
- vegetação instanciada para reduzir draw calls;
- posicionamento de árvores, pedras, fardos e marcadores ajustado à altura do terreno.

## Próxima etapa de integração

Antes de instalar o binário do Terrain3D v1.1.0, confirmar que o editor é Godot 4.5–4.8+ e testar a demo oficial no mesmo aparelho Android e renderer. A versão do Godot não está declarada em `project.godot`; portanto o addon não deve ser ativado até essa confirmação. Se não houver build compatível, manter o terreno nativo e importar heightmaps/meshes compatíveis sem adicionar dependência nativa.

Referências oficiais:
- Release v1.1.0: https://github.com/TokisanGames/Terrain3D/releases/tag/v1.1.0-stable
- Plataformas: https://terrain3d.readthedocs.io/en/1.1/docs/platforms.html
- Instalação: https://terrain3d.readthedocs.io/en/1.1/docs/installation.html
