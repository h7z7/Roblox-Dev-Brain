# 09 · O mesmo gesto em dois rigs

**Ensaio.** Um conjurador reúne energia, aponta e recua. A palma chega à frente em 460 ms e o gesto termina em 920 ms. São valores deste estudo. O [soco do treino](movimento.md) tem outro tempo. Não ligue os dois sem recalibrar a janela do servidor.

| Tempo | O que observar na vista lateral | O que observar por trás |
|---|---|---|
| 0,00 a 0,12 s | O peito recua antes de a mão acelerar | O braço abre e deixa espaço negativo |
| 0,29 s | A carga chega ao ponto mais distante | Ombros giram e a cabeça mantém a mira |
| 0,38 s | O tronco inicia a transferência | O braço de apoio sai da trajetória |
| 0,46 s | A mão se estende e dispara o marcador Contato | A direção bate com o alvo |
| 0,53 a 0,92 s | Há continuidade e retorno | A pose termina igual à guarda inicial |

## Gerar o clipe sem publicar

1. Em uma base de teste, prepare **uma cópia** de um rig padrão R6 ou R15, com Humanoid, diretamente em `Workspace/RDB_Rig`. Confira nomes de membros e juntas. Pare o Play.
2. Execute [Gesto.txt](../demo/Gesto.txt) na Command Bar. Ele só adiciona `Workspace/RDB_Gesto`, uma KeyframeSequence editável. Se o caminho já existir ou a cadeia não for compatível, para antes de colocar o novo clipe no Workspace. Não troca Animate, C0 ou C1.
3. Inspecione os oito Keyframes e o único KeyframeMarker no quadro de contato. Para observar a reprodução em Studio, com o rig já no Workspace e um Animator em seu Humanoid, experimente o trecho abaixo na mesma sessão de teste. Verifique o suporte da versão do RuStudio primeiro.
4. Para desfazer, encerre a faixa e retire apenas o clipe e o manequim de teste que você criou. O ID de prévia é temporário. Não o leve ao jogo publicado.

```luau
local rig = assert(workspace:FindFirstChild("RDB_Rig"), "Falta o rig de teste")
local clip = assert(workspace:FindFirstChild("RDB_Gesto"), "Gere a sequência primeiro")
local humanoid = assert(rig:FindFirstChildOfClass("Humanoid"))
local animator = assert(humanoid:FindFirstChildOfClass("Animator"), "Falta Animator")
local provider = game:GetService("KeyframeSequenceProvider")
local animation = Instance.new("Animation")
local ok, track = pcall(function()
    animation.AnimationId = provider:RegisterKeyframeSequence(clip)
    return animator:LoadAnimation(animation)
end)
animation:Destroy()
assert(ok, tostring(track))
track.Looped = false
local signal = track:GetMarkerReachedSignal("Contato"):Connect(function()
    print("[RDB] Contato", track.TimePosition)
end)
track:Play(0.05)
task.delay(3, function()
    signal:Disconnect()
    track:Stop(0)
    track:Destroy()
end)
```

## Como adaptar sem quebrar a pose

[Cast](../examples/gesture/Cast.luau) descreve ângulos em graus no espaço do pai. R6 usa Torso e braços inteiros. R15 distribui a inclinação em LowerTorso e UpperTorso e acrescenta o cotovelo e a mão. O [construtor](../examples/gesture/Build.luau) encontra Motor6D por Part0 e Part1, ou AnimationConstraint por Attachment0 e Attachment1. Exige a direção pai → filho e uma junta por par. Um rig personalizado com ossos, nomes diferentes, ligações invertidas ou juntas duplicadas exige mapeamento próprio.

Uma ordem de Euler copiada para eixos locais diferentes pode levantar o braço para o lado errado. Se R é a rotação de repouso do encaixe no pai, o deslocamento local usado é `R:Inverse() * delta * R`. O nome da Pose é o da parte controlada. Mantenha a hierarquia e nunca some o giro anterior a cada atualização. Para criar uma variação, mude os dados de Cast e regenere os comandos com `npm run bundle`.

**O que falta observar.** Esse exercício é de tronco e braços. Não resolve apoio das pernas, IK, movimento de raiz ou transição de corrida. Em velocidade normal, procure pés deslizando, mão atravessando o peito e disparo desalinhado. Compare com e sem Animate em uma cópia, depois valide com a pilha real. Replique com Animator criado no servidor e asset autorizado. O marcador orienta o visual. O servidor decide acerto, dano e interrupção.

Fontes · [Pose](https://create.roblox.com/docs/reference/engine/classes/Pose) · [AnimationConstraint](https://create.roblox.com/docs/reference/engine/classes/AnimationConstraint) · [Prévia local](https://create.roblox.com/docs/reference/engine/classes/KeyframeSequenceProvider) · [Eventos](https://create.roblox.com/docs/animation/events) · [Animator](https://create.roblox.com/docs/reference/engine/classes/Animator)
