# Ateliê de personagens originais

![Três manequins com miniaturas em silhueta](../previews/atelier.png)

## Comece com formas grandes

Escolha uma profissão, um objeto que ela usa e uma consequência visual da rotina. Desenhe os três ao mesmo tempo, em cinza, no mesmo chão. Use a cabeça como unidade de escala. Faça o objeto alterar o contorno externo e deixe um vazio reconhecível entre volumes. Um detalhe pequeno resolve a leitura de perto depois.

| Estudo | Forma e peso | Pista narrativa | Movimento proposto |
|---|---|---|---|
| Nara, cartógrafa | Aba larga no alto, linha horizontal da fita | Mapa enrolado na bolsa | Gira o tronco para consultar a rota e depois aponta |
| Torv, ferreiro | Excesso de massa num ombro, martelo baixo no lado oposto | Chaminé e fornalha com grelha | Planta o pé antes de erguer o peso |
| Suri, mensageira | Galhos bifurcados, escudo compacto e abas de folhas | Aljava atrás de um ombro | Inclina o corpo, olha a saída e parte |

O movimento da tabela é direção de animação. Os arquivos são manequins estáticos de blocos. [Figures](../examples/atelier/Figures.luau) define os volumes. [Atelier](../examples/atelier/Atelier.server.luau) constrói uma exposição sem colisão no Studio.

## Do desenho ao volume

Cada caixa usa x e y do canto superior esquerdo, largura, altura, profundidade da face frontal, espessura, cor e grupo corporal. Oito unidades equivalem a um stud. A posição é calculada pelo centro da peça. Para adicionar uma fivela na frente do tronco, escolha uma profundidade que encoste no cinto e avance meio pixel da grade. Evite superfícies coplanares.

1. Bloqueie cabeça, tronco e membros. Repita a base que mantém proporções, mas varie a massa externa. Uma gola alta, um capuz e um arco nas costas não devem acabar com o mesmo contorno.
2. Separe volumes secundários por material. Para couro, faça uma faixa de borda e uma dobra. Para aço, faça um plano claro estreito e uma sombra forte. Para tecido, deixe áreas grandes sem ruído.
3. Confirme na frente, lateral, costas e vista de três quartos. A projeção 2D só verifica a frente. Um adereço bonito de frente pode atravessar a câmera ou flutuar de lado.
4. Para adaptar a um **R6 real**, use um rig existente. Não substitua as juntas do corpo pelos blocos. Selecione somente os acessórios, calcule o deslocamento local em relação ao membro correspondente, posicione no rig, desligue colisão, marque Massless, desancore e prenda com WeldConstraint. Uma peça ancorada pode travar o conjunto. Faça capacete seguir Head, ombreira seguir o braço, bolsa seguir Torso.
5. Teste parado, corrida, salto, golpe cruzado e defesa. Encurte o que atravessa o corpo. Confira de costas, a vista mais comum do jogador. Reduza partes minúsculas que não aparecem na distância normal.

## Teste de rejeição para recolorações

Preencha cada silhueta com uma cor sólida. Embaralhe e reduza a cerca de 64 pixels de altura. Tente associar as formas às descrições sem nomes. Escreva duas diferenças estruturais por par. Se todas forem “troquei tecido, cor e emblema”, redesenhe a maior massa. No segundo passe, observe também postura, função e equipamento. Não mude a escala da prancha para fingir variação.

**Exercício novo.** Faça uma equipe de resgate costeiro. Dê a um mergulhador um cilindro lateral e máscara baixa, a uma faroleira uma lanterna suspensa em arco e a um socorrista uma boia presa na diagonal. Entregue primeiro o conjunto recortado e depois o acabamento. Se o pedido for só personagens, encerre aí.
