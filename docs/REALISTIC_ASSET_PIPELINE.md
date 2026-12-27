# Pipeline de assets realistas — Freela FPS

## Decisão técnica

A geração principal de objetos estáticos será feita com **Stable Fast 3D (SF3D)**, da Stability AI:
- Código oficial: https://github.com/Stability-AI/stable-fast-3d
- Modelo: https://huggingface.co/stabilityai/stable-fast-3d
- Gera malha 3D com UV e textura a partir de uma imagem; exporta GLB.
- A documentação oficial indica cerca de 6 GB de VRAM por imagem.
- Requer solicitar acesso ao modelo no Hugging Face e autenticar com token de leitura.
- Licença: Stability AI Community License. Permite uso comercial gratuito enquanto a receita anual do indivíduo/organização não ultrapassar US$ 1 milhão; acima disso exige licença Enterprise. Para distribuição, cumprir atribuição e demais termos da licença. Confirmar os termos atuais antes de publicar o jogo.

**Não usar Hunyuan3D-2.1 no produto comercial:** a licença oficial do modelo é não comercial. Não integrar seus pesos ou outputs ao pipeline comercial sem autorização separada por escrito.

## Onde cada ferramenta entra

| Necessidade | Ferramenta |
|---|---|
| Props estáticos (rochas, barris, móveis, objetos de cenário, acessórios) | SF3D |
| Personagens humanos articulados | Modelos humanos rigados de fonte licenciada + Blender; SF3D não cria um personagem pronto para animação |
| Floresta, solo, pedras, madeira e materiais PBR | Poly Haven (CC0) e ambientCG (CC0) |
| Limpeza de malha, retopologia, rig, LOD e exportação | Blender |
| Importação, materiais, colisão e testes | Godot 4.8 |

Fontes:
- Poly Haven: https://polyhaven.com/ — CC0.
- ambientCG: https://ambientcg.com/ — CC0.
- Blender: https://www.blender.org/
- SF3D: https://github.com/Stability-AI/stable-fast-3d

## Preparar o gerador (máquina com GPU)

1. Instalar Python compatível, PyTorch para a GPU e dependências seguindo o README oficial do SF3D.
2. Clonar o repositório oficial SF3D fora deste repositório de jogo.
3. Solicitar acesso ao modelo no Hugging Face e executar `huggingface-cli login` com token de leitura. Nunca salvar o token no Git, Actions ou arquivos do projeto.
4. Definir `SF3D_REPO` apontando para a pasta clonada.
5. Rodar:

```bash
tools/run_sf3d.sh caminho/para/imagem.png
```

O GLB será escrito em `assets/generated/sf3d/`. Inspecionar no Blender, ajustar escala/orientação, remover artefatos, otimizar malha e validar os materiais antes de usar no jogo.

Exemplo manual oficial:
```bash
python run.py demo_files/examples/chair1.png --output-dir output/
```

## Regras de qualidade e integração

- Uma imagem de entrada é referência de objeto único. Não tratar uma geração de uma vista como personagem completo, multi-view ou rigado.
- Não usar SF3D como gerador de personagem animado. Personagens precisam de malha adequada, esqueleto humano, pesos de skinning, animações e testes de deformação.
- Para objetos de gameplay, conferir silhueta, espessura, pivô, escala real, colisão e leitura à distância.
- Não substituir o projeto funcional de uma vez. Importar novos GLBs em cenas de teste separadas; só trocar assets da cena principal depois de comparar capturas reais.
- Preferir texturas 1K/2K e LODs para Android; reservar 4K para assets grandes/visíveis de perto se o orçamento de memória permitir.
- Não confundir “GLB importado” com “realista”: cada asset passa por inspeção visual no Godot e no aparelho Android.
- Registrar origem, autor, URL, licença, data, modificações e caminho no manifesto de assets.

## Limitações honestas

GitHub Actions hospedado não dispõe de GPU CUDA adequada para gerar modelos SF3D. A geração ocorre em máquina com GPU e autenticação; GitHub guarda scripts, referências, GLBs finais licenciados e valida a importação. Não baixar pesos gigantes em cada build.
