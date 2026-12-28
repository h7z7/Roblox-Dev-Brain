# 10 · Investigar no RuStudio sem confundir evidências

| Etapa | O que ela demonstra | O que ainda exige teste |
|---|---|---|
| Luau, Lune, Node | A regra ou hierarquia passou nos casos fornecidos | Motor, física, toque e replicação |
| Blender em CPU | Geometria e mapas foram gerados ou reimportados | Resultado no Roblox |
| Envio aceito | O serviço recebeu ou processou o arquivo | Permissão do jogo, persistência e carregamento |
| Captura do editor | A cena estava assim em edição | LocalScripts, câmera e efeitos durante a partida |
| Play com Output | Os sinais observados aconteceram nesse contexto | Aparência sem captura, outros clientes e aparelhos |
| Cliente no aparelho | A versão observada rodou naquele aparelho | Outros dispositivos, distribuição de desempenho e condições de rede |

## Sessão econômica pela ponte

1. **Identifique o alvo.** Confira conexão, projeto, revisão e se o Play está parado. Leia a hierarquia e os scripts relevantes. Use os caminhos aceitos pela ponte. Se disponível, prefira a edição com backup. Registre quais objetos serão temporários.
2. **Faça um ensaio curto.** Escolha uma dúvida que muda a solução. Para o portal, teste primeiro a pedra com a mesma câmera e luz neutra. Para UI, teste a tela mais estreita com o maior texto. Reproduza falhas antes de alterar.
3. **Prepare tudo antes do Play.** Se o plugin não aceitar comandos durante o teste, prepare em uma cópia a câmera, o estado reproduzível e registros com identificador único, contexto, início, ação e fim. Não deixe o teste depender de um segundo comando. Isole gravações, economia e remotos reais.
4. **Execute dentro do limite real.** Peça uma captura durante a partida se o recurso existir. Para uma captura de fase conhecida, mantenha a pose ou o quadro parado no intervalo de captura. Não faça a conclusão depender de acertar um frame de 50 ms.
5. **Confira a sessão correta.** Ao terminar, filtre o Output pelo identificador da execução. Procure a primeira exceção e a última fase confirmada. Sem o sinal esperado, marque *inconclusivo*. Sem captura durante Play, escreva *captura do editor* ao mostrar o editor.
6. **Reverta e compare.** Remova instrumentação temporária, restaure câmera e iluminação e confira o diff. Repita o caso crítico. Se a ponte cair, consulte o estado antes de reenviar qualquer edição. Não duplique instaladores. Guarde a última evidência válida na ficha local.

### Quando a malha aparece no editor e falha no Play

Cheque em ordem o caminho no cliente, a classe real, os IDs, a disponibilidade do conteúdo, a versão do arquivo e quem troca o objeto no início da partida. Teste o mesmo modelo depois de salvar e reabrir a cópia. Procure o primeiro desvio. Evite substituir a arte inteira enquanto houver uma hipótese de carregamento.

## Comparar duas capturas sem misturar céu, personagem e efeito

Escolha o mesmo objeto e uma marca fixa para definir a área. Registre a posição relativa da câmera, o campo de visão, a proporção, a hora da cena, o nível gráfico e a fase. Faça uma vista ampla para composição e uma região interna para cor. Se as imagens vêm de renderizadores diferentes, trate os números como pistas.

Com Python, Pillow e NumPy, use [compare.py](../tools/compare.py). O exemplo abaixo compara o disco de teste com a primeira célula do atlas. Os quatro números são X, Y, largura e altura em pixels a partir do canto superior esquerdo.

```sh
python3 tools/compare.py assets/portal/Disco.png assets/portal/Pulso.png --area-b 0 0 256 256
```

Para uma montagem lado a lado, informe o mesmo arquivo duas vezes e passe `--area-a X Y L A` e `--area-b X Y L A` com as duas regiões. Nenhuma imagem sai da máquina. O comparador ignora alfa abaixo de 128, rejeita retângulos fora da imagem e sinaliza diferença de proporção acima de 5%.

| Leitura | Interpretação útil |
|---|---|
| p10, p50 e p90 | Brilho aparente em 8 bits nas sombras, no meio e nos realces da região. Compare o intervalo para avaliar perda de contraste. |
| vermelho_dominante_pct | Fração com R ≥ 110 e pelo menos 1,5 vez G e B. Meça também uma pedra neutra. Se só o núcleo mudar, investigue a textura antes de recolorir o mapa. |
| altas_luzes_pct | Fração com brilho aparente ≥ 245. Um ponto intenso pode ser proposital. Confira se os detalhes continuam legíveis. |

Esses limiares são heurísticas. Não medem luz física, qualidade artística ou FPS. Regiões com a mesma proporção podem ter objetos e perspectivas diferentes. Um número sozinho não demonstra a causa.

## Retomar no dia seguinte

Na raiz da cópia local, execute `python3 tools/brain.py --projeto arco --iniciar --tema portal`. O comando cria só uma ficha ausente e mostra seu caminho. Edite essa ficha local com a decisão aprovada, evidência e próxima dúvida. Em outra sessão, use `--projeto arco` sem `--iniciar` para localizar a nota. O programa nunca injeta a ficha na conversa nem modifica a memória da conta. Se o computador for temporário, a persistência depende do armazenamento autorizado do agente.

Exemplo de nota útil — “O FBX voltou com a cor correta no Blender. Apenas o editor foi capturado. Próxima prova no cliente com a grade UV e a câmera fixa. Não repetir o upload antes de conferir o ID atual.”
