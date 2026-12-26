# Geração de operadores 3D

O projeto usa Ara 3D Gen para gerar personagens humanos rigados e animados, sem guardar modelos binários grandes no Git.

## Fonte e licenças
- Gerador: https://github.com/olatunde85/3d-gen (código MIT).
- Dados base dos personagens: MakeHuman CC0 1.0.
- Animações: CMU Graphics Lab Motion Capture Database; uso comercial permitido conforme os termos publicados pelo projeto Ara.
- Exportações GLB: adequadas ao Godot 4. Verifique o README/licença incluídos no pacote de exportação ao distribuir builds.

## Gerar pelo GitHub
1. Abra a aba Actions do repositório.
2. Execute **Generate 3D Operators**.
3. Aguarde o workflow terminar.
4. Baixe o artefato **frontline-operator-godot** na página da execução.
5. Extraia o GLB para `assets/characters/` no projeto Godot.

O workflow também roda quando um JSON de personagem é alterado em `assets/characters/`.

## Perfil inicial
`assets/characters/frontline_operator.json` usa o preset The Soldier. O workflow exporta em detalhe médio para equilibrar aparência e desempenho em Android, com animações de locomoção e combate e rifle equipado.

## Integração no Godot
O script `scripts/enemy.gd` já aceita um `PackedScene` de operador via `operator_model_scene`. Depois de colocar o GLB no projeto, importe-o no Godot, crie/atribua a cena do modelo ao campo **Operator Model Scene** de cada inimigo e ajuste **Operator Model Scale** se necessário.

## Limitações desta etapa
O workflow gera e entrega o GLB como artefato de CI; não faz commit automático de binários nem configura referências de cena automaticamente. A integração visual precisa ser validada no Godot 4, incluindo nomes dos clips exportados e orientação/escala do modelo.
