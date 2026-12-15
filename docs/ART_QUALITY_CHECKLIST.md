# NIGHT RAVEN — Checklist obrigatória de qualidade artística 2D

Use esta lista antes de entregar uma arte. Aplique os controles pertinentes ao tipo de asset e ao escopo da tarefa. Para cada verificação, registre **passou**, **falhou** ou **não se aplica** com o motivo quando necessário. Separe a validação técnica e visual da aprovação criativa registrada na [checklist de produção](../art/CHECKLIST.md). Consulte a [direção artística](ART_DIRECTION.md) e as [lições do projeto](ART_LESSONS.md).

## Preparação

- [ ] O arquivo de referência, a pose correspondente, a versão em revisão e o escopo estão identificados. Os originais e as versões aprovadas estão preservados.
- [ ] As referências disponíveis foram examinadas. Detalhes de identidade, roupa ou perspectiva que seguem incertos estão indicados.
- [ ] O método respeita o [fluxo de arte modular](ART_DIRECTION.md#fluxo-de-arte-modular). No fluxo direto, a recomposição da fonte corresponde ao PNG de controle e as mudanças ficam restritas aos cels previstos. A direção, a escala e a identidade do NIGHT RAVEN estão reconhecíveis em tamanho de jogo.

## Anatomia, roupa e equipamento

| Verificação | Aprova quando | Reprova quando |
| --- | --- | --- |
| Corpo-base e proporções | Ao alternar a peça e o corpo, cabeça, pescoço, tronco, mãos, pernas e pés continuam na pose aprovada. A rotação e o escorço explicam as variações visíveis de volume. | A anatomia foi deformada, deslocada ou alterada para encaixar a peça. Há mudança involuntária de escala ou proporção. |
| Ombros, clavícula e cavas | A alça repousa sobre o ombro, a cava acompanha o deltoide e a axila fica legível. A profundidade indica qual braço passa à frente. | O tecido cobre o braço indevidamente, a alça flutua, a abertura perde a rotação do tronco ou o ombro da peça fica desalinhado. |
| Costas, peito, costelas e cintura | A peça acompanha o volume do torso. O desenho cobre as áreas previstas. A barra acompanha o cós na flexão e na rotação, com dobras e sombras coerentes. | A roupa invade o corpo, deixa aparecer pele indevida ou abre um vão sem causa visual. A cintura fica deslocada ou a peça parece solta. |
| Calça e botas | Quadril, joelho e tornozelo dobram no eixo da pose. Calça e botas têm encaixe, contorno e sombra de contato legíveis. A sola apoia onde o plano pede. | Há tiras soltas, vazamento de pele, desencaixe entre perna e bota ou peças que mudam de forma sem causa. |
| Cabelo, acessórios e armadura | Penteado, apoio, fixadores e articulações correspondem à pose. Metal preserva a forma rígida e couro dobra só onde faz sentido. | Há equipamento flutuante, mudanças de escala, pontos de suporte invisíveis ou rigidez incompatível com o material. |
| Arma e bainha | A espada acompanha a mão em todos os quadros do protagonista. Dedos, cabo, guarda e lâmina mantêm registro. A bainha, quando presente, fica vazia em sua camada. | A espada some, se descola, dobra ou atravessa indevidamente o cabelo, o corpo ou a roupa. O cabo aparece em dois lugares. |
| Forma, luz e perspectiva | A escala de pixel, a perspectiva, a direção da luz, a silhueta e o volume dos materiais correspondem às referências. Cenários têm planos e pontos de apoio legíveis com o personagem em escala. | Há perspectiva incompatível, iluminação inconsistente, mistura injustificada de resoluções, textura instável ou perda da identidade visual. |

## Composição modular e arquivos

- [ ] Inspecione a base isolada, as camadas que mudaram e a composição final nas poses relevantes. O corpo continua completo quando as peças são ocultadas. As oclusões ficam corretas com todas as camadas visíveis.
- [ ] Confira as dimensões da tela ou célula, a origem, a ordem e o alinhamento entre as folhas. Nos sprites atuais do protagonista, confirme **192 × 160 px** por célula e verifique o encaixe da cabeça, cintura, mãos e pés antes de exportar.
- [ ] Examine o sprite na resolução de jogo e ampliado com pixels nítidos. Procure contornos duplicados, pixels soltos, lacunas, recortes nas extremidades e artefatos de sobreposição. O fundo de sprites exportados em PNG é transparente.
- [ ] Releia o `.pxo` salvo e confira cels, camadas, tags e tempos. Diferencie verificação de estrutura e teste de abertura no editor. Confira a recomposição dos PNGs de camadas, os quadros indicados no manifesto da amostra e a correspondência do PNG completo com o JSON. Verifique contagem, disposição, origem, ordem e durações.
- [ ] Confirme que textos, logotipos, molduras e marcas estão restritos ao que foi solicitado e que os arquivos de referência seguem preservados.

## Animações

- [ ] Reproduza as saídas após um, dois e três golpes, cada uma seguida de nova entrada. Compare o repouso compartilhado em todas as camadas. Nas transições com respiração e locomoção, confira a mão e a espada quadro a quadro, inclusive na volta do ciclo.

- [ ] Veja os **quadros individuais e a sequência inteira** da versão produzida. Assista em velocidade real e em passagem desacelerada, quando disponíveis. Registre a limitação de inspeção se faltar uma prévia animada ou um meio de reprodução.
- [ ] Compare as transições entre repouso, ação e recuperação. Confirme continuidade de pose, anatomia, roupa, cor, arma, escala e posição relativa dos pés. Quando duas ações compartilham uma pose, confira os cels correspondentes.
- [ ] Verifique os apoios, a transferência de peso, o centro de massa aparente e a direção do movimento. Preparação, ação, continuação e recuperação ficam legíveis. Ajuste o ritmo ao gesto em vez de impor intensidade igual a todos os quadros.
- [ ] Durante o movimento, o cabelo, a roupa e os acessórios têm movimento secundário coerente. A cava e a cintura acompanham a pose, as camadas ficam em registro e as texturas, tons e detalhes não cintilam involuntariamente.
- [ ] Confira o contato com o piso, a parede, a arma ou outro elemento. Qualquer deslocamento do corpo, pés ou pivô corresponde ao gesto previsto.
- [ ] Revise o combate com a trajetória da arma legível antes dos efeitos. Use efeitos em camada própria na etapa autorizada. Verifique se o gesto e o impacto continuam legíveis quando o rastro é ocultado.

## Decisão de entrega

1. Abra e inspecione o **resultado que será entregue**. O prompt, a referência, uma versão anterior e a existência de um arquivo são insuficientes como evidência de qualidade.
2. Uma falha aplicável reprova a produção como entrega final. Corrija autonomamente o que estiver dentro do escopo. Compare com a versão anterior e revalide a área corrigida, as camadas dependentes e as transições que possam ter sido afetadas.
3. Registre os arquivos verificados, os quadros ou trechos relevantes e o resultado da inspeção. Se o problema for de integração, encaminhe o sintoma e o comportamento esperado à programação. Se a correção ou a verificação estiver bloqueada, indique a limitação e deixe o trabalho em revisão.
4. Só marque uma etapa como aprovada na checklist de produção quando houver a aprovação do autor prevista no fluxo. Para uma amostra em avaliação, identifique a versão, alcance e pendências. Preserve as aprovações anteriores dos assets que continuam vigentes.
5. Registre erros relevantes e suas correções em [ART_LESSONS.md](ART_LESSONS.md), com a evidência e o alcance real da validação.
