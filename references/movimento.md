# Animação R6, câmera e efeitos

## Parta do gesto

Defina onde o golpe começa, onde acerta e como recupera o equilíbrio. Num rig R6 o cotovelo não dobra como num braço segmentado. Faça ombro, tronco, base e inclinação da cabeça participarem. Preserve a posição dos pés de apoio. Filme de lado para detectar deslizamento e de costas para ver se o braço some atrás do corpo.

Exercício de um soco de 340 ms, para ajustar ao personagem. A janela do servidor do exemplo começa em 120 ms.

| Tempo | Corpo | Leitura e resposta |
|---|---|---|
| 0 ms | Guarda assimétrica, peso no pé de trás | Entrada reconhecida |
| 55 ms | Recuo curto do ombro, tronco gira cerca de 15° | Sinal de preparação |
| 120 ms | Tronco inverte a torção, ombro avança e o outro braço protege | Marcador visual de contato |
| 155 ms | Pare antes de atravessar o alvo | Faísca só quando acerto for confirmado |
| 240 ms | Braço retorna, quadril começa a estabilizar | Pode preparar o próximo gesto |
| 340 ms | Guarda recuperada | Próximo ataque permitido |

Varie o quarto golpe com preparação mais longa, base baixa e recuperação pesada. Atualize a janela autoritativa junto do movimento. Não alongue a animação deixando o dano no tempo antigo.

## Integração de uma animação publicada

Use um Animator criado no servidor, conferindo rig e permissão do asset. Carregue uma vez por personagem. Exemplo de módulo para uma faixa com marcador chamado Contato. A função de retorno cuida de som ou rastro local.

```luau
local function preparar(animator: Animator, clip: Animation, aoContato: () -> ())
    local faixa = animator:LoadAnimation(clip)
    faixa.Priority = Enum.AnimationPriority.Action
    faixa.Looped = false
    local sinal = faixa:GetMarkerReachedSignal("Contato"):Connect(aoContato)
    return function()
        faixa:Play(0.05)
    end, function()
        sinal:Disconnect()
        faixa:Stop(0)
        faixa:Destroy()
    end
end
return preparar
```

Guarde a função de limpeza. Execute ao trocar personagem ou equipamento. Para NPCs, inicie a animação no servidor. Para poses procedurais, use um único controlador por junta e componha deslocamentos a partir de uma base estável. Se Animator também escrever em Transform, confira a ordem de atualização em PreSimulation. Não acumule rotação sobre o valor do frame anterior. Teste com o Animate padrão habilitado.

## Quatro poderes que não parecem a mesma explosão

| Poder | Preparação | Evento central | Saída |
|---|---|---|---|
| Brasa | Mão fecha e comprime luz | Arco curto de brasas na direção do punho | Fragmentos sobem e apagam |
| Maré | Linha curva se abre no chão | Crista avança como uma parede estreita | Espuma baixa se desfaz |
| Espinho | Fendas pontuais mostram os locais | Hastes sobem em sequência | Fragmentos caem e somem |
| Raio | Dois pontos se ligam por fio fino | Descarga em zigue-zague entre os pontos | Pós-imagem curta sem piscar a tela |

Para a ult Eclipse, comece com um anel de aviso e centro vazio. Sincronize raio, origem e duração com os dados do servidor. Preserve a visão do adversário e uma saída clara. Use partículas em rajada, reduza efeitos distantes e remova objetos temporários. Evite alterar o Lighting global por um efeito local.

Câmera de impacto é opcional. Permita desligar tremor e reduzir movimento. Use um deslocamento que decai até a identidade, aplicado depois da câmera padrão. Ao sair de uma cena, restaure CameraType, CameraSubject e FieldOfView, mesmo com morte no meio. Remova qualquer BindToRenderStep instalado pela cena.

Referências — [animações](https://create.roblox.com/docs/animation/using), [Motor6D](https://create.roblox.com/docs/reference/engine/classes/Motor6D), [câmera](https://create.roblox.com/docs/reference/engine/classes/Camera).

## Prática da V2

Para comparar o mesmo lançamento nos dois rigs, use o [ensaio de 920 ms](gestos.md). Para distinguir movimento desenhado de rotação do objeto, use a [inspeção do portal](portal.md). Experimente desligar cada camada do efeito separadamente. Se a direção do ataque sumir ao tirar o brilho, revise a trajetória e o contorno antes de aumentar a luz.
