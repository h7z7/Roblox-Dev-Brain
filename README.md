# Roblox Dev Brain

**Guia prático de Roblox Studio para a Luna (Muse) e outras IAs.** Aprenda com exemplos editáveis em Luau, compare a composição em tela pequena e TV e teste se três personagens continuam diferentes sem suas cores.

[Instruções para a IA](SKILL.md) · [Mensagem para copiar](PROMPT.md) · [Baixar tudo em ZIP](https://github.com/h7z7/Roblox-Dev-Brain/archive/refs/heads/main.zip)

![Nara, Torv e Suri com testes de silhueta](previews/atelier.png)

## Comece com a Luna

Envie o conteúdo de [PROMPT.md](PROMPT.md) e o link deste repositório. Se ela não conseguir abrir o GitHub, envie o ZIP. A pasta inclui SKILL.md na raiz e funciona também como material de consulta manual. O repositório por si só não instala nada na conta da IA.

Experimente este primeiro pedido depois de enviar o guia.

> Crie três personagens R6 para uma expedição no deserto. Faça apenas os personagens. Mostre primeiro as três silhuetas juntas, identifique duas diferenças de forma por par e depois detalhe roupa, equipamento e postura. Use o ateliê como método e invente desenhos novos. Entregue os modelos editáveis e indique quais vistas você conferiu.

## Aprenda por tarefa

| Capítulo | O que praticar |
|---|---|
| [01 · Interface e pixel art](references/interface.md) | Ícones, margens, estados, foco, contraste e composição para toque e controle |
| [02 · Personagens](references/personagens.md) | Silhueta, proporção, narrativa visual e adaptação de acessórios a R6 |
| [03 · Movimento e efeitos](references/movimento.md) | Soco em fases, marcadores, câmera e poderes com movimentos distintos |
| [04 · Combate](references/combate.md) | Combo, acerto, carga de ult, servidor e validação |
| [05 · Mundo e sistemas](references/sistemas.md) | Mapas, NPCs, rodadas, persistência e desempenho em aparelhos simples |
| [06 · Diagnóstico e revisão](references/testes.md) | Descobrir por que um botão falha, testar regressões e avaliar as entregas da IA |

## Três demonstrações independentes

No Roblox Studio, abra uma base de teste vazia, pare o Play, abra o arquivo escolhido e copie o conteúdo completo pela opção Raw. Cole na Command Bar em modo de edição, execute uma vez e aperte Play. Use uma base separada para cada exemplo. Interface e Treino compartilham os atalhos de ult e usam lógicas diferentes.

| Instalar | Experimento | Arquivos editáveis |
|---|---|---|
| [Interface.txt](demo/Interface.txt) | Acione duas habilidades diferentes para ir de 68% a 100%, depois use Eclipse. Recarga visual local, sem dano. | [HUD](examples/hud) |
| [Personagens.txt](demo/Personagens.txt) | Observe a galeria perto de (0, 0, −12) no Play do Studio. São três manequins estáticos sem rig animado. | [Ateliê](examples/atelier) |
| [Treino.txt](demo/Treino.txt) | Fique perto do boneco em (0, 3, 10), olhe para ele e dê quatro golpes espaçados cerca de 0,4 s. Aguarde 0,75 s antes de reiniciar. Acertos carregam a ult. | [Combate](examples/combat) |

**Interface.** Toque nos ícones e na barra ou use 1–4 e G. No controle de PlayStation, use L1, R1, quadrado, círculo e triângulo. **Treino.** Clique, toque em M1 ou use R2. Para Eclipse, toque no botão, use G ou triângulo. O treino mostra o acerto e um clarão, sem animações de corpo.

**Desfazer.** Pare o Play. Remova somente os objetos da instalação escolhida. Em StarterPlayerScripts ficam Runes e RunesDemo (interface) ou PracticeUI (treino). Em ServerScriptService ficam Atelier e Figures (personagens) ou Practice e Combo (treino). O treino também cria RDB_Alvo no Workspace. A galeria e o RemoteEvent são temporários no Play.

## Galeria do HUD Eclipse

![Celular na horizontal](previews/mobile.png)

![Controle de PS4](previews/ps4.png)

[Ver celular na vertical](previews/portrait.png). As imagens são **simulações externas** da geometria gerada pelos módulos Luau. Fonte, paisagem e iluminação foram desenhadas pelo renderizador de prévia. O instalador de HUD deixa o cenário do jogo visível.

## Verificação reproduzível

Use Node 24 e Python com Pillow e DejaVu Sans Bold para gerar as imagens. Os testes Luau e o gerador de instaladores usam apenas Node.

```sh
npm ci --ignore-scripts
npm test
python3 -m pip install Pillow
npm run preview
node tools/bundle.mjs
```

O teste compila os sete fontes Luau, verifica geometria em oito tamanhos de área útil e executa [casos de combo](tests/combo.luau). O gerador monta os três instaladores e confere a sintaxe. O renderizador cria as pranchas em previews. O teste não inicia o motor Roblox. Replicação, controles físicos, fontes, colisões e desempenho ainda precisam da [matriz manual](references/testes.md).
