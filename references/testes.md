# Revisão com evidência

## Se o botão não responde

Siga um único toque do começo ao fim. Marque temporariamente com mensagens curtas a entrada, o pedido remoto, a decisão no servidor e o retorno. Remova os logs ruidosos após localizar a falha.

| Último sinal | Próxima inspeção |
|---|---|
| Instalador parou em nome ocupado | Confira classe, caminho e versão existentes. Não apague um RemoteEvent compartilhado. Faça cópia e planeje migração coerente |
| Servidor iniciou, cliente não | Confira LocalScript em StarterPlayerScripts e cópia em PlayerScripts no Play. Verifique a primeira exceção no Output |
| UI aparece, Activated não chega | Veja sobreposição invisível, ZIndex, DisplayOrder, Visible, Interactable e tamanho absoluto |
| Cliente enviou, servidor não recebeu | Compare caminho, classe e identidade do RemoteEvent dos dois lados. Procure homônimos e scripts desativados |
| Servidor recusou | Exiba o motivo de teste. Confira recarga, defesa presa, rig, personagem atual e vida |
| Dano existe, o efeito não | Verifique posição recebida, distância, câmera, duração, objeto removido e conexão OnClientEvent |
| Segundo respawn quebra tudo | Procure referência antiga, conexão repetida e tarefa atrasada. Reinicialize por personagem |

## Rodar localmente

Na raiz, com Node 22 ou 24 e npm disponíveis, rode `npm ci --ignore-scripts` e `npm test`. O pacote luau-web compila os exemplos em Luau, executa módulos de lógica e inspeciona a geometria. Não implementa os serviços do Roblox. Para as prévias instale Pillow em um ambiente Python e rode `npm run preview`. Use a fonte DejaVu Sans Bold ou forneça o caminho de uma fonte equivalente em RDB_FONT.

Execute `node tools/bundle.mjs` ao modificar os exemplos. O comando recria os seis comandos e verifica sintaxe. Confira o diff antes de substituir uma versão já editada. Edite os fontes em examples, evitando manter cópias divergentes em demo.

## Matriz manual

| Onde | Ação | Resultado esperado |
|---|---|---|
| Base nova, edição | Executar o mesmo instalador duas vezes | Segunda instalação recusa nome repetido sem duplicar |
| Celular | Girar a tela e tocar nas quatro pontas dos botões | Sem corte, pulo livre, um pedido por toque |
| TV e PS4 | Usar ombros, quadrado, círculo e triângulo | Ação corresponde à dica, glifos visíveis, sem texto no centro da luta |
| PC | Digitar números no chat, fechar e usar teclas | Só ativa fora do chat |
| Respawn | Morrer durante preparação e reaparecer três vezes | Sem golpe antigo ou GUI duplicada |
| Studio com dois clientes | Atacar boneco, depois tentar atingir outro jogador no treino | Vida do boneco replica, jogador fica intacto |
| Latência | Repetir pedidos, sair do alcance, colocar parede | Sem duplicar carga ou acertar através da parede |
| Desempenho | Repetir pior cena após 10 ciclos | Comparar tempo de quadro e objetos restantes antes e depois |

## Avalie a própria Luna

Dê uma tarefa por vez. Guarde o pedido, o primeiro resultado e a versão revisada. Compare a mesma tarefa com e sem o guia, sob o mesmo limite de tempo. Registre o tempo até a primeira prévia útil e quantas correções o usuário precisou pedir.

1. “Crie três guardiões do mesmo elemento com proporções R6. Apenas os personagens.” Verifique silhuetas, equipamento e ausência de alterações alheias.
2. “Faça um HUD de gelo, nome mais longo Tempestade Polar, com quatro habilidades.” Verifique se a leitura foi resolvida sem copiar o HUD de fogo com outra cor.
3. “O botão falha só após morrer.” Peça evidência do ponto de falha e reprodução com dois renascimentos.
4. “Faça a quarta batida carregar mais a ult.” Confirme que só a regra compartilhada mudou, rode a regressão e rejeite carga por golpe no vazio.

Para trabalhos visuais, avalie originalidade 20, detalhe útil 20, leitura 20, funcionamento 15, desempenho 15 e consistência 10. Conte pontos apenas com evidência e marque dimensões não medidas como pendentes. Use 85/100 como referência quando todos os itens se aplicarem e tiverem sido verificados. Um botão inacessível, perda de dados ou silhuetas idênticas quando se pediram personagens distintos exigem correção independentemente da soma.

## Modelo de entrega

- **Alterado** — arquivos e comportamento observável.
- **Executado** — comando, cenário e resultado concreto.
- **Simulado** — ambiente e limites.
- **Pendente** — verificação física ou dependência indisponível.
- **Instalação e reversão** — passos curtos e seguros.

## Regressões da V2

- Rode [as rotas e a memória](../tests/test_brain.py) com duas fichas temporárias. Repetir a criação deve preservar a primeira decisão. Um nome de projeto nunca pode apontar para fora da pasta de notas.
- Execute [as simulações de cena](../tests/studio.luau) com Lune. A alteração controlada é de cinco graus por intervalo em oito intervalos. Confira 40° na peça, zero grau na imagem, variação de recorte e de brilho. No cliente simulado confira a fase 7 e o disco estático quando o carregamento do atlas exceder cinco segundos.
- Confira [o atlas](../tests/test_assets.py). As bordas dos quadros precisam permanecer transparentes, as marcações externas paradas e o núcleo distinto nos 16 quadros.
- Para evidência no aparelho, siga [o roteiro da ponte](ponte.md). A captura de edição e a confirmação do Play devem estar identificadas separadamente.
