# Interface que comunica durante a partida

Antes da aparência, escreva a decisão que a tela permite tomar. Exemplo do HUD Eclipse — “Qual golpe posso usar agora e quanto falta para a ult?” Se o olho for primeiro para o nome do jogo, reduza esse título ou tire-o da partida.

## Trabalhe do menor tamanho para o maior

![Prévia horizontal do HUD](../previews/mobile.png)

1. Meça a área útil de um Frame dentro de um ScreenGui com insets seguros. Use AbsoluteSize desse Frame para calcular posições. Recalcule quando o tamanho ou a entrada preferida mudar. Um celular com controle pode mudar de modo durante a partida.
2. Reserve o analógico à esquerda, o pulo à direita e o espaço da barra superior. Verifique com os controles reais visíveis. Nunca coloque um segundo pulo por cima do padrão.
3. Para quatro cartas, calcule largura total como quatro lados mais três intervalos. Subtraia do espaço disponível e divida por dois. Arredonde uma vez. Em retrato, suba o conjunto antes de encolher a tipografia. [Exemplo vertical](../previews/portrait.png).
4. Comece com alvos de toque de pelo menos 44 unidades de UI neste protótipo. Meça num aparelho pequeno e aumente se houver erros de toque. Para uma tela menor que o mínimo estudado, prefira separar as ações em duas linhas. Evite reduzir tudo por um único UIScale.
5. Teste o rótulo maior, o estado de recarga, a tradução mais longa e “100%”. Use TextBounds, TextFits e limites de tamanho. Se faltar espaço, corte ornamentos, abrevie com sentido ou mova a legenda. Não esconda uma decisão importante em letra minúscula.

![Simulação de TV com atalhos](../previews/ps4.png)

A composição central permanece a mesma. Nesta demonstração as dicas do PS4 ficam empilhadas no canto inferior direito. Os símbolos são texto ilustrativo. Confira os glifos no aparelho e, para suportar outros controles, obtenha os ícones de acordo com o dispositivo. Reserve uma margem para telas de TV e confira da distância do sofá.

## Desenhe ícones em vez de decorar caixas

Em [Runes](../examples/hud/Runes.luau) cada linha é uma faixa de 11 pixels. Ponto é espaço vazio, a é a cor local, b é a sombra e l é a luz. Comece pelo contorno preenchido. Esculpa o vazio da onda, a ponta inclinada do raio e os ramos do espinho. Reduza para 1×. Se dois símbolos ficarem parecidos, altere o contorno primeiro. Para uma nova habilidade, esboce em duas cores antes de sombrear.

| Se a primeira versão tem… | Experimente… | Como avaliar |
|---|---|---|
| Quatro retângulos com nomes | Símbolo próprio, etiqueta consistente e moldura com degrau | Cubra as legendas e identifique a família de cada ação |
| Neon em toda a tela | Fundo escuro, luz curta no topo e brilho só na ação pronta | O foco aparece também em escala de cinza |
| Um relógio cobrindo o nome | Preserve ícone e troque apenas a área secundária por segundos | A ação continua identificável durante a recarga |
| Loja com 20 cartões iguais | Destaque a seleção num visor e organize inventário em grade | Dá para navegar por controle sem adivinhar o foco |
| Um menu medieval genérico | Dê função ao tema. Use lacre para confirmar e abas de pergaminho para categorias | Remova o fundo. Ainda dá para reconhecer a temática? |

Para telas grandes com muitos sprites, exporte arte original em atlas, use ImageRectOffset, ImageRectSize e ResampleMode Pixelated, com escala inteira sempre que possível. O exemplo usa Frames agrupados para abrir sem IDs externos. Compare custo e nitidez antes de usar centenas deles em várias telas.

## Três exercícios com linguagens diferentes

- **Forja.** Contorno de ferro, rebites apenas nos cantos, metal quente indicando seleção. O botão vira “Equipado” e recebe uma marca após confirmação do servidor.
- **Observatório.** Trilhas finas conectam técnicas. Espaço negativo separa ramos. Foco com halo e nome em painel fixo. Ao mover o controle, cada direção leva a um vizinho previsível.
- **Livro de campo.** Lista vertical com abas recortadas e retrato em gravura. No celular abra detalhes em tela própria. Na TV mostre dois painéis e conserve seleção ao voltar.

## Contrato de interação

| Estado | Sinal visual | Comportamento |
|---|---|---|
| Disponível | Ícone limpo + tecla ou nome | Activated chama uma ação |
| Foco | Contorno duplo e marcador | Menu dá foco ao primeiro item e restaura o anterior ao sair |
| Pressionado | Deslocamento curto ou clarão de 100–200 ms | Feedback imediato, sem conceder dano |
| Aguardando servidor | Indicador curto discreto | Evite repetir o pedido e trate recusa |
| Recarga | Segundos legíveis e contraste reduzido | Reative pelo prazo confirmado |
| Bloqueado | Símbolo e condição curta | Explique o requisito ao tentar |

Use Activated para botões acessíveis por toque e mouse. Para comandos de partida por controle, faça o mapeamento direto e impeça disparos enquanto houver menu, chat ou objeto selecionado. Em menus navegáveis, configure Selectable e NextSelectionUp/Down/Left/Right. Um clique não deve chegar também ao ataque básico. Ao segurar defesa, trate soltura, perda de foco, desconexão e morte.

Fontes oficiais — [contêineres](https://create.roblox.com/docs/ui/on-screen-containers), [controle](https://create.roblox.com/docs/input/gamepad), [entrada preferida](https://create.roblox.com/docs/reference/engine/classes/UserInputService#PreferredInput).

## Controle em área estreita

![Simulação vertical com atalhos nos botões](../previews/controle-vertical.png)

Um telefone pode estar em retrato com controle conectado. Meça a sobra entre a última carta e a margem antes de criar a coluna de dicas. No HUD Eclipse, quando essa sobra não comporta uma linha, os atalhos ficam nas cartas e o triângulo aparece na barra. Teste 320 × 480, 390 × 760 e 480 × 810. Volte à horizontal e confira se o foco, a carga e as recargas continuam coerentes.
