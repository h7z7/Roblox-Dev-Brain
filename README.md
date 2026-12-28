# Roblox Dev Brain · V2

Um guia em português para a Luna (Muse) e outras IAs que criam jogos Roblox. Escolha um problema, abra um exemplo editável e confira o resultado na câmera do jogador.

[**Ativar na Luna**](PROMPT.md) · [Instruções da IA](SKILL.md) · [Memória curta](luna/MEMORY.md) · [SOUL completo](luna/SOUL.md) · [Baixar ZIP](https://github.com/h7z7/Roblox-Dev-Brain/archive/refs/heads/main.zip)

![Arco do Sol, estrutura azul-petróleo em leque com bronze, quatro marcas de orientação e centro âmbar](previews/portal.jpg)

**Arco do Sol** · Prévia em Blender por CPU após reimportar a malha. A imagem inclui fundo, luzes e disco separados. [Baixe o FBX](assets/portal/Arco.fbx) ou [veja o ensaio completo](references/portal.md). O guia distingue esta prévia de uma captura do jogo.

## Comece em um minuto

**Para usar com a Luna**, copie a mensagem de [PROMPT.md](PROMPT.md). Ela pede uma consulta real sem mexer em nenhum jogo. Se a rede da agente não abrir o GitHub, envie o ZIP. Para manter a personalidade atual, use [a regra curta](luna/MEMORY.md). Para substituir a persona inteira, há um [SOUL.md](luna/SOUL.md) pronto. Não é preciso instalar os dois.

**Para usar no Linux**, abra a pasta do clone ou ZIP. A busca funciona com Python 3.10+ sem rede nem dependências.

```sh
python3 tools/brain.py "a luz do portal fica girando"
python3 tools/brain.py "pedra sem textura depois do Blender"
python3 tools/brain.py --tema gesto
```

A busca aponta para os guias e arquivos. A IA ainda precisa lê-los. [Criar uma ficha privada por projeto](references/ponte.md) é opcional. A consulta por si só não grava preferências.

## Qual é o problema?

| Situação | Caminho recomendado |
|---|---|
| “No Blender estava bonito, mas o arco perdeu a textura.” | [07 · Malhas e UV](references/malhas.md) → [Grade de diagnóstico](assets/portal/GradeUV.png) → [Prova no cliente](references/ponte.md) |
| “A luz gira como uma figurinha.” | [08 · Portal e iluminação](references/portal.md) → [Comando de leitura](demo/Inspecao.txt) → [Atlas de 16 quadros](assets/portal/Pulso.png) |
| “O braço do mago sobe para o lado errado.” | [09 · Gesto R6/R15](references/gestos.md) → [Dados de pose](examples/gesture/Cast.luau) |
| “O editor parece certo. O Play mostrou o quê?” | [10 · Ponte, capturas e comparação](references/ponte.md) → [Comparador local](tools/compare.py) |
| “No celular a letra sumiu. No controle o botão não responde.” | [01 · Interface e pixel art](references/interface.md) → [06 · Diagnóstico e regressões](references/testes.md) |
| “Os personagens parecem três versões do mesmo boneco.” | [02 · Personagens](references/personagens.md) → [Teste de silhuetas](previews/atelier.png) |
| “O efeito não acompanha o acerto.” | [03 · Movimento e VFX](references/movimento.md) → [04 · Combate](references/combate.md) |
| “Quero um lobby, uma arena, NPCs ou salvamento.” | [05 · Mundo e sistemas](references/sistemas.md) → [Matriz de testes](references/testes.md) |

## Seis comandos de laboratório

Leia o código antes de usar. No Roblox Studio, abra uma base de teste separada, pare o Play e copie o conteúdo completo do arquivo pela opção Raw para a Command Bar. No RuStudio, confira o suporte do editor e da ponte. A inspeção também pode ser executada no contexto de teste preparado. Não cole um instalador em um LocalScript.

| Comando | Preparação e resultado | Desfazer |
|---|---|---|
| [Inspecao.txt](demo/Inspecao.txt) | Ajuste o caminho do efeito. Amostra nove instantes e devolve um relatório. [O que observar](references/portal.md). | Só leitura |
| [Portal.txt](demo/Portal.txt) | Prepare o [MeshPart e as imagens](references/portal.md). Instala um painel local com fase congelável e luz no centro. | Remova RDB_Portal e RDB_Pulse de StarterPlayerScripts e retire os atributos de teste |
| [Gesto.txt](demo/Gesto.txt) | Prepare um rig padrão chamado RDB_Rig no Workspace. Gera uma sequência editável sem publicar. [Como reproduzir](references/gestos.md). | Retire apenas RDB_Gesto do Workspace |
| [Interface.txt](demo/Interface.txt) | Use duas habilidades diferentes para ir de 68% a 100%, depois use Eclipse. [HUD local](examples/hud) sem dano. | Retire Runes e RunesDemo de StarterPlayerScripts |
| [Personagens.txt](demo/Personagens.txt) | Observe a [galeria](examples/atelier) perto de (0, 0, −12) durante o Play. Três estudos estáticos de volume. | Retire Atelier e Figures de ServerScriptService |
| [Treino.txt](demo/Treino.txt) | Olhe para o boneco em (0, 3, 10) e dê quatro golpes a cada 0,4 s. Aguarde 0,75 s para reiniciar. [Treino com servidor](examples/combat). | Retire PracticeUI de StarterPlayerScripts, Practice e Combo de ServerScriptService e RDB_Alvo do Workspace |

Pare o Play para desfazer instalações. Preserve qualquer objeto anterior. Interface e Treino compartilham atalhos de ult e devem ser instalados em bases distintas. A galeria e o evento do treino são temporários no Play.

**Interface.** Toque nos ícones e na barra ou use 1–4 e G. No controle PlayStation, use L1, R1, quadrado, círculo e triângulo. **Treino.** Clique, toque em M1 ou use R2. Para Eclipse, toque no botão, use G ou triângulo. O treino mostra o acerto e um clarão. O gesto é um laboratório independente.

## Galeria do ateliê

![Nara, Torv e Suri com as silhuetas em tamanho reduzido](previews/atelier.png)

![Simulação horizontal do HUD para celular](previews/mobile.png)

[Celular vertical](previews/portrait.png) · [Controle em tela estreita](previews/controle-vertical.png) · [TV com controle](previews/ps4.png)

O ateliê e as telas são simulações externas das geometrias Luau. A paisagem, a fonte e a iluminação da prévia são ilustrativas. O HUD deixa a cena do jogo visível.

## Verificar uma cópia

A leitura dos guias e os comandos prontos dispensam npm. Para desenvolvimento, use Node 22 ou 24. O teste compila os exemplos em Luau, exercita 16 layouts, combo, poses e fases do portal, confere os seis comandos gerados, caminhos locais e integridade dos assets.

```sh
npm ci --ignore-scripts
npm test
```

Verificações independentes e opcionais na raiz do projeto

| Ambiente | Comando | Cobertura |
|---|---|---|
| Luau CLI | `luau tests/run.luau` | Lógica de combo, gesto e atlas, sem Node |
| Lune | `lune run tests/studio.luau` | Simula rigs e leituras de cena com instâncias locais |
| Python 3.10+ | `python3 -m unittest discover -s tests -p test_brain.py -v` | Seleção de guias e isolamento das notas |
| Python com Pillow e NumPy | `npm run test:python` | Inclui análise do atlas e das regiões de captura |
| Python com Pillow e DejaVu Sans Bold | `npm run preview` | Pranchas do HUD e ateliê. Para outra fonte, configure RDB_FONT |
| Blender 4.x com NumPy | [Gerar o Arco do Sol](references/malhas.md) | FBX, textura incorporada, UV, atlas e render em CPU |

Quando editar fontes em examples, rode `npm run bundle` e `npm test` e revise o diff de demo. Os testes locais não iniciam o motor Roblox. Confirme animação real, física, replicação, controle físico e desempenho com a [matriz manual](references/testes.md).
