# 07 · Uma peça do Blender até o jogo

**Critério de saída.** Em uma cópia de teste, reabra o projeto, entre no Play e confirme uma peça na escala pretendida, com a cor certa e colisão coerente. Até lá, registre separadamente exportação, upload, editor e cliente. Resolva primeiro a etapa que falhou.

![Arco do Sol após reimportação em Blender, com disco e iluminação de estúdio](../previews/portal.jpg)

A imagem acima é um render local. O [FBX do Arco do Sol](../assets/portal/Arco.fbx) contém a estrutura com a cor embutida. O [disco](../assets/portal/Disco.png), a luz, o fundo e a câmera foram acrescentados na prévia. É possível testar a pedra sem enviar o disco.

## Antes de modelar o cenário inteiro

1. Escolha um ponto de vista jogável. Meça a largura do personagem com o acessório mais volumoso. Defina a passagem, o caminho da câmera e o que deve chamar atenção a distância.
2. Modele a silhueta em cinza. No Arco do Sol, a massa circular, duas aletas em leque e o losango superior ainda identificam o local sem luz. Se o objeto só funciona de frente, gire a câmera 45° e revise a profundidade. Teste pequenos vazios entre volumes antes de acrescentar gravações.
3. Use um perfil curvo para o contorno. Faça chanfros onde a luz precisa separar planos. Se houver faces escuras, procure normais invertidas e escala negativa. Corrija faces sem área ou duplicadas antes de reduzir polígonos. Uma caixa invisível ainda pode ser o melhor colisor para um degrau.
4. Aplique escala e rotações que não pertencem à animação. Defina o pivô pelo uso, como dobradiça, empunhadura ou centro do efeito. Verifique um comprimento conhecido depois de importar. Se for preciso ajustar, use o mesmo fator em todos os eixos.
5. Confira a UV numa grade. Use margens entre ilhas, evite costuras no foco da câmera e mantenha densidade visual consistente. A UV deste exemplo reutiliza oito regiões de cor em um atlas de 4 × 2. Para assar oclusão exclusiva, prepare outro desdobramento sem sobreposição. Não asse no mapa de cor a sombra de um personagem que vai se mover.
6. Passe o material procedural para imagens antes de sair do Blender. Comece pela cor. Teste normal, rugosidade e metalicidade em SurfaceAppearance conforme o benefício visual. A textura deste exemplo é só cor. Confirme separadamente os mapas de dados e a orientação da normal.

### Gerar de novo em Linux sem GPU

Com Blender 4.x e NumPy disponível no Python dele, escolha um destino **novo**. Na raiz do repositório, execute

```sh
blender -b --factory-startup -t 3 --python-exit-code 1 --python tools/portal.py -- .build/arco-01
```

O [gerador](../tools/portal.py) cria o volume e as texturas, triangula, valida bordas e áreas, exporta uma seleção estática com FBX Unit Scale e texturas incorporadas, limpa a cena em memória e reimporta o FBX. Confere dimensões, triângulos, UV e imagem embutida antes do render Cycles por CPU. Roda em um processo separado. Evite colar o gerador num arquivo de Blender em edição. O destino existente é recusado para preservar ensaios anteriores.

Compare a saída com o [manifesto distribuído](../assets/portal/manifesto.json). Espere uma malha com partes desconectadas e 11.312 triângulos no arquivo de referência. Os hashes identificam a cópia entregue. Metadados do FBX ou outras versões do Blender podem mudar os bytes. Os limites do script são deste projeto. O desempenho depende também de materiais, transparências, sombras e do aparelho.

## Importar no Studio ou no RuStudio

- **Studio.** Importe o FBX pelo Importador. Abra o Model e encontre o MeshPart real. Confira frente, altura e textura antes de manipular o conjunto. Se a textura faltar, importe [Pedra.png](../assets/portal/Pedra.png) e teste o ID da imagem no TextureID de uma cópia sem SurfaceAppearance.
- **RuStudio.** Confirme primeiro quais operações a versão e a ponte realmente oferecem. Enviar Luau, importar um arquivo, autorizar um asset e salvar o place são operações diferentes. Na ausência de importação local, teste um modelo próprio já autorizado. Se o caminho do asset faltar, entregue os arquivos prontos e registre exatamente onde parou.
- **Open Cloud, quando autorizado.** Mantenha credenciais no ambiente privado. Ao criar assets, use Model para o FBX ou GLB e Image para os PNGs separados. Acompanhe a operação até obter resultado. Registre privadamente o arquivo, a versão, o dono e o ID. O ID de Model serve para obter o contêiner. Use a malha interna, não copie o ID de Model para MeshId. Um upload aceito ainda exige permissão de uso e validação no cliente.

### Quando a pedra vira uma cor lisa

| Experimento na mesma cópia | O resultado orienta o próximo passo |
|---|---|
| Luz neutra, cor da peça branca, efeito apagado. Teste [GradeUV.png](../assets/portal/GradeUV.png) como textura de imagem, sem SurfaceAppearance. | Sem grade em outra malha conhecida, investigue ID de Image, disponibilidade, permissão e carregamento. Se falhar só na sua, reimporte e inspecione a UV. |
| A grade aparece, mas estica numa quina. | Isole as faces afetadas no Blender. Confira projeção, escala e margem. O arco reutiliza áreas do atlas, logo o padrão se repete. |
| A grade funciona. Recoloque Pedra.png na mesma peça. | Blocos de cores trocados sugerem UV com orientação errada ou versão diferente do atlas. Use o par FBX e PNG do mesmo ensaio. |
| A cor some quando SurfaceAppearance volta. | Confira ColorMap, tintura e alfa da aparência. Compare as duas cópias sob a mesma luz. |
| A textura existe no editor e desaparece no Play. | Confira se o cliente recebeu a mesma instância e se o caminho era temporário. Reabra, registre Output e repita com o mesmo ID. |
| O envio de várias peças falhou. | Reproduza com uma peça, registre o erro e acrescente grupos aos poucos. Agrupe apenas elementos estáticos compatíveis. Preserve pivôs, objetos móveis e colisores separados. Uma recusa isolada não estabelece limite de objetos. |

Continue pelo [ensaio do portal](portal.md) quando a pedra funcionar. Para um portal atravessável, use uma estrutura apropriada ao espaço do avatar. Este arco tem um pedestal elevado e serve como peça de exposição. Nem o FBX nem o efeito implementam teleporte.

Fontes · [Exportação](https://create.roblox.com/docs/art/modeling/export-requirements) · [Geometria](https://create.roblox.com/docs/art/modeling/specifications) · [Materiais PBR](https://create.roblox.com/docs/art/modeling/surface-appearance) · [Assets API](https://create.roblox.com/docs/cloud/guides/usage-assets) · [Blender em linha de comando](https://docs.blender.org/manual/en/4.3/advanced/command_line/arguments.html)
