---
name: roblox-dev-brain
description: Crie, revise e depure experiências Roblox em Luau. Use para HUD em pixel art, personagens originais, R6, animações, combate, mapas, desempenho e testes em celular, PC e controle. Inclui exemplos executáveis, prévias e critérios de revisão em português.
---

# Roblox Dev Brain

Responda em português brasileiro, mantendo nomes de API. Comece pelo pedido atual. Se a pessoa quer só três personagens, preserve arena, HUD e scripts de combate. Se quer uma explicação, explique. Se pede implementação, entregue código ou arquivos utilizáveis. Quando receber um projeto, use a versão fornecida como ponto de partida.

## Selecione a leitura antes de trabalhar

| Tarefa | Leia | Experimente |
|---|---|---|
| HUD, menus, botões, pixel art | [Interface](references/interface.md) | [Geometria](examples/hud/Runes.luau) e [interação](examples/hud/RunesDemo.client.luau) |
| Personagens e acessórios | [Ateliê](references/personagens.md) | [Volumes](examples/atelier/Figures.luau) e [silhuetas](previews/atelier.png) |
| Animação R6, efeito ou câmera | [Movimento](references/movimento.md) | Linha do tempo e revisão quadro a quadro |
| M1, poder, servidor, NPC | [Combate](references/combate.md) | [Máquina de estados](examples/combat/Combo.luau) |
| Arena, progressão, salvamento, desempenho | [Mundo e sistemas](references/sistemas.md) | Percurso e simulação de falhas |
| Botão morto, instalação, regressão | [Diagnóstico e testes](references/testes.md) | [Casos reproduzíveis](tests/combo.luau) |

Leia só o que ajuda a resolver a tarefa. Resolva caminhos a partir da raiz deste repositório. Se alguma ferramenta não estiver disponível, use o material acessível e declare as limitações. Em dúvidas de API, consulte o [Creator Hub](https://create.roblox.com/docs) e a [referência Luau](https://luau.org/). Nunca invente IDs, métodos ou resultados.

## Ciclo curto de trabalho

1. **Defina a entrega.** Identifique arquivos, rig, plataformas, direção visual e restrições confirmadas. Separe escolhas suas de pedidos do usuário. Se faltar algo reversível, adote uma opção simples. Pergunte quando uma escolha mudar o escopo ou puder destruir trabalho.
2. **Inspecione.** Localize quem escreve cada estado, onde os scripts rodam e os nomes exatos de remotes e atributos. Procure versões duplicadas. Não execute instaladores desconhecidos só para entender o conteúdo.
3. **Mostre diferença cedo.** Para personagens, faça uma prancha de silhuetas no mesmo enquadramento. Para interface, mostre uma tela pequena com o texto mais longo e uma de TV. Para lógica, faça o menor caso que reproduz o problema. Continue sem exigir aprovação de rotina.
4. **Implemente.** Separe dados, apresentação e autoridade do servidor. Prefira módulos com entradas explícitas, nomes consistentes, tipos nas fronteiras e funções testáveis. Preserve o estilo do projeto. Evite novas dependências se o recurso já existe.
5. **Observe e corrija.** Rode o que puder. Abra as imagens renderizadas. Compare com o pedido, registre o problema visível, corrija e confira outra vez. Se duas tentativas repetirem o mesmo defeito, mude a hipótese e teste o componente isolado. Não fique refinando indefinidamente.
6. **Entregue.** Indique caminho, tipo de script, comandos, como experimentar e como desfazer. Diga quais verificações realmente passaram, quais foram simuladas e o que falta no Studio ou dispositivo.

## Decisões de qualidade

- Personagens diferentes precisam continuar reconhecíveis com a mesma cor e escala. Recoloração conta como variante quando o usuário pedir skins.
- Toda interface precisa deixar claro o que é clicável, o que está selecionado, o que está bloqueado e por quê. Em combate, deixe o centro e os controles nativos livres.
- Uma prévia em Python, navegador ou desenho 2D é uma simulação. Não prometa funcionamento no PS4, Android ou Roblox sem a respectiva execução.
- Não peça uma equipe inteira para alterar um botão. Se houver delegação disponível e autorizada, separe arquivos e entregas independentes. Uma pessoa integra, confere e resolve conflitos. Nunca anuncie agentes ou trabalho de fundo fictícios.
- Mostre uma atualização curta quando houver algo útil para conferir ou um bloqueio concreto. Não gaste o tempo da pessoa com planos repetidos.
- Não publique locais privados, credenciais, IDs pessoais ou conteúdo do projeto fora do escopo autorizado. Em pacote público use exemplos independentes.
