# 08 · A luz do portal está girando

**Primeiro descubra o que mudou.** Com câmera parada, escolha duas marcas na pedra, uma marca no anel e uma mancha de luz no chão. Grave uma sequência ou compare amostras com horários. Um print só permite avaliar o enquadramento e a cor.

## Diagnóstico de um portal já existente

Não instale a demonstração por cima do portal. Abra [Inspecao.txt](../demo/Inspecao.txt), ajuste a variável `root` para o menor modelo que contém o efeito e execute a leitura. A cópia padrão procura `Workspace/RDB_Arco`. O comando lê até 48 itens em nove instantes, imprime e devolve o relatório. Não escreve nas propriedades. No editor, só vê o que está ativo ali.

Em Play, execute a leitura no contexto onde o efeito existe. Se a ponte ficar indisponível, prepare um LocalScript de teste com o código em StarterPlayerScripts antes do Play. Aguarde o efeito surgir antes de amostrar. Para esta demo, aguarde também `RDB_Foco` e a carga da imagem. Leia o Output após a sessão e remova o script de teste. Um script no servidor não verá o painel criado pelo cliente.

| Sinal observado | Hipótese a testar | Experimento reversível |
|---|---|---|
| A pedra e o aro mudam de orientação juntos | O modelo inteiro recebe rotação | Procure PivotTo, CFrame e Tween no controlador. Congele só o escritor suspeito na cópia. |
| Centro muda de lugar e a luz descreve um círculo | Pivô deslocado ou Attachment fora do centro | Compare WorldCFrame da âncora com a posição desejada. Fixe o ponto de luz em um suporte independente. |
| Peça estável, ImageLabel ou UIGradient varia em graus | Rotação plana de uma camada | Pause o tween e fixe Rotation na base. Confirme que as quatro marcas pararam. |
| Graus estáveis, mas o recorte ou UV muda | Atlas, deslocamento ou giro desenhado nos próprios quadros | Segure um único quadro. Compare as bordas de dois quadros. |
| Só o brilho varia | Pulso de luz ou efeito de exposição | Remova a variação de Brightness temporariamente. Uma PointLight ao centro ilumina em todas as direções. Rotacionar apenas sua orientação não desloca o foco. |
| Só muda ao andar com a câmera | Superfície seguindo a câmera, profundidade ou reflexo | Compare frente e perfil. Confira BillboardGui, FaceCamera e superfícies sobrepostas. |
| Tudo parece estável no relatório | Janela curta, contexto errado ou propriedade não observada | Amplie o intervalo, confira ancestrais e scripts externos, observe partículas e iluminação global. RotSpeed e TextureSpeed são configurações, não prova de movimento. |

O ângulo é o maior desvio em relação à primeira amostra. Não representa velocidade nem total de voltas. Uma volta completa entre amostras pode escapar. Observe o vídeo antes de decidir se o movimento é intencional.

## Laboratório do Arco do Sol

![Disco com marcas externas fixas e núcleo solar](../assets/portal/Disco.png)

A estrutura é uma malha. O centro é uma SurfaceGui frontal com o fundo opaco dentro do círculo para esconder o horizonte e alfa fora dele. As marcas de bússola permanecem fixas. O fluxo muda radialmente em 16 quadros. A luz pulsa pouco e fica na mesma posição. Não há disco girando, alteração global de Lighting, dano nem teleporte.

### Montagem em uma base isolada

1. Siga [Malhas](malhas.md). Coloque o **MeshPart** importado diretamente no Workspace, com o nome `RDB_Arco`. Ancore, oriente a frente para +Z local e confira as medidas locais X/Y/Z de 12,8 × 11,2 × 4 studs ou múltiplo uniforme. O script usa o centro do volume. Para o ensaio, experimente Position (0, 5.6, −15), Orientation (0, 0, 0) e observe a partir do lado +Z.
2. Use imagens que a experiência possa carregar. No MeshPart, crie o atributo de texto `RDB_Disco` com apenas os dígitos do ID de Image de [Disco.png](../assets/portal/Disco.png). Teste essa versão estática primeiro. Sem ID a demonstração para e explica o requisito.
3. Pare o Play. Execute [Portal.txt](../demo/Portal.txt) uma vez na Command Bar em edição. Ele cria **RDB_Pulse** e **RDB_Portal** em StarterPlayerScripts. No Play, confira no cliente o centro, a borda e a linha de visão. O painel é unilateral. Se estiver de costas, confirme os eixos antes de alterar a face.
4. Para animar, adicione o atributo de texto `RDB_Atlas` com o ID de [Pulso.png](../assets/portal/Pulso.png). Reinicie o Play. O [cliente](../examples/portal/Portal.client.luau) dá preferência ao atlas. Sem confirmação em cinco segundos, tenta a imagem estática se configurada. `IsLoaded` informa carga, não garante alinhamento. Se a versão não suportar recortes, retire o atributo do atlas e repita com o disco.
5. Para comparar, use o atributo **numérico** `RDB_Fase` de 0 a 15. Pause nos quadros 0, 4, 8 e 12. As marcas próximas a 12, 3, 6 e 9 horas devem ficar no lugar. Remova o atributo para retomar. A [função de fase](../examples/portal/Pulse.luau) usa tempo decorrido a 12 quadros/s e evita acumular giro. A atualização desacelera a distância.
6. **Desfazer.** Pare o Play, remova os dois scripts desta demo e os atributos de teste. O painel local desaparece com a sessão. Preserve a peça original. Para usar o efeito em produção, adapte o ciclo de vida a streaming, objetos móveis e múltiplos portais.

### Luz e leitura

Desligue a luz do efeito e procure três materiais distinguíveis. Religue apenas o foco âmbar. Se o chão inteiro ficar vermelho, investigue alcance, luzes duplicadas, cor ambiente, tintura da imagem e pós-processamento um de cada vez. Mantenha um objeto cinza fora do alcance como controle. Um horizonte visível dentro do disco pede primeiro uma revisão de alfa e oclusão. Evite AlwaysOnTop para esconder defeitos de profundidade.

Para o celular, compare o disco sozinho, o atlas e a cena mais carregada com efeitos simultâneos. Reutilize imagens. O atlas 1024² tem quatro vezes os pixels do disco 512². Meça o custo no aparelho. Se precisar de uma opção leve, priorize o disco estático antes de cortar avisos importantes.

Fontes · [Recortes de imagem](https://create.roblox.com/docs/reference/engine/classes/ImageLabel) · [SurfaceGui](https://create.roblox.com/docs/reference/engine/classes/SurfaceGui) · [Partículas](https://create.roblox.com/docs/effects/particle-emitters) · [Luzes](https://create.roblox.com/docs/reference/engine/classes/PointLight)
