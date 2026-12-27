# Combate com autoridade do servidor

## Acompanhe um golpe completo

1. [Cliente](../examples/combat/Practice.client.luau) traduz clique, toque ou controle em uma intenção curta. No treino só existem M1 e Eclipse.
2. [Servidor](../examples/combat/Practice.server.luau) identifica o jogador pelo evento recebido, limita frequência, verifica vida e associa estado ao personagem atual.
3. [Combo](../examples/combat/Combo.luau) decide se a ação está disponível. Recebe tempo por argumento, o que permite testar limites de tempo sem esperar o relógio.
4. Depois da preparação, o servidor confere se ainda é o mesmo personagem. Busca o NPC de treino mais próximo dentro do alcance, à frente e livre de parede. Aplica dano e confere se a vida realmente diminuiu.
5. Só o primeiro acerto confirmado do golpe carrega a barra. O cliente recebe um resultado para exibir. No treino o clarão aparece apenas para quem atacou.

O exemplo é de alvo único, estático e cooperativo com o ambiente de teste. Não concede moeda nem permite atacar outros jogadores. A interface Runes tem recarga e carga fictícias próprias. Se integrar os módulos, remova esse cálculo do HUD e passe a desenhar os valores confirmados pelo servidor.

## Desenhe um poder antes de programar

Preencha origem, direção, alcance, duração de preparação, duração ativa, recuperação, recarga, alvo elegível, regra de bloqueio, cancelamento e efeito. Para uma onda, escolha se a direção congela no início ou acompanha o personagem. Se congelar, envie a mesma direção para o cliente desenhar o aviso. Para um pilar, valide a linha até o centro e do centro ao alvo. Se a área se move, não cause dano em todo o percurso no primeiro instante.

**Exemplo de progressão.** Com danos 5, 5, 5 e 9, uma sequência confirmada soma 24. A carga de 8, 8, 8 e 16 soma 40. Acertar duas sequências completas deixa 80%. Três acertos iniciais da terceira sequência chegam ao teto. Um erro pode avançar a pose sem conceder carga. Decida isso explicitamente no projeto.

## Quando virar multiplayer

- Mantenha definição de habilidade em uma fonte versionada. Cliente lê a parte pública. Servidor valida e calcula o resultado. Não aceite do cliente dano, recompensa, valor de recarga ou um alvo sem validar.
- Valide formato, tipo, faixa e números finitos. Ignore instâncias fora do conjunto permitido. Verifique distância, visão, time, estado, invulnerabilidade e orçamento de chamadas antes de operações caras.
- Em área, use consulta espacial com filtros e deduplique por Humanoid. Para múltiplos pulsos, separe a lista de quem já sofreu dano no pulso da regra de quanto carrega por uso.
- Declare precedência. Exemplo de prioridade decrescente — morto, atordoado, recuperação, guarda, ataque disponível. Ao soltar defesa, limpe o estado mesmo durante recarga. Se perder foco, envie soltura. Limpe também no servidor ao morrer.
- Em ataques com previsão, identifique a solicitação para reconciliar recusa sem duplicar o golpe. Não compare os.clock de dois computadores diretamente. Para uma recarga compartilhada, utilize uma referência de tempo comum ou envie a duração restante.
- Em arena cheia, limite efeitos por distância e destinatários. Meça antes de migrar a busca linear de poucos bonecos para outro sistema. Faça testes com dois clientes, latência, morte na preparação e saída durante o ataque.

Referência — [fronteira cliente e servidor](https://create.roblox.com/docs/scripting/security/client-server-boundary).
