# Importar os assets realistas no Godot 4 (Android)

A base de código já aceita um modelo de operador rigado. Os arquivos binários ainda precisam ser obtidos da página oficial do criador e importados no editor Godot; não coloque modelos de procedência duvidosa no projeto.

## 1. Soldado 3D

Fonte candidata: Mint — Special Forces Soldier, CC0 1.0.
Página: https://mint.gg/free-3d-models/special-forces-soldier

A página oferece:
- GLB estático (19.148 triângulos, 1,8 MB).
- Uma versão animada gratuita separada com esqueleto de 17 ossos e 16 movimentos.
- A licença CC0 cobre o modelo e as texturas.

**Importante:** use a versão animada, não a estática, para os inimigos em movimento. O arquivo animado tem menos opções de movimento do que a biblioteca completa paga; confirme que o GLB escolhido inclui Idle, Walk e Run antes de usar.

No Godot:
1. Baixe o GLB animado pela página oficial.
2. Copie para `assets/characters/operator.glb`.
3. Aguarde o Godot importar o arquivo.
4. Em cada nó EnemyA, EnemyB e EnemyC da cena `scenes/main.tscn`, atribua a cena importada ao campo `operator_model_scene` do script.
5. Ajuste `operator_model_scale` se necessário e confira a orientação e a posição dos pés.

O script `scripts/enemy.gd` mantém um fallback geométrico se nenhum modelo for atribuído. Quando o modelo é configurado, ele procura um AnimationPlayer e tenta tocar Idle/Run (aceita maiúsculas e minúsculas).

## 2. Mapa militar

Fonte recomendada: Nolarth — Modular Military Checkpoint.
Página: https://nolarth.itch.io/militarycheckpoint

A página lista 48 designs, 71 grupos de modelos, GLB/FBX, texturas PBR 2K/4K, colisões e demo Godot 4. Licença anunciada: CC0 1.0, inclusive redistribuição comercial.

O pacote é uma base muito melhor que blocos gerados por script, mas é pesado. Antes de colocá-lo na cena principal:
- Baixe a versão gratuita diretamente na página oficial.
- Priorize os GLB LOD e texturas 2K.
- Mantenha apenas os módulos necessários ao mapa inicial.
- Teste colisões, escala, iluminação e desempenho no Android.
- Preserve a demo original fora da cena principal para comparar materiais e importação.

## 3. Sons

Referências com origem e licença documentadas por um projeto Godot público:
- Free Firearm Sound Library (gravações de armas): https://opengameart.org/content/the-free-firearm-sound-library
- Kenney Impact Sounds (impactos e passos): https://kenney.nl/assets/impact-sounds
- Kenney Interface Sounds (interface): https://kenney.nl/assets/interface-sounds
- SpringySpringo gun reload sounds: https://opengameart.org/content/gun-reload-sounds

O projeto de referência declara os assets de terceiros que inclui como CC0 1.0. Ainda assim, confirme a licença exibida na página original de cada download e mantenha os créditos/arquivos de licença junto dos sons importados. Não copie os sons do projeto de referência sem verificar a origem individual.

## 4. Estado atual

- A cena inimiga agora aceita um modelo 3D rigado por meio do campo `operator_model_scene`.
- O modelo do soldado ainda não está dentro deste repositório.
- O mapa militar modular ainda não está dentro deste repositório.
- Os sons finais ainda não estão dentro deste repositório.
- A versão anterior permanece como fallback e deve continuar abrindo enquanto os assets são preparados.
- Não declarar o visual como final nem o jogo como validado até testar a cena no Godot e no Android.
