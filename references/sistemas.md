# Mapa, NPCs e sistemas de jogo

## Arena legível

Faça primeiro uma versão de blocos simples. Desenhe três rotas com funções distintas. A central expõe quem quer chegar mais cedo. Uma lateral quebra linha de visão. A outra oferece altura com duas formas de saída. Use um marco reconhecível em cada quadrante, sem repetir a mesma torre com cores diferentes.

Meça distância pelo tempo de deslocamento. Se a velocidade real for 16 studs por segundo e quiser quatro segundos até o primeiro encontro, teste uma rota de 64 studs por lado até o centro. Cronometre também com dash. Verifique se duas bases permitem atacar diretamente o ponto de renascimento adversário. Teste a câmera em paredes, beiradas, rampas, tetos, cantos e saídas.

Dê prioridade de contraste às ameaças. Um chão com pedras detalhadas e fendas brilhantes por toda parte esconde avisos. Use piso mais calmo nas zonas de ação e concentre detalhes fora do caminho. Reaproveite módulos de cenário, varie altura e recorte. Desligue colisão de detalhes puramente decorativos quando apropriado.

## NPC que parece tomar decisões

Use estados simples. Patrulha procura alvo observável. Perseguição mantém distância ideal. Preparação mostra o aviso e permite esquiva. Ataque consulta o mesmo serviço de dano dos jogadores. Recuperação cria uma oportunidade. Retorno elimina perseguição infinita. Para trocar de alvo, exija vantagem de distância ou tempo suficiente.

Calcule caminho só quando o destino mudar significativamente, o trajeto bloquear ou expirar. Escalone atualizações entre NPCs. Não recalcule todos a cada frame. Se um caminho falhar, tente posição próxima e depois retorne a uma âncora. Varie reação, alcance de percepção e previsibilidade para ajustar dificuldade. Evite fazer o NPC reagir a uma entrada que ainda não teve manifestação no mundo.

## Rodadas e interface

O servidor mantém fase, identificador da rodada e horário final. Cada transição tem um único responsável. Uma tarefa atrasada deve verificar se ainda pertence à mesma rodada antes de premiar ou teleportar. Ao entrar no meio, o jogador recebe um retrato atual. Não dependa exclusivamente de eventos que ele perdeu.

| Fase | Aceita | Saída e limpeza |
|---|---|---|
| Sala | Entrar, sair, preparar | Verificar mínimo de jogadores |
| Votação | Um voto vigente por jogador | Resolver empate por regra divulgada |
| Partida | Ações de participantes vivos | Cancelar tarefas, definir resultado uma vez |
| Resultado | Consultar placar | Aplicar recompensa uma vez e remover mapa temporário |

## Salvamento e inventário

Separe o perfil persistente do estado da luta. Guarde versão do esquema, moeda e itens adquiridos. Uma carga transitória de habilidade só deve persistir se isso fizer parte do projeto. O servidor consulta preço e saldo. Para uma compra, valide item, propriedade e saldo dentro da mesma atualização de perfil. Use um identificador estável para evitar recompensar duas vezes.

- Proteja operações remotas com pcall. Diferencie “leitura falhou” de “perfil novo”. Se a leitura falhar, não grave valores padrão por cima. Suspenda alterações dependentes do perfil até recuperar.
- Em UpdateAsync, trate a função de transformação como repetível. Não espere dentro dela nem conceda efeitos externos ali. Planeje sessões concorrentes e migrações antes de publicar.
- Salve alterações em lotes, respeite orçamento, limite novas tentativas com espera progressiva e trate saída e encerramento. Teste numa experiência separada dos dados reais.
- Teste o mesmo pedido duas vezes, desconexão após a gravação, perfil antigo e falha temporária. Compare inventário, saldo e recibo persistido.

## Desempenho em Android simples

Capture a mesma cena em repouso e no pior momento de efeitos. Compare tempo de quadro, memória, quantidade de instâncias e tráfego. 30 FPS deixam cerca de 33,3 ms por quadro para o trabalho total. Identifique o pico no MicroProfiler antes de decidir o corte.

Primeiro desligue camadas decorativas distantes, partículas contínuas e transparências sobrepostas. Depois reduza frequência de contadores, reconstruções de listas e raycasts desnecessários. Mantenha alertas de dano e áreas de toque. Repita a cena com dez renascimentos. Crescimento contínuo sugere conexões, tarefas ou instâncias sem limpeza.

Referências — [pathfinding](https://create.roblox.com/docs/characters/pathfinding), [DataStore](https://create.roblox.com/docs/cloud-services/data-stores), [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler).
