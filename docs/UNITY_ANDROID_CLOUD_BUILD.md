# Freela FPS — plano Unity 6 / Android

## Decisão de infraestrutura

A meta é gerar APK Android sem computador do usuário. Para isso, a rota preferida é **Unity Build Automation (UBA)**, que compila na nuvem e pode ler um repositório GitHub. O GitHub Actions padrão não instala Unity automaticamente e a rota GameCI com Unity Personal normalmente exige um arquivo de licença `.ulf` criado uma vez no Unity Hub; por isso não será tratada como pronta enquanto esse requisito não estiver resolvido.

Documentação oficial:
- UBA: https://docs.unity.com/en-us/build-automation
- Conectar GitHub: https://docs.unity.com/en-us/build-automation/get-started-with-build-automation/connect-your-version-control-system
- Preços e franquia gratuita: https://docs.unity.com/en-us/build-automation/pricing-and-usage
- GameCI ativação Personal (alternativa, mas requer licença `.ulf`): https://game.ci/docs/github/activation/

## O que já foi feito

- Criada a branch `unity-prototype` a partir da versão Godot `terrain3d-v1.1.0-android-test-2`.
- A branch original Godot permanece intacta.
- Nenhum arquivo do jogo Godot foi removido ou substituído.

## Limitação importante

Criar uma branch não converte automaticamente um jogo Godot em Unity. Cenas, scripts GDScript, física, HUD, input, shaders e recursos precisam ser portados/recriados e validados em Unity. Esta branch ainda não contém uma conversão jogável nem um APK.

## Plano de trabalho

1. Criar um projeto Unity 6 Android ARM64 com render pipeline URP e configurações mobile.
2. Portar primeiro o núcleo FPS: movimentação, câmera, disparo, recarga, vida, HUD e controles touch.
3. Portar uma única arena rural pequena e otimizada como vertical slice, usando assets 3D com licença comercial compatível.
4. Conectar esta branch ao Unity Build Automation via Unity Dashboard e GitHub.
5. Configurar Android Development APK e disparar uma build na nuvem.
6. Baixar o artefato, verificar instalação e inicialização em dispositivo Android real; só então ampliar conteúdo.

## Ação necessária na conta Unity

O UBA exige uma organização Unity DevOps e conexão com o repositório. Como o repositório Freela é privado, o Unity Dashboard precisa de autorização GitHub (token com acesso de leitura ao conteúdo e, para builds automáticos, permissão de webhook). Não colocar token, senha ou keystore em arquivos do repositório; usar apenas os campos seguros do Dashboard/Secrets.

A franquia gratuita e eventuais cobranças dependem da utilização e do plano da organização. Não iniciar configuração que gere custo sem aprovação explícita.

## Critérios de aceite

- Build cloud Android concluída sem erros.
- APK ARM64 disponível como artefato.
- APK instala e abre num Android físico.
- Capturas de tela reais do jogo em execução, identificadas pelo commit e aparelho.
- Desempenho e controles touch verificados antes de considerar a versão pronta.

**Status:** branch de migração criada; conversão do jogo, integração UBA e APK ainda não concluídos.


## Como vou inspecionar o resultado sem computador local

Unity Build Automation oferece histórico detalhado de builds, logs e download dos artefatos. Para builds WebGL, a própria página de resultados permite abrir e jogar a build no navegador. Isso possibilita um ciclo de inspeção visual de uma versão web de teste, embora não seja uma transmissão ao vivo do Unity Editor.

- Android: build APK + logs/artefatos; para confirmar a experiência real no telefone, é necessário executar o APK num aparelho ou serviço de device testing compatível.
- WebGL: build de prévia para navegador, quando o projeto e os recursos suportarem WebGL; usar para verificar layout, cenário e fluxo de jogo em browser.
- Capturas: gerar imagens dentro de uma cena/câmera de teste por script e anexar ao resultado da build, sempre identificadas como capturas automatizadas; não confundir com teste físico Android.
- Não afirmar que estou vendo o Editor em tempo real. O que posso inspecionar remotamente são logs, artefatos e a build WebGL executável no navegador.

Documentação: https://docs.unity.com/en-us/build-automation/check-build-results/overview


## Implementação inicial registrada na branch `unity-prototype`

- Criada a pasta `UnityProject` com manifesto de pacotes para Unity 6.0, URP 17, Input System, UGUI e glTFast.
- Adicionado bootstrap de cena no Editor, configuração inicial de URP e orientação landscape.
- Adicionado primeiro controlador FPS com CharacterController, câmera, joystick virtual, área de olhar e botões de toque.
- Adicionada construção procedural inicial de relevo, estrada e cobertura de grama.
- Reaproveitados arquivos GLB que já estavam no repositório: dois personagens civis, três árvores, dois celeiros e rifle de primeira pessoa; as licenças de origem foram copiadas junto.
- GLBs são carregados de StreamingAssets via glTFast/URL para suportar Android e WebGL; não dependem de File.Exists em StreamingAssets.
- Adicionado script de build para APK Android ARM64 e WebGL.
- Adicionado workflow GitHub Actions de validação estrutural e presença dos assets.

## Estado verificado

A branch e os arquivos foram gravados no GitHub. O workflow estrutural está cadastrado como ativo, mas ainda não há execução reportada. Nenhuma compilação Unity foi executada nesta sessão; portanto C# não foi compilado, a cena não foi aberta no Editor, e não existe APK nem WebGL publicado.

## Próximas dependências

1. Validar a compilação real no Unity 6.0.60f1, corrigindo qualquer divergência de API/package.
2. Criar/conectar uma organização Unity DevOps e apontar Unity Build Automation para a branch `unity-prototype`, com targets Android e WebGL. A autorização GitHub é feita no Unity Dashboard e não pode ser substituída por credenciais enviadas no chat.
3. Configurar WebGL como preview web e um destino de hospedagem acessível por link.
4. Executar builds, revisar logs, validar a cena e obter capturas reais. O APK deve ser instalado em Android físico antes de aprovar controles e desempenho.

A implementação atual é uma fundação de vertical slice. Não representa jogo completo, multiplayer, bots com IA, matchmaking, economia/loja funcional ou qualidade visual final.
