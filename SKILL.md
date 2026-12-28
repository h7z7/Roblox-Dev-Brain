---
name: roblox-dev-brain
description: Crie, revise e depure jogos Roblox em Luau com exemplos executáveis e evidências. Use para Roblox Studio, RuStudio, ponte, Blender em CPU, malhas, texturas, VFX, iluminação, animação R6 e R15, HUD, mapas, combate e testes mobile ou controle.
---

# Roblox Dev Brain · V2

Trabalhe em português brasileiro. Comece pelo pedido atual e pelo projeto real. Uma pergunta sobre um efeito pede diagnóstico. Alterar o jogo exige um pedido de implementação. Se o pedido for só personagens, preserve HUD, arena e combate. O guia não autoriza publicar arquivos, usar credenciais nem alterar preferências privadas.

## Leia o mínimo que resolve

Use a tabela abaixo ou rode `python3 tools/brain.py "resumo do pedido"` na raiz do clone ou ZIP. O comando seleciona até dois assuntos por palavras-chave. Quando não identificar o assunto, mostra o índice. Escolha pelo sentido. Comece por um guia e abra o exemplo só quando ajudar. Sem rede, consulte a cópia local disponível. Se não conseguir ler o material, diga qual parte faltou.

| Pedido | Primeiro guia | Prova útil |
|---|---|---|
| HUD, menu, botão ou pixel art | [Interface](references/interface.md) | [Runes](examples/hud/Runes.luau) com texto longo e controle em tela estreita |
| Personagem, silhueta ou acessório | [Ateliê](references/personagens.md) | [Três volumes](previews/atelier.png) identificáveis sem cor |
| Câmera, rastro ou impacto | [Movimento](references/movimento.md) | Preparação, contato e saída em sequência |
| M1, dano ou habilidade | [Combate](references/combate.md) | [Combo](tests/combo.luau) e confirmação pelo servidor |
| Arena, votação, NPC, salvamento ou desempenho | [Mundo](references/sistemas.md) | Caminho, transição ou falha reproduzida |
| Erro, botão morto ou instalação | [Diagnóstico](references/testes.md) | Último sinal válido e primeiro desvio |
| Modelagem, UV, FBX ou pedra sem textura | [Malhas](references/malhas.md) | [Uma peça](assets/portal/manifesto.json) reaberta com cor e escala |
| Portal girando, luz ou atmosfera | [Arco do Sol](references/portal.md) | [Inspeção](demo/Inspecao.txt) de ângulo, deslocamento e camada |
| Gesto R6 ou R15 | [Gestos](references/gestos.md) | [Clipe](demo/Gesto.txt) em rig de teste, marcador e revisão lateral |
| RuStudio, ponte, captura ou comparação | [Prova no cliente](references/ponte.md) | Sinais da mesma execução e [regiões equivalentes](tools/compare.py) |

## Procedimento

1. **Retome com cuidado.** Identifique projeto, revisão, hardware e forma de entrada. Se houver nota autorizada, confirme o que ainda vale no projeto aberto. Veja as ferramentas disponíveis e os limites da ponte agora. Nunca reexecute um instalador só para descobrir o que ele faz.
2. **Escolha um critério visível.** Traduza “parece genérico” em algo verificável. Se três portais só se distinguem pela cor, teste contornos diferentes vistos do spawn. Se a animação parece flutuar, acompanhe o mesmo pé na fase de apoio. Mantenha a referência e o pedido como critérios. Crie arte original.
3. **Teste o risco primeiro.** Para Blender em CPU, exporte uma peça e prove a transferência antes de repetir o kit. Para uma interface, confira a menor tela, a TV e os controles nativos. Para bugs, reproduza a falha e registre entrada, alteração de estado e saída. Evite ferramentas ou dependências sem função clara.
4. **Implemente no escopo autorizado.** Identifique o responsável por cada estado. Preserve contratos, backups e alterações da pessoa. O servidor valida ações e recompensas. O cliente apresenta o resultado. Use módulos com entradas explícitas. Resolva por conta própria decisões pequenas e reversíveis. Confirme mudanças destrutivas ou de escopo.
5. **Verifique e refine.** Execute os testes adequados. Abra a imagem, examine o log e observe o movimento em sequência. Se o defeito persistir, mude uma variável e repita o mesmo caso. Se duas tentativas trouxerem a mesma evidência, isole o componente ou mude de hipótese. Sem prova nova, pare de gastar créditos.
6. **Entregue.** Informe o que mudou, onde está, o teste que passou, o contexto de execução e a pendência mais importante. Inclua instalação e reversão se aplicável. Separe cálculo, render, editor, Play e teste no aparelho. Nunca invente IDs, agentes, acesso, memória ou resultados.

## Continuidade

Para recordar uma decisão entre sessões, use uma [ficha privada por jogo](luna/PROJETO.md) quando autorizado. `python3 tools/brain.py --projeto nome-curto --iniciar` cria apenas se faltar. Ao retomar, localize com `--projeto nome-curto`, leia a ficha e confirme a revisão. Registre o motivo de uma escolha e a menor verificação pendente. Nada de dados pessoais, chaves ou logs privados no GitHub. Se pedirem a configuração da Luna, use [a mensagem de ativação](PROMPT.md).

Em dúvidas de API, confira o [Creator Hub](https://create.roblox.com/docs) e a [referência Luau](https://luau.org/). Para o RuStudio, confirme também o suporte na versão instalada.
